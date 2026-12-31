{ lib, efLib, ... }:
{
  requires = [
    (efLib.useExplicitly "network")
  ];

  schemas.extensions.allowedUsers = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    description = "Users allowed to manage wireless connections";
    default = [ ];
  };

  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      networking.networkmanager = {
        enable = true;

        unmanaged = [
          "type:tun"
          "type:loopback"
          "type:ethernet"
          "type:bridge"
          "type:bond"
        ];
      };

      systemd.network.wait-online.enable = false;

      users.users = lib.attrsets.genAttrs (lib.lists.uniqueStrings extensions.allowedUsers) (_: {
        extraGroups = [ "networkmanager" ];
      });
    };
  };
}
