{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [
          (pkgs.nixpkgs-review.override {
            nix = config.nix.package;
          })
          pkgs.dix
          pkgs.nil
          pkgs.nix-diff
          pkgs.nix-tree
          pkgs.pkgsExternal.starrynix-derivations.drvgraph
          pkgs.rom
        ];
      };
    };
  };
}
