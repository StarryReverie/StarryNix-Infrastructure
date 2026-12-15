{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      services.pipewire = {
        enable = true;
        pulse.enable = true;
      };

      security.rtkit.enable = true;
    };
  };
}
