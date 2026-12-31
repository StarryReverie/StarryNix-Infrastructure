{ lib, efLib, ... }:
{
  requires = [
    (efLib.useImplicitly "@root/system/security/keyring")
  ];

  extends = [
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".local/share/keyrings"
        ];
      };
    };
  };
}
