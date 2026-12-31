{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      services.displayManager.gdm.enable = true;

      services.displayManager.gdm.autoSuspend = false;
    };
  };
}
