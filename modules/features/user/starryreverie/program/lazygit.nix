{ lib, efLib, ... }:
{
  extends = [
    "core/shell"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/shell" = {
      aliases = {
        "lg" = "lazygit";
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [ pkgs.lazygit ];

        file.xdg_config."lazygit/config.yml".text = ''
          gui:
            language: en
            timeFormat: 2006/01/02
            showRandomTip: false
            border: single
          git:
            diffRenderers:
              - command: difft --color=always
                type: extDiff
            log:
              order: default
            branchLogCmd: git log --color=always --abbrev-commit --decorate --date=relative --pretty=medium {{branchName}} --
            fetchAll: false
          update:
            method: never
          disableStartupPopups: true
        '';
      };
    };
  };
}
