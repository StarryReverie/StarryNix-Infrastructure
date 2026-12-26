{ lib, efLib, ... }:
{
  extends = [
    "core/xdg/mime-apps"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/xdg/mime-apps" = {
      default = {
        "audio/flac" = "mpv.desktop";
        "audio/mpeg" = "mpv.desktop";
        "audio/ogg" = "mpv.desktop";
        "audio/wav" = "mpv.desktop";
        "audio/x-wav" = "mpv.desktop";
        "audio/aac" = "mpv.desktop";
        "audio/x-aiff" = "mpv.desktop";
        "audio/x-m4a" = "mpv.desktop";

        "video/mp4" = "mpv.desktop";
        "video/x-msvideo" = "mpv.desktop";
        "video/mpeg" = "mpv.desktop";
        "video/x-matroska" = "mpv.desktop";
        "video/quicktime" = "mpv.desktop";
        "video/x-ms-wmv" = "mpv.desktop";
        "video/x-flv" = "mpv.desktop";
        "video/x-webm" = "mpv.desktop";
        "video/webm" = "mpv.desktop";
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [
          (pkgs.mpv.override {
            scripts = [
              pkgs.mpvScripts.mpris
              pkgs.mpvScripts.uosc
            ];
            youtubeSupport = false;
          })
        ];

        file.xdg_config."mpv/mpv.conf".text = ''
          profile = "gpu-hq"

          hwdec = "auto"
          blend-subtitles = "video"
          video-sync = "display-resample"
          interpolation = "yes"
          tscale = "oversample"
          cache = "yes"
          cache-on-disk = "no"
          save-position-on-quit = "yes"
        '';

        file.xdg_config."mpv/input.conf".text = ''
          MBTN_LEFT_DBL cycle fullscreen
          WHEEL_UP add volume 5
          WHEEL_DOWN add volume -5
          UP add volume 5
          DOWN add volume -5
        '';
      };
    };
  };
}
