{
  lib,
  efLib,
  extraArgs,
  ...
}:
let
  nativeMessagingHostFormat = extraArgs.pkgs.formats.json { };
in
{
  requires = [
    (efLib.useImplicitly "@root/system/program/firefox")
  ];

  extends = [
    "core/xdg/mime-apps"
    "filesystem/ephemeral-root"
  ];

  schemas.extensions.nativeMessagingHosts = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule {
        freeformType = nativeMessagingHostFormat.type;
      }
    );
    description = "Firefox native messaging host manifests";
    default = { };
  };

  computation = { requisites, extensions, ... }: {
    extensions."core/xdg/mime-apps" = {
      default = {
        "text/html" = "firefox.desktop";
        "x-scheme-handler/http" = "firefox.desktop";
        "x-scheme-handler/https" = "firefox.desktop";
      };
    };

    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".config/mozilla/firefox"
        ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        # FIXME: Firefox's migration to XDG User Directory Specification is not completed. This
        # directory can't be moved currently.
        file.home.".mozilla/native-messaging-hosts".source =
          "{{xdg_config_home}}/mozilla/firefox/native-messaging-hosts";

        file.xdg_config = lib.attrsets.mapAttrs' (
          name: manifest:
          lib.attrsets.nameValuePair "mozilla/firefox/native-messaging-hosts/${name}" {
            source = nativeMessagingHostFormat.generate name manifest;
          }
        ) extensions.nativeMessagingHosts;
      };
    };
  };
}
