{ lib, efLib, ... }:
{
  extends = [
    "core/shell"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/shell" = {
      runCommand = ''
        # ===== Yazi integration
        function dk() {
            local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
            yazi "$@" --cwd-file="$tmp"
            IFS= read -r -d "" cwd < "$tmp"
            [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
            rm -f -- "$tmp"
        }
      '';
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [ pkgs.yazi ];

        file.xdg_config."yazi/yazi.toml".source = ./yazi/yazi.toml;
        file.xdg_config."yazi/keymap.toml".source = ./yazi/keymap.toml;
        file.xdg_config."yazi/theme.toml".source = ./yazi/theme.toml;
        file.xdg_config."yazi/init.lua".source = ./yazi/init.lua;

        file.xdg_config."yazi/flavors/onedark.yazi".source = pkgs.fetchFromGitHub {
          owner = "BennyOe";
          repo = "onedark.yazi";
          rev = "668d71d967857392012684c7dd111605cfa36d1a";
          hash = "sha256-tfkzVa+UdUVKF2DS1awEusfoJEjJh40Bx1cREPtewR0=";
        };
      };
    };
  };
}
