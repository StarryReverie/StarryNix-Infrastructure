{ lib, efLib, ... }:
{
  extends = [
    "system/filesystem/ephemeral-root"
    "system/hardware/network/proxy"
  ];

  schemas.extensions.allowedUsers = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    description = "Users allowed to manage libvirt";
    default = [ ];
  };

  computation = { requisites, extensions, ... }: {
    extensions."system/filesystem/ephemeral-root" = {
      systemPersistence = {
        directories = [ "/var/lib/libvirt" ];
      };
    };

    extensions."system/hardware/network/proxy" = {
      allowedLanInterfaces = [ "virbr0" ];
    };

    effects."nixos" = { config, pkgs, ... }: {
      virtualisation.libvirtd = {
        enable = true;
        qemu = {
          swtpm.enable = true;
          vhostUserPackages = [ pkgs.virtiofsd ];
        };
      };
      virtualisation.spiceUSBRedirection.enable = true;

      programs.virt-manager.enable = true;

      networking.firewall.trustedInterfaces = [ "virbr0" ];

      users.users = lib.attrsets.genAttrs (lib.lists.uniqueStrings extensions.allowedUsers) (_: {
        extraGroups = [ "libvirtd" ];
      });
    };
  };
}
