{ lib, efLib, ... }:
let
  implementationType = lib.types.submodule {
    options.run = lib.mkOption {
      type = lib.types.str;
      description = "Command to start the wallpaper manager";
    };
  };
in
{
  schemas.value = lib.mkOption {
    type = lib.types.nullOr implementationType;
    description = "Selected wallpaper implementation descriptor";
    default = null;
  };

  schemas.extensions.implementation = lib.mkOption {
    type = lib.types.nullOr (
      lib.types.unique {
        message = "only one wallpaper implementation feature can be enabled";
      } implementationType
    );
    description = "Wallpaper implementation descriptor provided by an implementation feature";
    default = null;
  };

  computation = { requisites, extensions, ... }: {
    value = extensions.implementation;
  };
}
