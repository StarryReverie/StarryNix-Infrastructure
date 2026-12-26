{ lib, efLib, ... }:
{
  extends = [
    "core/shell"
    "core/xdg/mime-apps"
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/shell" = {
      aliases = {
        "z" = "zeditor";
      };
    };

    extensions."core/xdg/mime-apps" = {
      default = {
        "text/plain" = "dev.zed.Zed.desktop";
        "text/markdown" = "dev.zed.Zed.desktop";
        "text/x-markdown" = "dev.zed.Zed.desktop";
        "text/css" = "dev.zed.Zed.desktop";
        "text/csv" = "dev.zed.Zed.desktop";
      };
    };

    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".local/share/zed"
        ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [ pkgs.zed-editor ];

        file.xdg_config."zed/settings.json".source = ./zed/settings.jsonc;
        file.xdg_config."zed/keymap.json".source = ./zed/keymap.jsonc;
      };
    };
  };
}
