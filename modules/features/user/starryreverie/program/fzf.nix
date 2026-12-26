{ lib, efLib, ... }:
{
  extends = [
    "core/shell"
    "core/environment"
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

    extensions."core/environment" = {
      anySessions = {
        "FZF_DEFAULT_OPTS" = lib.strings.concatStringsSep " " [
          "--ansi"
          "--reverse"
          "--scroll-off=5"
          "--cycle"
        ];
        "FZF_DEFAULT_COMMAND" = "fd --color=always .";
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [ pkgs.fzf ];
      };
    };
  };
}
