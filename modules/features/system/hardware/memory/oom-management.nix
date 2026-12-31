{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      systemd.oomd.enable = true;

      systemd.oomd.enableRootSlice = true;
      systemd.oomd.enableSystemSlice = true;
      systemd.oomd.enableUserSlices = true;
    };
  };
}
