{ lib, efLib, ... }:
{
  extends = [
    "core/shell"
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/shell" = {
      runCommand = ''
        # ===== Direnv integration
        eval "$(direnv hook zsh)"
      '';
    };

    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".local/share/direnv"
        ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid =
        let
          nix-direnv = pkgs.nix-direnv.override {
            nix = config.nix.package;
          };
        in
        {
          packages = [ pkgs.direnv ];

          file.xdg_config."direnv/direnv.toml".text = ''
            [global]
            log_filter = "^$"
            log_format = "-"
            warn_timeout = "0s"
          '';

          file.xdg_config."direnv/direnvrc".text = ''
            : "''${XDG_CACHE_HOME:="''${HOME}/.cache"}"
            declare -A direnv_layout_dirs
            direnv_layout_dir() {
              local hash path
              echo "''${direnv_layout_dirs[$PWD]:=$(
                hash="$(sha1sum - <<< "$PWD" | head -c40)"
                path="''${PWD//[^a-zA-Z0-9]/-}"
                echo "''${XDG_CACHE_HOME}/direnv/layouts/''${hash}''${path}"
              )}"
            }
          '';

          file.xdg_config."direnv/lib/nix-direnv.sh".source = "${nix-direnv}/share/nix-direnv/direnvrc";
        };
    };
  };
}
