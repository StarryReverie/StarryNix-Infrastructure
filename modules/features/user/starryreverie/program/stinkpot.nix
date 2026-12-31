{
  lib,
  efLib,
  extraArgs,
  ...
}:
{
  extends = [
    "core/shell"
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/shell" = {
      runCommand = lib.mkOrder 1150 ''
        # ===== Stinkpot integration
        # Loaded after zvm (which uses ZVM_INIT_MODE=sourcing) so this
        # ^R binding overwrites zvm's default history-incremental-search-backward.
        eval "$(stinkpot init zsh)"
        bindkey -M vicmd '^r' __stinkpot_search
      '';
    };

    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".local/share/stinkpot"
        ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages =
          let
            nurInput = extraArgs.inputs.starrynix-derivations;
            system = pkgs.stdenvNoCC.hostPlatform.system;
          in
          [
            nurInput.legacyPackages.${system}.stinkpot
          ];
      };
    };
  };
}
