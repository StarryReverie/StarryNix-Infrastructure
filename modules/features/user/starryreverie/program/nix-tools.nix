{
  lib,
  efLib,
  extraArgs,
  ...
}:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages =
          let
            nurInput = extraArgs.inputs.starrynix-derivations;
            system = pkgs.stdenvNoCC.hostPlatform.system;
          in
          [
            (pkgs.nixpkgs-review.override {
              nix = config.nix.package;
            })
            nurInput.legacyPackages.${system}.drvgraph
            pkgs.dix
            pkgs.nil
            pkgs.nix-diff
            pkgs.nix-tree
            pkgs.rom
          ];
      };
    };
  };
}
