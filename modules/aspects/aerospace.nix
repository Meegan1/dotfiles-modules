{
  dotfiles-modules.aerospace = {
    homeManager =
      { pkgs, ... }:
      {
        programs.aerospace.enable = true;

        programs.aerospace.settings = {
          gaps = {
            inner.horizontal = 8;
            inner.vertical = 8;

            outer.top = [
              { monitor."^built-in retina display$" = 5; }
              45
            ];
            outer.bottom = 10;
            outer.left = 5;
            outer.right = 5;
          };

          on-window-detected = [
            {
              "if" = {
                app-id = "app.zen-browser.zen";
                window-title-regex-substring = "Picture-in-Picture";
              };

              run = [
                "layout floating"
              ];
            }
          ];

          after-startup-command = [
            "exec-and-forget skhd"
          ];

          # simple-bar-server (see that aspect) queues these refresh requests
          # and pushes coalesced updates to simple-bar's spaces widget over a
          # websocket — replacing the previous full-widget osascript refreshes,
          # which raced on fast workspace switches and left the bar stale.
          on-focus-changed = [
            "exec-and-forget ${pkgs.curl}/bin/curl http://127.0.0.1:7776/aerospace/spaces/refresh"
          ];

          exec-on-workspace-change = [
            "/bin/zsh"
            "-c"
            "${pkgs.curl}/bin/curl \"http://127.0.0.1:7776/aerospace/spaces/refresh?space=$AEROSPACE_FOCUSED_WORKSPACE\""
          ];
        };
      };
  };
}
