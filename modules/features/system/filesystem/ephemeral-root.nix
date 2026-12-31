{ lib, efLib, ... }:
{
  schemas.extensions.systemPersistence = {
    directories = lib.mkOption {
      type = lib.types.listOf (lib.types.either lib.types.str (lib.types.attrsOf lib.types.anything));
      description = "System directories to persist";
      default = [ ];
    };

    files = lib.mkOption {
      type = lib.types.listOf (lib.types.either lib.types.str (lib.types.attrsOf lib.types.anything));
      description = "System files to persist";
      default = [ ];
    };
  };

  schemas.extensions.userPersistence = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule {
        options.directories = lib.mkOption {
          type = lib.types.listOf (lib.types.either lib.types.str (lib.types.attrsOf lib.types.anything));
          description = "User directories to persist";
          default = [ ];
        };

        options.files = lib.mkOption {
          type = lib.types.listOf (lib.types.either lib.types.str (lib.types.attrsOf lib.types.anything));
          description = "User files to persist";
          default = [ ];
        };
      }
    );
    description = "Persistence configuration of users";
    default = { };
  };

  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      preservation.enable = true;

      preservation.preserveAt."/nix/persistence" = {
        commonMountOptions = [
          "x-gdu.hide"
          "x-gvfs-hide"
        ];

        directories = extensions.systemPersistence.directories ++ [
          "/var/cache"
          "/var/db/sudo"
          "/var/lib/lastlog"
          "/var/lib/machines"
          "/var/lib/systemd/coredump"
          "/var/lib/systemd/rfkill"
          "/var/lib/systemd/timers"
          "/var/log"
        ];

        files = extensions.systemPersistence.files ++ [
          {
            file = "/etc/machine-id";
            how = "symlink";
            inInitrd = true;
            configureParent = true;
            createLinkTarget = true;
          }
          {
            file = "/var/lib/logrotate.status";
            how = "symlink";
            inInitrd = true;
            configureParent = true;
          }
          {
            file = "/var/lib/systemd/random-seed";
            how = "symlink";
            inInitrd = true;
            configureParent = true;
          }
        ];

        users = lib.attrsets.mapAttrs (
          name: value:
          value
          // {
            commonMountOptions = [
              "x-gdu.hide"
              "x-gvfs-hide"
            ];
          }
        ) extensions.userPersistence;
      };

      boot.initrd.systemd.tmpfiles.settings = {
        preservation."/sysroot/nix/persistence/etc/machine-id".f = lib.mkIf config.preservation.enable {
          argument = "uninitialized";
        };
      };
    };
  };
}
