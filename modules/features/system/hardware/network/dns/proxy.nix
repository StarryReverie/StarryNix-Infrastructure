{ lib, efLib, ... }:
{
  requires = [
    (efLib.useExplicitly "dns")
  ];

  extends = [
    "system/hardware/network/proxy"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."system/hardware/network/proxy" = {
      dnsRules = [
        {
          pattern = "geosite:geolocation-!cn";
          destinations = [ "127.0.0.53:5553" ];
        }
      ];
    };

    effects."nixos" = { config, pkgs, ... }: {
      networking.nameservers = lib.mkForce [ "127.0.0.53:5553" ];

      services.dnscrypt-proxy = {
        enable = true;
        settings = {
          listen_addresses = [ "127.0.0.53:5553" ];

          bootstrap_resolvers = [
            "1.1.1.1:53"
            "8.8.8.8:53"
            "9.9.9.9:53"
            "223.5.5.5:53"
            "119.29.29.29:53"
          ];

          sources.public-resolvers = {
            urls = [ "https://download.dnscrypt.info/resolvers-list/v2/public-resolvers.md" ];
            cache_file = "/var/cache/dnscrypt-proxy/public-resolvers.md";
            minisign_key = "RWQf6LRCGA9i53mlYecO4IzT51TGPpvWucNSCh1CBM0QTaLn73Y7GFO3";
            refresh_delay = 72;
          };
        };
      };
    };
  };
}
