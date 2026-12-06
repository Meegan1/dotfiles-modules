{
  dotfiles-modules.update-tool = {
    nixos =
      { pkgs, ... }:
      let
        update-tui = pkgs.writeShellScriptBin "update-system" ''
          #!/usr/bin/env bash

          set -euo pipefail

          CONFIG_DIR="$HOME/dotfiles"
          LOG_FILE="/tmp/nixos-update-$(date +%Y%m%d-%H%M%S).log"

          # Theme
          export GUM_CHOOSE_CURSOR_FOREGROUND="cyan"
          export GUM_HEADER_FOREGROUND="cyan"

          clear
          gum style \
            --foreground cyan --border-foreground cyan --border double \
            --align center --width 50 --margin "1 2" --padding "1 2" \
            "🖥  NixOS System Updater"

          # Fetch changes first
          cd "$CONFIG_DIR"
          gum spin --spinner dot --title "Fetching latest changes..." -- git fetch origin

          CHANGES=$(git log HEAD..origin/main --oneline 2>/dev/null)

          if [ -z "$CHANGES" ]; then
            gum style --foreground green "✓ System is already up to date."
          else
            echo ""
            gum style --foreground yellow "Pending changes:"
            echo "$CHANGES" | gum format
          fi
          echo ""

          while true; do
            ACTION=$(gum choose \
              --header "What would you like to do?" \
              "Apply Update" \
              "Preview (dry-run)" \
              "Update Flake Inputs" \
              "Rollback to previous" \
              "View last log" \
              "Exit")

            case "$ACTION" in
              "Apply Update")
                gum confirm "Apply these changes now?" || continue

                gum spin --spinner dot --title "Pulling configuration..." -- git pull

                echo ""
                gum style --foreground cyan "Building and switching configuration..."
                echo "(output below)"
                echo ""

                if sudo nixos-rebuild switch --flake ".#" 2>&1 | tee "$LOG_FILE"; then
                  echo ""
                  gum style --foreground green --bold "✓ System updated successfully!"
                else
                  echo ""
                  gum style --foreground red --bold "✗ Update failed. Log saved to: $LOG_FILE"
                fi
                ;;

              "Preview (dry-run)")
                gum spin --spinner dot --title "Running dry-run..." -- \
                  sudo nixos-rebuild dry-activate --flake ".#" 2>&1 | tee "$LOG_FILE"
                echo ""
                gum style --foreground yellow "Dry-run complete. No changes applied."
                ;;

              "Update Flake Inputs")
                INPUTS=$(nix flake metadata --json 2>/dev/null | \
                  ${pkgs.jq}/bin/jq -r '.locks.nodes.root.inputs | keys[]' 2>/dev/null)

                if [ -z "$INPUTS" ]; then
                  gum style --foreground red "Could not read flake inputs."
                else
                  SELECTED=$(echo "$INPUTS" | gum choose \
                    --no-limit \
                    --header "Select inputs to update (space to select, enter to confirm):")

                  if [ -z "$SELECTED" ]; then
                    gum style --foreground yellow "No inputs selected."
                  else
                    gum confirm "Update selected inputs?" || continue

                    UPDATE_ARGS=""
                    while IFS= read -r input; do
                      UPDATE_ARGS="$UPDATE_ARGS --update-input $input"
                    done <<< "$SELECTED"

                    gum spin --spinner dot --title "Updating inputs..." -- \
                      sh -c "nix flake update $UPDATE_ARGS 2>&1 | tee -a \"$LOG_FILE\""

                    echo ""
                    gum style --foreground green "✓ Inputs updated. Run 'Apply Update' to rebuild."
                  fi
                fi
                ;;

              "Rollback to previous")
                gum confirm "⚠ Roll back to the previous generation?" || continue
                sudo nixos-rebuild --rollback switch
                gum style --foreground green "✓ Rolled back successfully."
                ;;

              "View last log")
                if ls /tmp/nixos-update-* 1>/dev/null 2>&1; then
                  LATEST_LOG=$(ls -t /tmp/nixos-update-* | head -1)
                  gum pager < "$LATEST_LOG"
                else
                  gum style --foreground red "No logs found."
                fi
                ;;

              "Exit"|*)
                exit 0
                ;;
            esac

            echo ""
            gum confirm "Return to menu?" || exit 0
          done
        '';

        desktop-entry = pkgs.makeDesktopItem {
          name = "update-system";
          desktopName = "System Updater";
          comment = "Pull and apply the latest NixOS configuration";
          exec = "ghostty -e update-system";
          icon = "system-software-update";
          categories = [ "System" ];
          terminal = false;
        };
      in
      {
        environment.systemPackages = with pkgs; [
          update-tui
          desktop-entry
          gum
          git
        ];
      };
  };
}
