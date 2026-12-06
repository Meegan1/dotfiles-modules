{
  dotfiles-modules.samba = {
    nixos = {
      services.samba = {
        enable = true;
        settings = {
          global = {
            "usershare path" = "/var/lib/samba/usershares";
            "usershare max shares" = "100";
            "usershare allow guests" = "no";
            "usershare owner only" = "no";
          };
        };
        openFirewall = true;
      };
    };
  };
}
