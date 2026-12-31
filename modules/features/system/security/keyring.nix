{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      services.gnome.gnome-keyring.enable = true;
    };
  };
}
