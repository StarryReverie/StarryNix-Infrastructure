{ lib, efLib, ... }:
{
  extends = [
    "system/filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."system/filesystem/ephemeral-root" = {
      systemPersistence = {
        directories = [ "/var/lib/tailscale" ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      services.tailscale.enable = true;
    };
  };
}
