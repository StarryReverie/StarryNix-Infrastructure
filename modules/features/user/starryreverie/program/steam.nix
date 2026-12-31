{ lib, efLib, ... }:
{
  requires = [
    (efLib.useImplicitly "@root/system/program/steam")
  ];

  extends = [
    "core/xdg/mime-apps"
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/xdg/mime-apps" = {
      default = {
        "x-scheme-handler/steam" = "steam.desktop";
      };
    };

    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".local/share/Steam"
          ".steam"
        ];
      };
    };
  };
}
