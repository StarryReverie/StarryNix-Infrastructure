{ lib, efLib, ... }:
let
  aliasesOption = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    description = "Aliases and the corresponding aliased commands";
    default = { };
  };

  scriptOption = lib.mkOption {
    type = lib.types.lines;
    description = "Scripts to run";
    default = "";
  };
in
{
  schemas.value = {
    aliases = aliasesOption;

    profile = scriptOption;

    runCommand = scriptOption;
  };

  schemas.extensions.aliases = aliasesOption;

  schemas.extensions.profile = scriptOption;

  schemas.extensions.runCommand = scriptOption;

  computation = { requisites, extensions, ... }: {
    value = {
      aliases = extensions.aliases // {
        "c" = "cd ..";

        "sy" = "sudo systemctl";
        "sys" = "sudo systemctl start";
        "syt" = "sudo systemctl stop";
        "syr" = "sudo systemctl restart";
        "syst" = "systemctl status";
        "syl" = "journalctl -xeu";

        "syu" = "systemctl --user";
        "syus" = "systemctl --user start";
        "syut" = "systemctl --user stop";
        "syur" = "systemctl --user restart";
        "syust" = "systemctl --user status";
        "syul" = "journalctl --user -xeu";
      };

      profile = extensions.profile;

      runCommand = extensions.runCommand;
    };
  };
}
