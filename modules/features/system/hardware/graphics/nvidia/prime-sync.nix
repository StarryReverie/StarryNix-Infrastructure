{ lib, efLib, ... }:
{
  requires = [
    (efLib.useExplicitly "nvidia")
  ];

  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      hardware.nvidia = {
        prime.sync = {
          enable = true;
        };
      };
    };
  };
}
