{
  lib,
  efLib,
  extraArgs,
  ...
}:
{
  extends = [
    "core/xdg/mime-apps"
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/xdg/mime-apps" = {
      added = {
        "text/plain" = [
          "codium.desktop"
          "code.desktop"
        ];
        "text/markdown" = [
          "codium.desktop"
          "code.desktop"
        ];
      };
    };

    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".config/VSCodium"
          ".vscode-oss-shared"
        ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [
          (extraArgs.inputs.wrapper-manager.lib.wrapWith pkgs {
            basePackage = pkgs.vscode-with-extensions.override {
              vscode = pkgs.vscodium;
              vscodeExtensions = with pkgs.vscode-extensions; [
                # General
                editorconfig.editorconfig
                mkhl.direnv
                mvllow.rose-pine
                tamasfe.even-better-toml
                tekumara.typos-vscode
                usernamehw.errorlens
                yzhang.dictionary-completion

                # Haskell
                haskell.haskell
                justusadam.language-haskell

                # Nix
                jeff-hykin.better-nix-syntax
                jnoortheen.nix-ide

                # Frontend
                bradlc.vscode-tailwindcss
                prettier.prettier-vscode
                samuelcolvin.jinjahtml

                # Typography
                davidanson.vscode-markdownlint
                myriad-dreamin.tinymist

                # Misc
                timonwong.shellcheck
                mechatroner.rainbow-csv
              ];
            };

            prependFlags = [
              "--disable-gpu"
            ];
          })
        ];

        file.xdg_config."VSCodium/User/settings.json".source = ./vscode/settings.jsonc;
        file.xdg_config."VSCodium/User/keybindings.json".source = ./vscode/keybindings.jsonc;
      };
    };
  };
}
