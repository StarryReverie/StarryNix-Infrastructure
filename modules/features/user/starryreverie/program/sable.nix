{ lib, efLib, ... }:
{
  requires = [
    (efLib.useExplicitly "security/keyring")
  ];

  extends = [
    "core/xdg/mime-apps"
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/xdg/mime-apps" = {
      added = {
        "x-scheme-handler/matrix" = [
          "moe.sable.client.desktop"
        ];
      };
    };

    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".config/moe.sable.client.electron"
          ".local/share/moe.sable.client.electron"
        ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [
          (pkgs.runCommandLocal "sable-desktop" { meta.mainProgram = "sable"; } ''
            mkdir -p $out/bin

            ln -s ${pkgs.writeShellScript "sable" ''
              sable_data_dir="''${XDG_DATA_HOME:-$HOME/.local/share}/moe.sable.client.electron"
              mkdir -p "$sable_data_dir"

              exec ${lib.getExe pkgs.bubblewrap} \
                --dev-bind / / \
                --bind "$sable_data_dir" "''${XDG_DATA_HOME:-$HOME/.local/share}" \
                -- ${lib.getExe pkgs.pkgsExternal.starrynix-derivations.sable-desktop} --disable-gpu ''${@}
            ''} $out/bin/sable

            ln -s ${pkgs.pkgsExternal.starrynix-derivations.sable-desktop}/share $out/share
          '')
        ];
      };
    };
  };
}
