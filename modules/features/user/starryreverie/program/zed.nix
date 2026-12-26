{ lib, efLib, ... }:
{
  extends = [
    "core/shell"
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/shell" = {
      aliases = {
        "z" = "zeditor";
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
