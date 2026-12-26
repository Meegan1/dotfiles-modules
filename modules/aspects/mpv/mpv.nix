{
  dotfiles-modules.mpv = {
    homeManager =
      {
        pkgs,
        config,
        lib,
        ...
      }:
      let
        strm-script = ''
          local function read_strm(path)
              local f = io.open(path, "r")
              if not f then return nil end
              local url = f:read("*l")
              f:close()
              return url and url:match("^%s*(.-)%s*$")
          end

          mp.add_hook("on_load", 10, function()
              local path = mp.get_property("path")
              if path and path:match("%.strm$") then
                  local url = read_strm(path)
                  if url and url ~= "" then
                      mp.set_property("stream-open-filename", url)
                  end
              end
          end)
        '';
      in
      {
        programs.mpv = {
          enable = true;
          # Wayland output is only relevant on linux; darwin uses the default
          # package.
          package =
            if pkgs.stdenv.hostPlatform.isLinux then
              pkgs.mpv.override {
                mpv-unwrapped = pkgs.mpv-unwrapped.override {
                  waylandSupport = true;
                };
              }
            else
              pkgs.mpv;

          scripts = with pkgs.mpvScripts; [
            # modernz
          ];

          config = {
            profile = "high-quality";
            ytdl-format = "bestvideo+bestaudio";
            alang = "en,eng";
            slang = "en,eng";
            hwdec = "nvdec";
            subs-with-matching-audio = "forced";
            subs-fallback = "no";

            # HDR
            # Keep target-colorspace-hint = "no" on Wayland + NVIDIA: mpv 0.42
            # + the NVIDIA Vulkan WSI + Hyprland's wp_color_manager_v1 protocol
            # hit a fatal "CM Surface already exists" when mpv asks the display
            # for its colorspace after an idle/pseudo-gui window exists and a
            # file is then loaded (copy-paste / app launcher), making mpv quit.
            # "yes"/"auto" trigger it; "no" lets libplacebo tone-map instead.
            # See mpv-player/mpv#18868 and hyprwm/Hyprland#16998.
            vo = "gpu-next";
            gpu-api = "vulkan";
            target-colorspace-hint = "no";
            hdr-compute-peak = "yes";
          };
        };

        home.file.".config/mpv/scripts/strm.lua" = {
          text = strm-script;
        };

        home.file.".config/mpv/scripts/smart-copy-paste.lua" = {
          source = ./smart-copy-paste.lua;
        };

        xdg = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
          mimeApps = {
            enable = true;
            defaultApplications = {
              "video/x-strm" = [ "mpv.desktop" ];
              "application/x-strm" = [ "mpv.desktop" ];
              "audio/x-mpegurl" = "mpv.desktop";
              "audio/mpegurl" = "mpv.desktop";
            };
          };

          desktopEntries.mpv-playlist = {
            name = "MPV Playlist";
            exec = "${config.programs.mpv.package} %U";
            mimeType = [
              "audio/x-mpegurl"
              "audio/mpegurl"
              "video/x-mpegurl"
            ];
            noDisplay = true;
          };

          dataFile."mime/packages/strm.xml".text = ''
            <?xml version="1.0" encoding="utf-8"?>
            <mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">
            <mime-type type="video/x-strm">
              <comment>STRM stream file</comment>
              <acronym>STRM</acronym>
              <expanded-acronym>Stream file</expanded-acronym>
              <glob pattern="*.strm"/>
              <magic priority="50">
                <match type="string" offset="0" value="http"/>
              </magic>
            </mime-type>
            </mime-info>
          '';
        };
      };
  };
}
