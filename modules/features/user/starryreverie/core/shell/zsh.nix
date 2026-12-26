{ lib, efLib, ... }:
{
  requires = [
    (efLib.useImplicitly "@root/system/program/zsh")
    (efLib.useExplicitly "core/shell")
  ];

  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie" = {
        shell = pkgs.zsh;

        maid.file.home = {
          ".zprofile".text = ''
            # ===== Prevent `.zprofile` from being sourced again
            if [ -n "$__ZPROFILE_SOURCED" ]; then
              return
            fi
            export __ZPROFILE_SOURCED=1

            # ===== Load `.profile`
            # Do as what `sh` and `bash` do, ensuring more consistent UX.
            emulate sh
            [ -f ~/.profile ] && source ~/.profile
            emulate zsh

            ${requisites."core/shell".profile}
          '';

          ".zshrc".text = ''
            # ===== Profile
            profile_path=''${ZDOTDIR:-$HOME}/.zprofile
            [ -f $profile_path ] && source $profile_path

            # ===== History
            HISTSIZE="10000"
            SAVEHIST="10000"
            HISTFILE="${
              if config.preservation.enable then
                "/nix/persistence/home/starryreverie/.zsh_history"
              else
                "$HOME/.zsh_history"
            }"

            enabled_opts=(
              HIST_FCNTL_LOCK HIST_IGNORE_DUPS HIST_IGNORE_SPACE SHARE_HISTORY
            )
            for opt in "''${enabled_opts[@]}"; do
              setopt "$opt"
            done
            unset opt enabled_opts

            disabled_opts=(
              APPEND_HISTORY EXTENDED_HISTORY HIST_EXPIRE_DUPS_FIRST HIST_FIND_NO_DUPS
              HIST_IGNORE_ALL_DUPS HIST_SAVE_NO_DUPS
            )
            for opt in "''${disabled_opts[@]}"; do
              unsetopt "$opt"
            done
            unset opt disabled_opts

            # ===== Completion libraries
            for profile in ''${(z)NIX_PROFILES}; do
              fpath+=($profile/share/zsh/site-functions $profile/share/zsh/$ZSH_VERSION/functions $profile/share/zsh/vendor-completions)
            done

            # ===== Zsh completions
            autoload -Uz compinit
            autoload -Uz zrecompile
            compdump_file=$HOME/.zcompdump
            if [[ -s $compdump_file(#qN.mh+24) && (! -s "$compdump_file.zwc" || "$compdump_file" -nt "$compdump_file.zwc") ]]; then
              compinit -i -d $compdump_file
              zrecompile $compdump_file
            fi
            compinit -C -d $compdump_file

            # ===== Shell aliases
            ${
              (lib.pipe requisites."core/shell".aliases [
                (lib.attrsets.mapAttrsToList (name: value: "alias -- ${name}=${lib.strings.escapeShellArg value}"))
                (lib.strings.concatStringsSep "\n")
              ])
            }

            # ===== Prompt style
            source ${./zsh/short-cwd.sh}
            source ${./zsh/get-cwd-git-branch.sh}
            setopt prompt_subst
            export PS1='%{%F{226}%}%n%{%F{220}%}@%{%F{214}%}%m%{%F{red}%}$(get-cwd-git-branch) %{%F{45}%}$(short-cwd) %{%F{white}%}($(date +%H:%M))
            %{%f%}> '
            export RPROMPT="%F{red}%(?..%?)%f"

            # ===== Zsh autosuggestions
            source ${pkgs.zsh-autosuggestions}/share/zsh-autosuggestions/zsh-autosuggestions.zsh
            ZSH_AUTOSUGGEST_STRATEGY=(history)

            # ===== Zsh-vi-mode
            source ${./zsh/zvm-config.sh}
            source ${pkgs.zsh-vi-mode}/share/zsh-vi-mode/zsh-vi-mode.plugin.zsh

            ${requisites."core/shell".runCommand}

            # ===== Zsh syntax highlighting
            # It should be loaded after all other widgets have been loaded.
            source ${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
            ZSH_HIGHLIGHT_HIGHLIGHTERS+=()
          '';
        };
      };
    };
  };
}
