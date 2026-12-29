{ lib, efLib, ... }:
{
  requires = [
    (efLib.useExplicitly "@root/system/service/oci-container")
  ];

  extends = [
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".local/share/containers"
        ];
      };
    };
  };
}
