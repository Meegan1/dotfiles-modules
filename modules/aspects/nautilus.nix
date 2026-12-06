{
  dotfiles-modules.nautilus = {
    homeManager =
      {
        pkgs,
        ...
      }:
      let

        nautilus_wrapped = pkgs.nautilus.overrideAttrs (oldAttrs: {
          buildInputs =
            oldAttrs.buildInputs
            ++ (with pkgs.gst_all_1; [
              gst-plugins-good
              gst-plugins-bad
              gst-plugins-ugly
              gst-libav
            ]);
        });

        sushi_wrapped = pkgs.sushi.overrideAttrs (oldAttrs: {
          buildInputs =
            oldAttrs.buildInputs
            ++ (with pkgs.gst_all_1; [
              gst-plugins-good
              gst-plugins-bad
              gst-plugins-ugly
              gst-libav
            ]);
        });
      in
      {
        home.packages = with pkgs; [
          nautilus_wrapped
          sushi_wrapped
        ];

        home.sessionVariables = {
          GDK_GL = "gles";
        };

        systemd.user.sessionVariables = {
          GDK_GL = "gles";
        };

        dconf.enable = true;
        dconf.settings = {
          "org/gnome/desktop/privacy" = {
            remember-recent-files = false;
          };
        };
      };
  };
}
