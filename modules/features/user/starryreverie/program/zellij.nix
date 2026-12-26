{ lib, efLib, ... }:
{
  extends = [
    "core/shell"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/shell" = {
      aliases = {
        "zj" = "zellij";
        "zd" = "zellij --layout development";
        "zm" = "zellij --layout music";
      };

      runCommand = ''
        # ===== Zellij helpers
        # Attach to a session selected using fzf
        function za() {
            zellij delete-all-sessions --yes 2>&1 > /dev/null
            selected=$(zellij list-sessions | awk --field-separator ' ' '{ print $1 }' | sort | fzf --select-1 --height=~10)
            [ -n "$selected" ] && zellij attach "$selected"
        }
      '';
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [ pkgs.zellij ];

        file.xdg_config."zellij/config.kdl".source = ./zellij/config.kdl;
        file.xdg_config."zellij/layouts".source = ./zellij/layouts;
        file.xdg_config."zellij/themes".source = ./zellij/themes;
      };
    };
  };
}
