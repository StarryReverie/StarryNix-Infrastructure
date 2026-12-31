{ lib, efLib, ... }:
let
  implementationType = lib.types.submodule {
    options.run = lib.mkOption {
      type = lib.types.str;
      description = "Command to watch the clipboard and store entries";
    };

    options.select = lib.mkOption {
      type = lib.types.str;
      description = "Path to the clipboard selector executable";
    };
  };
in
{
  schemas.value = lib.mkOption {
    type = lib.types.nullOr implementationType;
    description = "Selected clipboard implementation descriptor";
    default = null;
  };

  schemas.extensions.implementation = lib.mkOption {
    type = lib.types.nullOr (
      lib.types.unique {
        message = "only one clipboard implementation feature can be enabled";
      } implementationType
    );
    description = "Clipboard implementation descriptor provided by an implementation feature";
    default = null;
  };

  computation = { requisites, extensions, ... }: {
    value = extensions.implementation;
  };
}
