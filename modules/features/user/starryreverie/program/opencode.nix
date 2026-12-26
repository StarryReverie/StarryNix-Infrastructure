{ lib, efLib, ... }:
{
  extends = [
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".config/opencode"
          ".local/share/opencode"
          ".local/state/opencode"
        ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [ pkgs.opencode ];

        file.xdg_data."opencode/auth.json".source =
          config.vaultix.secrets."starryreverie-opencode-auth.json".path;
      };

      vaultix.secrets."starryreverie-opencode-auth.json" = {
        file = ./opencode/starryreverie-opencode-auth.json.age;
        owner = config.users.users."starryreverie".name;
        group = config.users.users."starryreverie".group;
      };
    };
  };
}
