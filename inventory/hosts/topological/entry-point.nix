{ inputs, flakeRoot, ... }@specialArgs:
injectedModules:
let
  module =
    { pkgs, ... }:
    {
      imports =
        let
          module = inputs.nixpkgs.lib.pipe (inputs.ef.lib.loadFeatures (flakeRoot + /modules/features)) [
            (inputs.ef.lib.runFeatures {
              extraArgs = {
                inherit flakeRoot inputs pkgs;
              };
              enabledFeatures = [
                "system/core/initrd"
                "system/core/localization"
                "system/core/nix"
                "system/core/nix/path"
                "system/core/nix/substituters"
                "system/core/user-management"
                "system/filesystem/ephemeral-root"
                "system/filesystem/etc-overlay"
                "system/hardware/console"
                "system/hardware/cpu-scheduler"
                "system/hardware/memory/oom-management"
                "system/hardware/memory/zram-swap"
                "system/hardware/network"
                "system/hardware/network/dns"
                "system/hardware/network/proxy"
                "system/hardware/network/wireless"
                "system/hardware/network/wireless/profiles"
                "system/hardware/power-management/eco"
                "system/hardware/power-management/no-suspend"
                "system/program/zsh"
                "system/security/ban"
                "system/security/escalation"
                "system/security/keyring"
                "system/security/pam"
                "system/service/selector4nix"
                "system/service/ssh"
                "system/service/tailscale"
              ]
              ++ (builtins.map (name: "user/starryreverie/${name}") [
                "core/environment"
                "core/shell"
                "core/shell/zsh"
                "core/xdg/mime-apps"
                "core/xdg/user-directories"
                "filesystem/ephemeral-root"
                "hardware/wireless"
                "program/bat"
                "program/difftastic"
                "program/direnv"
                "program/eza"
                "program/fastfetch"
                "program/fd"
                "program/fzf"
                "program/git"
                "program/helix"
                "program/htop"
                "program/lazygit"
                "program/ripgrep"
                "program/stinkpot"
                "program/yazi"
                "program/zellij"
                "program/zoxide"
                "security/password"
              ]);
            })
            inputs.ef.lib.effectsToNixModules
            (builtins.getAttr "nixos")
          ];
        in
        [ module ];
    };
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
