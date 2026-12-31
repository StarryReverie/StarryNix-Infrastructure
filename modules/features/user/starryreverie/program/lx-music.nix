{ lib, efLib, ... }:
{
  extends = [
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".config/lx-music-desktop"
        ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [ pkgs.lx-music-desktop ];
      };
    };
  };
}
