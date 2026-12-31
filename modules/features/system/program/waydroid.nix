{ lib, efLib, ... }:
{
  extends = [
    "system/filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."system/filesystem/ephemeral-root" = {
      systemPersistence = {
        directories = [ "/var/lib/lxc" ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      virtualisation.waydroid.enable = true;
      virtualisation.waydroid.package = pkgs.waydroid-nftables;
    };
  };
}
