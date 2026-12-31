{ lib, efLib, ... }:
let
  implementationType = lib.types.submodule {
    options.run = lib.mkOption {
      type = lib.types.str;
      description = "Command to open the application launcher";
    };

    options.runDmenu = lib.mkOption {
      type = lib.types.str;
      description = "Command to run the launcher in dmenu mode";
    };
  };
in
{
  schemas.value = lib.mkOption {
    type = lib.types.nullOr implementationType;
    description = "Selected launcher implementation descriptor";
    default = null;
  };

  schemas.extensions.implementation = lib.mkOption {
    type = lib.types.nullOr (
      lib.types.unique {
        message = "only one launcher implementation feature can be enabled";
      } implementationType
    );
    description = "Launcher implementation descriptor provided by an implementation feature";
    default = null;
  };

  computation = { requisites, extensions, ... }: {
    value = extensions.implementation;
  };
}
