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
                "system/desktop/dconf"
                "system/desktop/font"
                "system/desktop/input-method"
                "system/desktop/login-manager/ly"
                "system/desktop/manager"
                "system/desktop/manager/niri"
                "system/filesystem/ephemeral-root"
                "system/filesystem/etc-overlay"
                "system/filesystem/fhs-compatibility"
                "system/hardware/bluetooth"
                "system/hardware/console"
                "system/hardware/cpu-scheduler"
                "system/hardware/graphics/intel"
                "system/hardware/graphics/nvidia"
                "system/hardware/graphics/nvidia/prime-offload"
                "system/hardware/key-mapper"
                "system/hardware/memory/oom-management"
                "system/hardware/memory/zram-swap"
                "system/hardware/network"
                "system/hardware/network/dns"
                "system/hardware/network/dns/proxy"
                "system/hardware/network/proxy"
                "system/hardware/network/wireless"
                "system/hardware/network/wireless/profiles"
                "system/hardware/power-management/eco"
                "system/hardware/sound"
                "system/program/distrobox"
                "system/program/firefox"
                "system/program/nautilus"
                "system/program/steam"
                "system/program/zsh"
                "system/security/ban"
                "system/security/escalation"
                "system/security/keyring"
                "system/security/pam"
                "system/service/libvirt"
                "system/service/oci-container"
                "system/service/selector4nix"
                "system/service/ssh"
                "system/service/ssh/agent"
                "system/service/tailscale"
              ]
              ++ (builtins.map (name: "user/starryreverie/${name}") [
                "core/environment"
                "core/shell"
                "core/shell/zsh"
                "core/xdg/mime-apps"
                "core/xdg/user-directories"
                "desktop/component/clipboard/cliphist"
                "desktop/component/launcher/rofi"
                "desktop/component/locker/hyprlock"
                "desktop/component/notification/swaync"
                "desktop/component/taskbar/waybar"
                "desktop/component/wallpaper/awww"
                "desktop/input-method"
                "desktop/manager/niri"
                "desktop/theme/gtk"
                "desktop/theme/qt"
                "filesystem/ephemeral-root"
                "hardware/sound"
                "hardware/wireless"
                "program/alacritty"
                "program/bat"
                "program/cava"
                "program/crychic"
                "program/difftastic"
                "program/direnv"
                "program/easyeffects"
                "program/eza"
                "program/fastfetch"
                "program/fd"
                "program/firefox"
                "program/fzf"
                "program/git"
                "program/glow"
                "program/helix"
                "program/htop"
                "program/keepassxc"
                "program/lazygit"
                "program/lx-music"
                "program/mpv"
                "program/nautilus"
                "program/nix-tools"
                "program/opencode"
                "program/osu-lazer"
                "program/prismlauncher"
                "program/qq"
                "program/ripgrep"
                "program/rufin"
                "program/rust-toolchain"
                "program/sable"
                "program/stinkpot"
                "program/telegram"
                "program/text-tools"
                "program/vscode"
                "program/yazi"
                "program/zed"
                "program/zellij"
                "program/zotero"
                "program/zoxide"
                "security/keyring"
                "service/libvirt"
                "service/oci-container"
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
    inputs.nix-maid.nixosModules.default
    inputs.preservation.nixosModules.default
    inputs.selector4nix.nixosModules.default
    inputs.vaultix.nixosModules.vaultix

    # Local modules
    (flakeRoot + /modules/nixos-modules.nix)
    (inputs.import-tree.matchNot "([^/]*/)*entry-point.nix" ./.)

    module
  ];
}
