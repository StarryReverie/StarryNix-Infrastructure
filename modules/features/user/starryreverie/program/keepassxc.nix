{
  lib,
  efLib,
  extraArgs,
  ...
}:
{
  extends = [
    "filesystem/ephemeral-root"
    "program/firefox"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".config/keepassxc"
          ".local/state/keepassxc"
        ];
      };
    };

    extensions."program/firefox" = {
      nativeMessagingHosts = {
        "org.keepassxc.keepassxc_browser.json" = {
          "allowed_extensions" = [ "keepassxc-browser@keepassxc.org" ];
          "description" = "KeePassXC integration with native messaging support";
          "name" = "org.keepassxc.keepassxc_browser";
          "path" = lib.getExe' extraArgs.pkgs.keepassxc "keepassxc-proxy";
          "type" = "stdio";
        };
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [ pkgs.keepassxc ];
      };
    };
  };
}
