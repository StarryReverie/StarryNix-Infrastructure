{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      zramSwap.enable = true;
      zramSwap.memoryPercent = 200;
    };
  };
}
