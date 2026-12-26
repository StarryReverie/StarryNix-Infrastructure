{ lib, efLib, ... }:
{
  extends = [
    "filesystem/ephemeral-root"
  ];

  schemas.extensions.anySessions = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    description = "Environment variables to be set in any session";
    default = { };
  };

  schemas.extensions.graphicalSessions = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    description = "Environment variables to be set in graphical sessions";
    default = { };
  };

  computation = { requisites, extensions, ... }: {
    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".config/environment.d"
        ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        file.home.".profile".text =
          if extensions.graphicalSessions == { } then
            ''
              source <(${pkgs.systemd}/lib/systemd/user-environment-generators/30-systemd-environment-d-generator)
            ''
          else
            ''
              if [[ "''${XDG_SESSION_TYPE:-tty}" == "tty" ]]; then
                source <(${pkgs.systemd}/lib/systemd/user-environment-generators/30-systemd-environment-d-generator | grep -v ${
                  lib.pipe extensions.graphicalSessions [
                    lib.attrsets.attrNames
                    (lib.lists.map (name: "-e '^${name}='"))
                    (lib.strings.concatStringsSep " ")
                  ]
                })
              else
                source <(${pkgs.systemd}/lib/systemd/user-environment-generators/30-systemd-environment-d-generator)
              fi
            '';

        file.xdg_config."environment.d/60-custom-session-vars.conf".text = lib.pipe extensions.anySessions [
          (lib.attrsets.mapAttrsToList (k: v: "${k}=${v}"))
          (lib.strings.concatStringsSep "\n")
        ];

        file.xdg_config."environment.d/60-custom-graphical-session-vars.conf".text =
          lib.pipe extensions.graphicalSessions
            [
              (lib.attrsets.mapAttrsToList (k: v: "${k}=${v}"))
              (lib.strings.concatStringsSep "\n")
            ];
      };
    };
  };
}
