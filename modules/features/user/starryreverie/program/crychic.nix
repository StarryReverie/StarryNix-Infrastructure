{ lib, efLib, ... }:
{
  requires = [
    (efLib.useExplicitly "security/keyring")
  ];

  extends = [
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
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
