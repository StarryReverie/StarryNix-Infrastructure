{ inputs, flakeRoot, ... }@specialArgs:
injectedModules:
let
  module = inputs.nixpkgs.lib.pipe (inputs.ef.lib.loadFeatures (flakeRoot + /modules/features)) [
    (inputs.ef.lib.runFeatures {
      enabledFeatures = [
        "system/core/initrd"
        "system/core/localization"
      ];
    })
    inputs.ef.lib.effectsToNixModules
    (builtins.getAttr "nixos")
  ];
in
inputs.nixpkgs.lib.nixosSystem {
  inherit specialArgs;

  modules = injectedModules ++ [
    # External modules
    inputs.disko.nixosModules.default
    inputs.microvm.nixosModules.host
    inputs.nix-maid.nixosModules.default
    inputs.preservation.nixosModules.default
    inputs.selector4nix.nixosModules.default
    inputs.vaultix.nixosModules.vaultix

    # StarryNix-Infrastructure
    (flakeRoot + /modules/system/starrynix-infrastructure/host)
    (flakeRoot + /inventory/nodes/registry.nix)

    # Local modules
    (flakeRoot + /modules/nixos-modules.nix)
    (inputs.import-tree.matchNot "([^/]*/)*entry-point.nix" ./.)

    module
  ];
}
