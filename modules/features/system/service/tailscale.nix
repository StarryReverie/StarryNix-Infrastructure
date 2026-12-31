{ lib, efLib, ... }:
{
  extends = [
    "system/filesystem/ephemeral-root"
    "system/hardware/network/proxy"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."system/filesystem/ephemeral-root" = {
      systemPersistence = {
        directories = [ "/var/lib/tailscale" ];
      };
    };

    extensions."system/hardware/network/proxy" = {
      excludedLanInterfaces = [
        "tailscale0"
      ];

      excludedAddressRanges = [
        "100.64.0.0/10"
        "fd7a:115c:a1e0::/48"
      ];

      rules = [
        {
          type = "PROCESS-NAME";
          pattern = "tailscaled";
          action = "DIRECT";
        }
        {
          type = "IP-CIDR";
          pattern = "100.64.0.0/10";
          action = "DIRECT";
          noResolve = true;
        }
        {
          type = "IP-CIDR6";
          pattern = "fd7a:115c:a1e0::/48";
          action = "DIRECT";
          noResolve = true;
        }
      ];

      dnsRules = lib.mkBefore [
        {
          pattern = "+.ts.net";
          destinations = [ "100.100.100.100" ];
        }
      ];
    };

    effects."nixos" = { config, pkgs, ... }: {
      services.tailscale.enable = true;
    };
  };
}
