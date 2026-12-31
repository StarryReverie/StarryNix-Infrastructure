{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      services.xserver.videoDrivers = [ "modesetting" ];

      hardware.graphics = {
        enable = true;
        extraPackages = [
          pkgs.libva
          pkgs.intel-media-driver
          pkgs.linux-firmware
        ];
      };
    };
  };
}
