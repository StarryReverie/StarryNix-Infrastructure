{ lib, efLib, ... }:
{
  extends = [
    "system/filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."system/filesystem/ephemeral-root" = {
      systemPersistence = {
        directories = [ "/var/lib/fail2ban" ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      services.fail2ban = {
        enable = true;
        maxretry = 5;
        bantime = "1h";

        bantime-increment = {
          enable = true;
          multipliers = "1 2 4 8 16 32 64 128 256";
          maxtime = "168h";
          overalljails = true;
        };
      };
    };
  };
}
