{ lib, efLib, ... }:
{
  requires = [
    (efLib.useExplicitly "nvidia")
  ];

  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      hardware.nvidia = {
        prime.offload = {
          enable = true;
          enableOffloadCmd = true;
        };

        powerManagement.finegrained = true;
      };
    };
  };
}
