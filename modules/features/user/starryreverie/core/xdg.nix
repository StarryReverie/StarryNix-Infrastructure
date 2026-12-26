{ lib, efLib, ... }:
let
  userDirectoryVars = {
    "XDG_DESKTOP_DIR" = "$HOME/desktop";
    "XDG_DOCUMENTS_DIR" = "$HOME/userdata/documents";
    "XDG_DOWNLOAD_DIR" = "$HOME/downloads";
    "XDG_MUSIC_DIR" = "$HOME/userdata/music";
    "XDG_PICTURES_DIR" = "$HOME/userdata/pictures";
    "XDG_PUBLICSHARE_DIR" = "$HOME/public";
    "XDG_TEMPLATES_DIR" = "$HOME/userdata/templates";
    "XDG_VIDEOS_DIR" = "$HOME/userdata/videos";
  };

  defaultApplications = {
    # Web
    "x-scheme-handler/http" = "firefox.desktop";
    "x-scheme-handler/https" = "firefox.desktop";
    "text/html" = "firefox.desktop";

    # Documents
    "application/pdf" = "org.gnome.Papers.desktop";
    "application/epub+zip" = "org.gnome.Papers.desktop";
    "application/vnd.comicbook+zip" = "org.gnome.Papers.desktop";
    "application/vnd.comicbook-rar" = "org.gnome.Papers.desktop";

    # Images
    "image/jpeg" = "org.gnome.Loupe.desktop";
    "image/png" = "org.gnome.Loupe.desktop";
    "image/gif" = "org.gnome.Loupe.desktop";
    "image/webp" = "org.gnome.Loupe.desktop";
    "image/avif" = "org.gnome.Loupe.desktop";
    "image/svg+xml" = "org.gnome.Loupe.desktop";
    "image/tiff" = "org.gnome.Loupe.desktop";
    "image/x-ms-bmp" = "org.gnome.Loupe.desktop";

    # Audio
    "audio/flac" = "mpv.desktop";
    "audio/mpeg" = "mpv.desktop";
    "audio/ogg" = "mpv.desktop";
    "audio/wav" = "mpv.desktop";
    "audio/x-wav" = "mpv.desktop";
    "audio/aac" = "mpv.desktop";
    "audio/x-aiff" = "mpv.desktop";
    "audio/x-m4a" = "mpv.desktop";

    # Video
    "video/mp4" = "mpv.desktop";
    "video/x-msvideo" = "mpv.desktop";
    "video/mpeg" = "mpv.desktop";
    "video/x-matroska" = "mpv.desktop";
    "video/quicktime" = "mpv.desktop";
    "video/x-ms-wmv" = "mpv.desktop";
    "video/x-flv" = "mpv.desktop";
    "video/x-webm" = "mpv.desktop";
    "video/webm" = "mpv.desktop";

    # Text
    "text/plain" = "dev.zed.Zed.desktop";
    "text/markdown" = "dev.zed.Zed.desktop";
    "text/x-markdown" = "dev.zed.Zed.desktop";
    "text/css" = "dev.zed.Zed.desktop";
    "text/csv" = "dev.zed.Zed.desktop";
  };

  addedApplications = {
    "image/png" = [
      "io.gitlab.adhami3310.Converter.desktop"
    ];
    "image/jpeg" = [
      "io.gitlab.adhami3310.Converter.desktop"
    ];
    "text/plain" = [
      "Helix.desktop"
      "codium.desktop"
      "code.desktop"
    ];
    "text/markdown" = [
      "Helix.desktop"
      "codium.desktop"
      "code.desktop"
    ];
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

        file.xdg_config."mimeapps.list".text = ''
          [Default Applications]
          ${lib.pipe defaultApplications [
            (lib.attrsets.mapAttrsToList (mime: app: "${mime}=${app}"))
            (lib.strings.concatStringsSep "\n")
          ]}

          [Added Applications]
          ${lib.pipe addedApplications [
            (lib.attrsets.mapAttrsToList (mime: apps: "${mime}=${lib.strings.concatStringsSep ";" apps}"))
            (lib.strings.concatStringsSep "\n")
          ]}

          [Removed Applications]
        '';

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
