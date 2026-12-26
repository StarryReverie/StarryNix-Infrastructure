{ lib, efLib, ... }:
let
  userDirectoryVars = {
    "XDG_DESKTOP_DIR" = "$HOME/desktop";
    "XDG_DOCUMENTS_DIR" = "$HOME/userdata/documents";
    "XDG_DOWNLOAD_DIR" = "$HOME/downloads";
    "XDG_MUSIC_DIR" = "$HOME/userdata/music";
    "XDG_PICTURES_DIR" = "$HOME/userdata/pictures";
    "XDG_PROJECTS_DIR" = "$HOME/userdata/development";
    "XDG_PUBLICSHARE_DIR" = "$HOME/public";
    "XDG_TEMPLATES_DIR" = "$HOME/userdata/templates";
    "XDG_VIDEOS_DIR" = "$HOME/userdata/videos";
  };
in
{
  extends = [
    "core/environment"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/environment" = {
      anySessions = userDirectoryVars;
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        file.xdg_config."user-dirs.dirs".text = lib.pipe userDirectoryVars [
          (lib.attrsets.mapAttrsToList (name: value: "${name}=\"${value}\""))
          (lib.strings.concatStringsSep "\n")
        ];

        systemd.services."create-xdg-user-dirs" = {
          script = lib.pipe userDirectoryVars [
            (lib.attrsets.mapAttrsToList (name: value: "mkdir -p \"${value}\""))
            (lib.strings.concatStringsSep "\n")
          ];

          serviceConfig.Type = "oneshot";
          wantedBy = [ config.users.users."starryreverie".maid.maid.systemdTarget ];
        };
      };
    };
  };
}
