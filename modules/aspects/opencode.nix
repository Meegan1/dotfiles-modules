{ dotfiles-modules, ... }:
{
  dotfiles-modules.opencode = {
    includes = [
      dotfiles-modules.playwright-cli
    ];

    homeManager = {
      programs.opencode = {
        enable = true;

        settings = {
          mcp = {
            atlassian = {
              type = "remote";
              url = "https://mcp.atlassian.com/v2/mcp";
              enabled = true;
            };
          };
        };
      };
    };
  };
}
