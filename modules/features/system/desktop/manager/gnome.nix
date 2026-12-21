{ lib, efLib, ... }:
{
  requires = [
    (efLib.useExplicitly "system/desktop/manager")
  ];

  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      services.desktopManager.gnome.enable = true;

      environment.gnome.excludePackages = [
        pkgs.gnome-tour
        pkgs.gnome-user-docs
      ];

      environment.systemPackages = with pkgs.gnomeExtensions; [
        appindicator
        caffeine
        just-perfection
        kimpanel
      ];
    };
  };
}
