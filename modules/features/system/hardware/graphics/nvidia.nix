{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      services.xserver.videoDrivers = [ "nvidia" ];

      boot.blacklistedKernelModules = [ "nouveau" ];

      hardware.graphics = {
        enable = true;
        extraPackages = [
          pkgs.linux-firmware
        ];
      };

      hardware.nvidia = {
        open = true;
        nvidiaSettings = false;
        modesetting.enable = true;
        powerManagement.enable = true;
        dynamicBoost.enable = true;
      };
    };
  };
}
