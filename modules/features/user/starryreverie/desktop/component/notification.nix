{ lib, efLib, ... }:
let
  implementationType = lib.types.submodule {
    options.run = lib.mkOption {
      type = lib.types.str;
      description = "Command to start the notification daemon";
    };

    options.togglePanel = lib.mkOption {
      type = lib.types.str;
      description = "Command to toggle the notification panel";
    };

    options.toggleDnd = lib.mkOption {
      type = lib.types.str;
      description = "Command to toggle do-not-disturb mode";
    };
  };
in
{
  schemas.value = lib.mkOption {
    type = lib.types.nullOr implementationType;
    description = "Selected notification implementation descriptor";
    default = null;
  };

  schemas.extensions.implementation = lib.mkOption {
    type = lib.types.nullOr (
      lib.types.unique {
        message = "only one notification implementation feature can be enabled";
      } implementationType
    );
    description = "Notification implementation descriptor provided by an implementation feature";
    default = null;
  };

  computation = { requisites, extensions, ... }: {
    value = extensions.implementation;
  };
}
