#!/bin/bash
# mkcert-trust — import a local mkcert/dev root CA into NSS-based browser
# certificate databases (Zen, Firefox, LibreWolf, Waterfox, Thunderbird).
#
# Firefox-family browsers keep their own NSS certificate store (cert9.db), so
# a CA living in the system trust store is not enough. This imports the CA
# with `certutil`, resolving it from nixpkgs on demand (nixpkgs#nss.tools)
# when it is not already installed.
#
# devenv gives every project its own CA at .devenv/state/mkcert/rootCA.pem
# (devenv uses a per-project CAROOT), so run this once inside each devenv
# project:
#
#     mkcert-trust
#
# Re-running is safe: importing the same CA under the same nickname just
# refreshes its trust flags.

set -euo pipefail

usage() {
  cat <<'EOF'
usage: mkcert-trust [options]

Import a local mkcert/dev root CA into NSS browser certificate databases,
so dev TLS hosts (e.g. devenv's *.victri.m12.app) are trusted by browsers.

options:
  -f, --ca FILE      CA certificate to trust (default: auto-detected)
  -p, --profile DIR  NSS profile directory (the one containing cert9.db);
                     repeatable (default: all auto-detected profiles)
  -n, --name NAME    certificate nickname (default: "<project> mkcert CA")
  -l, --list         show what would be trusted and where, then exit
      --force        import even if a Firefox-family browser is running
  -h, --help         show this help

CA DISCOVERY (first match wins):
  1. $MKCERT_CA
  2. $DEVENV_STATE/mkcert/rootCA.pem   (inside a devenv shell)
  3. nearest .devenv/state/mkcert/rootCA.pem walking up from $PWD
  4. $CAROOT/rootCA.pem, ~/.local/share/mkcert/rootCA.pem (plain mkcert)

PROFILE DISCOVERY: directories containing cert9.db under ~/.config/zen,
~/.mozilla/firefox, ~/.librewolf, ~/.waterfox, ~/.thunderbird and the macOS
"Application Support" equivalents.

Examples:
  mkcert-trust                     # trust current devenv project's CA everywhere
  mkcert-trust --list              # dry run: show CA and target profiles
  mkcert-trust -p ~/.config/zen/default
EOF
}

die() {
  printf 'mkcert-trust: %s\n' "$1" >&2
  exit 1
}

info() {
  printf '%s\n' "$1"
}

# certutil: prefer an already-installed one, otherwise fetch nss.tools from
# nixpkgs on demand. `nix run` cannot be used for this: nss.tools' main
# program is the "nss" multiplexer, not certutil, so `nix shell -c` is the
# equivalent ad-hoc invocation.
resolve_certutil() {
  if command -v certutil >/dev/null 2>&1; then
    command -v certutil
    return 0
  fi
  nix --extra-experimental-features 'nix-command flakes' \
    shell nixpkgs#nss.tools -c sh -c 'command -v certutil'
}

find_ca() {
  local candidate
  if [[ -n ${MKCERT_CA:-} ]]; then
    printf '%s\n' "$MKCERT_CA"
    return 0
  fi
  if [[ -n ${DEVENV_STATE:-} && -f $DEVENV_STATE/mkcert/rootCA.pem ]]; then
    printf '%s\n' "$DEVENV_STATE/mkcert/rootCA.pem"
    return 0
  fi
  candidate="$PWD"
  while [[ $candidate != / ]]; do
    if [[ -f $candidate/.devenv/state/mkcert/rootCA.pem ]]; then
      printf '%s\n' "$candidate/.devenv/state/mkcert/rootCA.pem"
      return 0
    fi
    candidate=$(dirname "$candidate")
  done
  if [[ -n ${CAROOT:-} && -f $CAROOT/rootCA.pem ]]; then
    printf '%s\n' "$CAROOT/rootCA.pem"
    return 0
  fi
  for candidate in "$HOME/.local/share/mkcert/rootCA.pem" \
    "$HOME/Library/Application Support/mkcert/rootCA.pem"; do
    if [[ -f $candidate ]]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done
  return 1
}

# Human-readable nickname derived from where the CA came from, so several
# devenv projects can each trust their own CA without nickname collisions.
ca_nickname() {
  local ca=$1
  if [[ $ca == */.devenv/state/mkcert/rootCA.pem ]]; then
    local project=${ca%/.devenv/state/mkcert/rootCA.pem}
    printf '%s mkcert CA\n' "$(basename "$project")"
  else
    printf '%s\n' 'mkcert CA'
  fi
}

PROFILE_ROOTS=(
  "$HOME/.config/zen"
  "$HOME/.mozilla/firefox"
  "$HOME/.librewolf"
  "$HOME/.waterfox"
  "$HOME/.thunderbird"
  "$HOME/Library/Application Support/zen"
  "$HOME/Library/Application Support/Firefox"
  "$HOME/Library/Application Support/librewolf"
  "$HOME/Library/Application Support/Waterfox"
  "$HOME/Library/Application Support/Thunderbird"
)

discover_profiles() {
  local root db
  for root in "${PROFILE_ROOTS[@]}"; do
    [[ -d $root ]] || continue
    # shellcheck disable=SC2312
    while IFS= read -r -d '' db; do
      printf '%s\n' "${db%/*}"
    done < <(find "$root" -name cert9.db -type f -print0 2>/dev/null)
  done | sort -u
}

# Match NSS-browser process names, including wrapper variants like Zen's
# ".zen-beta-wrapp" (comm is truncated/prefixed by launchers), while avoiding
# false positives such as "zenity".
BROWSER_PATTERN='(^|\.)(zen|firefox|librewolf|waterfox|thunderbird)(-beta|-esr|-bin)?($|-)'

browsers_running() {
  pgrep "$BROWSER_PATTERN" >/dev/null 2>&1
}

# SHA-256 fingerprint of a CA, normalized: no colons/spaces, uppercase.
ca_fingerprint() {
  local fp
  fp=$(openssl x509 -in "$1" -noout -fingerprint -sha256) || return 1
  fp=${fp#*=}
  printf '%s\n' "$(printf '%s' "$fp" | tr -d ' :' | tr 'a-f' 'A-F')"
}

# certutil -L tabulates nicknames with the trust flags starting under the
# "SSL,S/MIME" header (column 62 in current versions; derived from the
# header here for robustness). Print nicknames whose SSL trust flag is set
# (C = trusted CA, T = trusted for client auth, u = user).
listed_ssl_trusted_nicknames() {
  local cu=$1 dir=$2
  "$cu" -L -d "sql:$dir" | awk '
    /SSL,S\/MIME/ { col = index($0, "SSL,S/MIME"); next }
    col && length($0) >= col {
      nick = substr($0, 1, col - 1)
      sub(/[ \t]+$/, "", nick)
      if (nick == "" || nick ~ /Certificate Nickname|Trust Attributes/) { next }
      ssl = substr($0, col, 1)
      if (ssl == "C" || ssl == "T" || ssl == "u") { print nick }
    }'
}

# If the profile already trusts this exact CA (matched by SHA-256
# fingerprint) under some other nickname, print that nickname.
find_existing_trust() {
  local cu=$1 dir=$2 ca_fp=$3
  local nick fp
  local -a nicks=()
  # shellcheck disable=SC2312
  mapfile -t nicks < <(listed_ssl_trusted_nicknames "$cu" "$dir")
  for nick in "${nicks[@]}"; do
    # shellcheck disable=SC2312
    fp=$("$cu" -L -n "$nick" -d "sql:$dir" | grep -F -A1 'Fingerprint (SHA-256)' | tail -n 1 | tr -d ' :')
    if [[ -n $fp && ${fp^^} == "$ca_fp" ]]; then
      printf '%s\n' "$nick"
      return 0
    fi
  done
  return 1
}

main() {
  local ca='' nickname='' force=0 list=0 opt
  local -a profile_args=()

  while [[ $# -gt 0 ]]; do
    opt=$1
    case $opt in
      -f | --ca)
        [[ $# -ge 2 ]] || die '--ca requires an argument'
        ca=$2
        shift 2
        ;;
      -p | --profile)
        [[ $# -ge 2 ]] || die '--profile requires an argument'
        profile_args+=("$2")
        shift 2
        ;;
      -n | --name)
        [[ $# -ge 2 ]] || die '--name requires an argument'
        nickname=$2
        shift 2
        ;;
      -l | --list)
        list=1
        shift
        ;;
      --force)
        force=1
        shift
        ;;
      -h | --help)
        usage
        exit 0
        ;;
      --)
        shift
        break
        ;;
      *)
        printf 'mkcert-trust: unknown option: %s\n' "$opt" >&2
        usage >&2
        exit 1
        ;;
    esac
  done

  if [[ -z $ca ]]; then
    if ! ca=$(find_ca); then
      die 'no mkcert root CA found (run inside a devenv project, set MKCERT_CA, or pass -f FILE)'
    fi
  fi
  if [[ ! -f $ca ]]; then
    die "CA not found: $ca"
  fi
  if [[ -z $nickname ]]; then
    nickname=$(ca_nickname "$ca")
  fi

  local -a profiles=()
  if ((${#profile_args[@]} > 0)); then
    profiles=("${profile_args[@]}")
  else
    # shellcheck disable=SC2312
    mapfile -t profiles < <(discover_profiles)
  fi

  if ((list)); then
    info "CA: $ca"
    openssl x509 -in "$ca" -noout -subject 2>/dev/null | sed 's/^/  /' || true
    info "nickname: $nickname"
    info 'profiles:'
    if ((${#profiles[@]} > 0)); then
      local dir
      for dir in "${profiles[@]}"; do
        info "  $dir"
      done
    else
      info '  (none found)'
    fi
    exit 0
  fi

  if ((${#profiles[@]} == 0)); then
    die 'no browser profiles found (pass -p DIR)'
  fi

  if ((!force)) && browsers_running; then
    printf 'mkcert-trust: a Firefox-family browser is running; its cert DB may be locked.\n' >&2
    printf 'Quit the browser first, or re-run with --force.\n' >&2
    exit 1
  fi

  local certutil
  certutil=$(resolve_certutil) || die 'could not resolve certutil (tried PATH, then nixpkgs#nss.tools)'
  if [[ ! -x $certutil ]]; then
    die "resolved certutil is not executable: $certutil"
  fi

  local failed=0 dir existing ca_fp
  ca_fp=$(ca_fingerprint "$ca") || die 'could not fingerprint the CA'

  for dir in "${profiles[@]}"; do
    if [[ ! -f $dir/cert9.db ]]; then
      printf 'mkcert-trust: no cert9.db in %s, skipping\n' "$dir" >&2
      failed=1
      continue
    fi
    # Trusting the same CA under a second nickname just clutters the
    # browser's certificate list, so skip when the fingerprint already has
    # an SSL-trusted entry here.
    if existing=$(find_existing_trust "$certutil" "$dir" "$ca_fp"); then
      info "already trusted as '$existing' in $dir"
      continue
    fi
    # -A adds/updates: re-importing under the same nickname is idempotent
    # and refreshes the trust flags.
    if "$certutil" -d "sql:$dir" -A -t 'C,,' -n "$nickname" -i "$ca"; then
      info "trusted '$nickname' in $dir"
    else
      printf 'mkcert-trust: failed to import into %s\n' "$dir" >&2
      failed=1
    fi
  done

  if ((failed)); then
    exit 2
  fi
}

main "$@"
