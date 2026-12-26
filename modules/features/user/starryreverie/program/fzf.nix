{ lib, efLib, ... }:
{
  extends = [
    "core/shell"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/shell" = {
      runCommand = ''
        # ===== Fzf integration
        function _fzf_compgen_path() {
            eval "fd ."
        }

        function _fzf_compgen_dir() {
            eval "fd --type d ."
        }

        source <(fzf --zsh)
      '';
    };

    # TODO: Move FZF environment variables to `core/environment` feature once migrated.
    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [ pkgs.fzf ];
      };
    };
  };
}
