{ lib, efLib, ... }:
{
  extends = [
    "core/environment"
    "core/xdg/mime-apps"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/environment" = {
      anySessions = {
        "EDITOR" = "hx";
        "VISUAL" = "hx";
      };
    };

    extensions."core/xdg/mime-apps" = {
      added = {
        "text/plain" = [
          "Helix.desktop"
        ];
        "text/markdown" = [
          "Helix.desktop"
        ];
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
