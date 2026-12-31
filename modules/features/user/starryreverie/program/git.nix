{ lib, efLib, ... }:
{
  extends = [
    "core/shell"
  ];

  schemas.extensions.settings = lib.mkOption {
    type = lib.types.attrsOf lib.types.anything;
    description = "Configurations in `.gitconfig`";
    default = { };
  };

  computation = { requisites, extensions, ... }: {
    extensions."core/shell" = {
      aliases = {
        "ga" = "git add . && git status";
        "gd" = "git diff HEAD";
        "gl" = "git log --pretty='format:%C(yellow)%h %C(blue)%ad %C(white)%s' --graph --date=short";
        "gp" = "git push";
        "gpr" = "git pull --rebase";
        "gs" = "git status";
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [ pkgs.git ];

        file.home.".gitconfig".text = lib.generators.toGitINI (
          lib.attrsets.recursiveUpdate {
            user.name = "Justin Chen";
            user.email = "with.starryreverie@outlook.com";

            feature.manyFiles = true;
          } extensions.settings
        );
      };
    };
  };
}
