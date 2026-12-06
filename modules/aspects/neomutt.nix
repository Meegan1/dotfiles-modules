{
  dotfiles-modules.neomutt = {
    homeManager =
      {
        pkgs,
        lib,
        config,
        ...
      }:
      let
        inherit (lib) concatMapStringsSep foldl';

        accounts = [
          {
            name = "work";
            address = "jake@motion12.digital";
            realName = "Jake Meegan";
            imapHost = "outlook.office365.com";
            imapPort = 993;
            smtpHost = "smtp.office365.com";
            smtpPort = 587;
            folders = {
              inbox = "INBOX";
              github = "Github";
              sent = "Sent Items";
              drafts = "Drafts";
              archive = "Archive";
              trash = "Deleted Items";
            };
            tokenFile = "~/.local/state/neomutt/work.token";
          }
        ];

        oauthRefreshCmd = tokenFile: "~/.local/bin/mutt_oauth2.py ${tokenFile}";
        encodedAddress = a: lib.replaceStrings [ "@" ] [ "%40" ] a.address;
        accountRoot = a: "imaps://${encodedAddress a}@${a.imapHost}:${toString a.imapPort}";

        accountRcText = a: ''
          set folder = "${accountRoot a}"
          set from = "${a.address}"
          set realname = "${a.realName}"
          set spoolfile = "+${a.folders.inbox}"
          set record = "+${a.folders.sent}"
          set postponed = "+${a.folders.drafts}"
          set trash = "+${a.folders.trash}"

          set smtp_url = "smtp://${encodedAddress a}@${a.smtpHost}:${toString a.smtpPort}"
          set imap_oauth_refresh_command = "${oauthRefreshCmd a.tokenFile}"
          set smtp_oauth_refresh_command = "${oauthRefreshCmd a.tokenFile}"
        '';

        accountFiles = foldl' (
          acc: a:
          acc
          // {
            ".config/neomutt/${a.name}".text = accountRcText a;
          }
        ) { } accounts;

        registerAccountRc =
          a:
          let
            root = accountRoot a;
          in
          ''
            # Source this account's settings (imap_oauth_refresh_command,
            # smtp_oauth_refresh_command, folder, etc.) immediately before
            # registering its mailboxes -- NeoMutt performs an eager status
            # poll for each `mailboxes` line at parse time using whatever
            # oauth refresh command is currently set globally, rather than
            # waiting for the account-hook to fire.
            source ~/.config/neomutt/${a.name}

            named-mailboxes "Inbox" "${root}/${a.folders.inbox}"
            named-mailboxes "Drafts" "${root}/${a.folders.drafts}"
            named-mailboxes "Sent" "${root}/${a.folders.sent}"
            named-mailboxes "Github" "${root}/${a.folders.github}"
            named-mailboxes "Archive" "${root}/${a.folders.archive}"
            named-mailboxes "Trash" "${root}/${a.folders.trash}"
            account-hook ${root}/ " \
                      source ~/.config/neomutt/${a.name} "
          '';

        registerAccountsRc = concatMapStringsSep "\n" registerAccountRc accounts;

        primary = builtins.head accounts;

        theme = ''
          color normal		  default default         # Text is "Text"
          color index		    color2 default ~N       # New Messages are Green
          color index		    color1 default ~F       # Flagged messages are Red
          color index		    color13 default ~T      # Tagged Messages are Red
          color index		    color1 default ~D       # Messages to delete are Red
          color attachment	color5 default          # Attachments are Pink
          color signature	  color8 default          # Signatures are Surface 2
          color search		  color4 default          # Highlighted results are Blue

          color indicator		default color8          # currently highlighted message Surface 2=Background Text=Foreground
          color error		    color1 default          # error messages are Red
          color status		  color15 default         # status line "Subtext 0"
          color tree        color15 default         # thread tree arrows Subtext 0
          color tilde       color15 default         # blank line padding Subtext 0

          color hdrdefault  color13 default         # default headers Pink
          color header		  color13 default "^From:"
          color header	 	  color13 default "^Subject:"

          color quoted		  color15 default         # Subtext 0
          color quoted1		  color7 default          # Subtext 1
          color quoted2		  color8 default          # Surface 2
          color quoted3		  color0 default          # Surface 1
          color quoted4		  color0 default
          color quoted5		  color0 default

          color body		color2 default		[\-\.+_a-zA-Z0-9]+@[\-\.a-zA-Z0-9]+               # email addresses Green
          color body	  color2 default		(https?|ftp)://[\-\.,/%~_:?&=\#a-zA-Z0-9]+        # URLs Green
          color body		color4 default		(^|[[:space:]])\\*[^[:space:]]+\\*([[:space:]]|$) # *bold* text Blue
          color body		color4 default		(^|[[:space:]])_[^[:space:]]+_([[:space:]]|$)     # _underlined_ text Blue
          color body		color4 default		(^|[[:space:]])/[^[:space:]]+/([[:space:]]|$)     # /italic/ text Blue

          color sidebar_flagged   color1 default    # Mailboxes with flagged mails are Red
          color sidebar_new       color10 default   # Mailboxes with new mail are Green
        '';
      in
      {
        home.file = accountFiles // {
          ".local/bin/mutt_oauth2.py" = {
            source = "${pkgs.neomutt.src}/contrib/oauth2/mutt_oauth2.py";
            executable = true;
          };
          ".local/state/neomutt/mailcap".text = ''
            text/html; open %s; nametemplate=%s.html;
            text/html; w3m -T text/html -dump %s; copiousoutput;

            application/pdf; open %s; nametemplate=%s.pdf;
            application/pdf; pdftotext -layout %s -; copiousoutput;
          '';
        };

        xdg.configFile."neomutt/neomuttrc".text = ''
          ${theme}

          # Generated manually (bypassing programs.neomutt's account
          # registration, which triggers an eager IMAP auth attempt for
          # `mailboxes` lines before oauth settings can be applied).
          set header_cache = "${config.xdg.cacheHome}/neomutt/headers/"
          set message_cachedir = "${config.xdg.cacheHome}/neomutt/messages/"
          set editor = "$EDITOR"
          set implicit_autoview = yes
          set crypt_use_gpgme = yes
          set mailcap_path = "${config.xdg.stateHome}/neomutt/mailcap"
          auto_view text/html
          auto_view application/pdf
          alternative_order text/enriched text/plain text
          set delete = yes
          set sort = "reverse-date"
          source ${pkgs.neomutt}/share/doc/neomutt/vim-keys/vim-keys.rc
          set markers = no
          set pager_stop = yes

          # Sidebar
          set sidebar_visible = yes
          set sidebar_short_path = yes
          set sidebar_width = 22
          set sidebar_non_empty_mailbox_only = no
          set sidebar_new_mail_only = no
          set sidebar_format = '%B%?F? [%F]?%* %?N?%N/?%S'
          set mail_check_stats

          # Auth must be set before any `mailboxes` line below.
          set imap_authenticators = "xoauth2"
          set smtp_authenticators = "xoauth2"

          ${registerAccountsRc}

          # Re-source the primary account so it's the active context on
          # startup (the loop above may have left a different account's
          # settings active globally).
          source ~/.config/neomutt/${primary.name}

          macro index,pager \cb "<pipe-message>urlscan<enter>" "Extract URLs from message"

          bind index <return> display-message
          bind index L list-reply

          bind index,pager J sidebar-next
          bind index,pager K sidebar-prev
          bind index,pager O sidebar-open
          bind index,pager <tab> sidebar-toggle-visible
          bind index,pager gr group-reply
          bind attach P view-pager
        '';

        home.packages = with pkgs; [
          gnupg
          pinentry-curses
          w3m
          urlscan
          neomutt
          poppler-utils
        ];

        programs.zsh.initContent = ''
          # or bash equivalent
            export GPG_TTY=$(tty)
        '';

        programs.gpg.enable = true;
        services.gpg-agent = {
          enable = true;
          pinentry.package = pkgs.pinentry-curses;
        };
      };
  };
}
