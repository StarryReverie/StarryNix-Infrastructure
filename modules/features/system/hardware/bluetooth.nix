{ lib, efLib, ... }:
{
  requires = [
    (efLib.useExplicitly "system/hardware/sound")
  ];

  extends = [
    "system/filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."system/filesystem/ephemeral-root" = {
      systemPersistence = {
        directories = [ "/var/lib/bluetooth" ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      hardware.bluetooth = {
        enable = true;
        settings = {
          General = {
            Experimental = true;
          };
        };
      };

      systemd.user.services."bluetooth-mpris-proxy" = {
        description = "MPRIS controlling proxy for bluetooth connections";
        after = [
          "network.target"
          "sound.target"
        ];
        wantedBy = [ "default.target" ];
        serviceConfig.ExecStart = "${pkgs.bluez}/bin/mpris-proxy";
      };

      services.blueman.enable = true;

      systemd.user.units."app-blueman@autostart.service".enable = false;

    };
  };
}
