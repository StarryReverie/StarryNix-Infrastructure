{
  lib,
  efLib,
  extraArgs,
  ...
}:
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
        packages =
          let
            nurInput = extraArgs.inputs.starrynix-derivations;
            system = pkgs.stdenvNoCC.hostPlatform.system;
          in
          [
            nurInput.legacyPackages.${system}.cinny-desktop
          ];
      };
    };
  };
}
