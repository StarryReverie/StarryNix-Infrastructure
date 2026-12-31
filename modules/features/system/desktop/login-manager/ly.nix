{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      services.displayManager.ly.enable = true;

      services.displayManager.ly.x11Support = false;

      services.displayManager.ly.settings = {
        animation = "matrix";
        session_log = ".local/state/ly-session.log";
      };
    };
  };
}
