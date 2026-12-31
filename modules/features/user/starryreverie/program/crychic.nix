{
  lib,
  efLib,
  extraArgs,
  ...
}:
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
        packages =
          let
            nurInput = extraArgs.inputs.starrynix-derivations;
            system = pkgs.stdenvNoCC.hostPlatform.system;
          in
          [
            nurInput.legacyPackages.${system}.crychic
          ];
      };
    };
  };
}
