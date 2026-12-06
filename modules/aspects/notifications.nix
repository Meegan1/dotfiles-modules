{
  dotfiles-modules.notifications = {
    homeManager = {
      services.dunst = {
        enable = true;
        settings = {
          global = {
            frame_width = 1;
            frame_color = "#89b4fa";

            separator_color = "frame";
            highlight = "#89b4fa";

            follow = "mouse";
          };
          urgency_low = {
            background = "#1e1e2e";
            foreground = "#cdd6f4";
          };
          urgency_normal = {
            background = "#1e1e2e";
            foreground = "#cdd6f4";
          };
          urgency_critical = {
            background = "#1e1e2e";
            foreground = "#cdd6f4";

            frame_color = "#fab387";
          };
        };
      };
    };
  };
}
