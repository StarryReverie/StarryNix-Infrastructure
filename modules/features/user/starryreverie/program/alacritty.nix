{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [ pkgs.alacritty ];

        file.xdg_config."alacritty/alacritty.toml".source = ./alacritty/alacritty.toml;
        file.xdg_config."alacritty/themes".source = ./alacritty/themes;
      };
    };
  };
}
