{ lib, efLib, ... }:
{
  extends = [
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".local/share/PrismLauncher"
        ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [
          (pkgs.prismlauncher.override (final: {
            jdks = [ final.jdk21 ];
          }))
        ];
      };
    };
  };
}
