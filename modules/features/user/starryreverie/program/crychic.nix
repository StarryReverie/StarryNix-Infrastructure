{ lib, efLib, ... }:
{
  requires = [
    (efLib.useExplicitly "security/keyring")
  ];

  extends = [
    "core/xdg/mime-apps"
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/xdg/mime-apps" = {
      added = {
        "x-scheme-handler/matrix" = [
          "crychic.moe.desktop"
        ];
      };
    };

    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".config/crychic.moe"
          ".local/share/crychic.moe"
        ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [ pkgs.pkgsExternal.starrynix-derivations.crychic ];
      };
    };
  };
}
