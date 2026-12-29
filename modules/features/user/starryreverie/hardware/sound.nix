{ lib, efLib, ... }:
{
  requires = [
    (efLib.useExplicitly "@root/system/hardware/sound")
  ];

  extends = [
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".local/state/wireplumber"
        ];
      };
    };
  };
}
