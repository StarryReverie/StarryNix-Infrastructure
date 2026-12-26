{ lib, efLib, ... }:
{
  requires = [
    (efLib.useImplicitly "@root/system/program/nautilus")
  ];

  extends = [
    "core/xdg/mime-apps"
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/xdg/mime-apps" = {
      default = {
        "inode/directory" = "org.gnome.Nautilus.desktop";
      };
    };

    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".local/share/nautilus"
        ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        gsettings.settings = {
          org.gnome.nautilus = {
            preferences.date-time-format = "detailed";
            preferences.default-folder-viewer = "list-view";
          };
        };
      };
    };
  };
}
