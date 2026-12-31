{ lib, efLib, ... }:
{
  extends = [
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".cargo"
        ];
      };
    };
  };
}
