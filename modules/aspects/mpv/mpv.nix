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
            vo = "gpu-next";
            gpu-api = "vulkan";
            target-colorspace-hint = "true";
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
