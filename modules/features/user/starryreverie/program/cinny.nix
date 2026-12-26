{ lib, efLib, ... }:
{
  extends = [
    "core/xdg/mime-apps"
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/xdg/mime-apps" = {
      added = {
        "x-scheme-handler/matrix" = [
          "Cinny.desktop"
        ];
      };
    };

    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".local/share/in.cinny.app"
        ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [
          pkgs.pkgsExternal.starrynix-derivations.patchedPackages.cinny-desktop
        ];
      };
    };
  };
}
