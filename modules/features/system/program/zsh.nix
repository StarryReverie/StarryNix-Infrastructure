{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      programs.zsh.enable = true;

      environment.systemPackages = [
        pkgs.nix-zsh-completions
      ];
    };
  };
}
