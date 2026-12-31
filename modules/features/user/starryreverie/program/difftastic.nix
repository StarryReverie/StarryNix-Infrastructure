{ lib, efLib, ... }:
{
  extends = [
    "program/git"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."program/git" = {
      settings = {
        diff = {
          external = "difft";
          tool = "difftastic";
        };

        difftool."difftastic".cmd = "difft $LOCAL $REMOTE";
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [ pkgs.difftastic ];
      };
    };
  };
}
