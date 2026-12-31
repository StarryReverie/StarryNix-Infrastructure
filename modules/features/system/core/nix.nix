{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      nix.package = pkgs.nixVersions.latest;

      nix.settings.experimental-features = [
        "nix-command"
        "flakes"
      ];

      nix.settings.trusted-users = [
        "root"
        "@wheel"
      ];

      nix.gc = {
        automatic = true;
        dates = "daily";
        options = "--delete-older-than 7d";
      };

      nix.optimise = {
        automatic = true;
        dates = [ "weekly" ];
      };
    };
  };
}
