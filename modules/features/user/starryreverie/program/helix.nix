{ lib, efLib, ... }:
{
  extends = [
    "core/environment"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/environment" = {
      anySessions = {
        "EDITOR" = "hx";
        "VISUAL" = "hx";
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [ pkgs.steelix ];

        file.xdg_config."helix/config.toml".source = ./helix/config.toml;
        file.xdg_config."helix/languages.toml".source = ./helix/languages.toml;
      };
    };
  };
}
