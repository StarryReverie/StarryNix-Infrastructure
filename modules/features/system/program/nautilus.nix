{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      environment.systemPackages = [ pkgs.nautilus ];

      services.gvfs.enable = true;

      services.gnome.sushi.enable = true;
    };
  };
}
