{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  config = lib.mkMerge [
    # StarryNix-Infrastructure
    {
      starrynix-infrastructure.host = {
        deployment = {
          inherit (inputs.self) nodeConfigurations;
          enabledClusters = [ ];
        };

        networking = {
          externalInterfaces = [
            "wlp3s0"
            "tailscale0"
          ];

          forwardPorts = [
            {
              protocol = "tcp";
              sourcePort = 8081;
              toCluster = "nextcloud";
              toNode = "main";
              destinationPort = 80;
            }
          ];
        };
      };

      preservation.preserveAt."/nix/persistence" = {
        directories = [
          "/var/lib/microvms"
        ];
      };
    }

    # Transparent Proxy
    {
      # FIXME: Extends feature "system/hardware/network/proxy"
      # custom.system.services.transparentProxy = {
      #   lanInterfaces = config.starrynix-infrastructure.host.networking.internalInterfaces;
      # };
    }
  ];
}
