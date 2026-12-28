{ lib, efLib, ... }:
{
  requires = [
    (efLib.useImplicitly "@root/system/desktop/input-method")
  ];

  extends = [
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".config/fcitx5"
          ".local/share/fcitx5"
        ];
      };
    };
  };
}
