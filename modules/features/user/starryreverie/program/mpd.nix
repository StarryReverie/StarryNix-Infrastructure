{ lib, efLib, ... }:
{
  extends = [
    "filesystem/ephemeral-root"
  ];

  schemas.value.socketAddress = lib.mkOption {
    type = lib.types.str;
    description = "Address of the MPD socket";
  };

  computation = { requisites, extensions, ... }: {
    value = {
      socketAddress = "$XDG_RUNTIME_DIR/mpd/socket";
    };

    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".local/share/mpd"
          ".local/state/mpd"
        ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        systemd.services.mpd =
          let
            mpdConfigFile = pkgs.writeText "mpd.conf" (
              ''
                music_directory "$XDG_MUSIC_DIR/library"
                playlist_directory "$XDG_MUSIC_DIR/playlists"
                db_file "$HOME/.local/share/mpd/db"
                state_file "$HOME/.local/state/mpd/state"
                sticker_file "$HOME/.local/share/mpd/sticker"

                playlist_plugin {
                  name "m3u"
                  enabled "true"
                }

                restore_paused "yes"
              ''
              + lib.optionalString config.services.pipewire.enable ''
                audio_output {
                  type "pipewire"
                  name "PipeWire Output"
                }
              ''
            );

            mpdPreStart = pkgs.writeShellScriptBin "mpd-pre-start" ''
              ${lib.getExe' pkgs.coreutils "mkdir"} -p "$XDG_MUSIC_DIR/library"
              ${lib.getExe' pkgs.coreutils "mkdir"} -p "$XDG_MUSIC_DIR/playlists"
              # Unfortunately, MPD doesn't support `$XDG_DATA_HOME` and
              # `$XDG_STATE_HOME`, but hardcoded `$HOME/.local/share` and
              # `$HOME/.local/state` shouldn't be a significant problem, as
              # the default is unlikely to be changed.
              ${lib.getExe' pkgs.coreutils "mkdir"} -p "$HOME/.local/share/mpd"
              ${lib.getExe' pkgs.coreutils "mkdir"} -p "$HOME/.local/state/mpd"
            '';
          in
          {
            requires = [ "mpd.socket" ];
            after = [
              "mpd.socket"
              "sound.target"
            ];
            serviceConfig.Type = "notify";
            serviceConfig.ExecStartPre = lib.getExe mpdPreStart;
            serviceConfig.ExecStart = "${lib.getExe pkgs.mpd} --no-daemon ${mpdConfigFile}";
          };

        systemd.sockets.mpd = {
          wantedBy = [ "sockets.target" ];
          listenStreams = [ "%t/mpd/socket" ];
          socketConfig.Backlog = 5;
          socketConfig.KeepAlive = true;
        };
      };
    };
  };
}
