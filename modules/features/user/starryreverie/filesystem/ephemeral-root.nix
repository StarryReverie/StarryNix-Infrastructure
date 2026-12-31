{ lib, efLib, ... }:
{
  extends = [
    "system/filesystem/ephemeral-root"
  ];

  schemas.extensions.userPersistence = {
    directories = lib.mkOption {
      type = lib.types.listOf (lib.types.either lib.types.str (lib.types.attrsOf lib.types.anything));
      description = "User directories to persist";
      default = [ ];
    };

    files = lib.mkOption {
      type = lib.types.listOf (lib.types.either lib.types.str (lib.types.attrsOf lib.types.anything));
      description = "User files to persist";
      default = [ ];
    };
  };

  computation = { requisites, extensions, ... }: {
    extensions."system/filesystem/ephemeral-root" = {
      userPersistence = {
        "starryreverie" = {
          directories = extensions.userPersistence.directories ++ [
            ".cache"
            ".local/state/nix-maid"
            {
              directory = ".ssh";
              mode = "0700";
            }
          ];

          files = extensions.userPersistence.files;
        };
      };
    };
  };
}
