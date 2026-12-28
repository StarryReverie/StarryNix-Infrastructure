{ lib, efLib, ... }:
let
  implementationType = lib.types.submodule {
    options.run = lib.mkOption {
      type = lib.types.str;
      description = "Command to start the screen locker";
    };
  };
in
{
  schemas.value = lib.mkOption {
    type = lib.types.nullOr implementationType;
    description = "Selected locker implementation descriptor";
    default = null;
  };

  schemas.extensions.implementation = lib.mkOption {
    type = lib.types.nullOr (
      lib.types.unique {
        message = "only one locker implementation feature can be enabled";
      } implementationType
    );
    description = "Locker implementation descriptor provided by an implementation feature";
    default = null;
  };

  computation = { requisites, extensions, ... }: {
    value = extensions.implementation;
  };
}
