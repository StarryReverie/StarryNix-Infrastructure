{ lib, efLib, ... }:
{
  requires = [
    (efLib.useExplicitly "network")
  ];

  extends = [
    "system/filesystem/ephemeral-root"
  ];

  schemas.extensions.excludedLanInterfaces = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    description = "LAN Network interfaces that are not managed by the proxy.";
    default = [ ];
  };

  schemas.extensions.excludedAddressRanges = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    description = "Address ranges in CIDR that are not routed by the proxy.";
    default = [ ];
  };

  schemas.extensions.rules = lib.mkOption {
    type = lib.types.listOf (
      lib.types.submodule {
        options.type = lib.mkOption {
          type = lib.types.str;
          description = "Type of the rule entry, e.g. `PROCESS-NAME`, `IP-CIDR`, `DST-PORT`";
        };

        options.pattern = lib.mkOption {
          type = lib.types.str;
          description = "Pattern of the rule entry";
        };

        options.action = lib.mkOption {
          type = lib.types.str;
          description = "Destination proxy group";
        };

        options.noResolve = lib.mkOption {
          type = lib.types.bool;
          description = "Whether to skip DNS query for the matched traffic";
          default = false;
        };
      }
    );
    description = "Clash style routing rules (`rules`)";
    default = [ ];
  };

  schemas.extensions.dnsRules = lib.mkOption {
    type = lib.types.listOf (
      lib.types.submodule {
        options.pattern = lib.mkOption {
          type = lib.types.str;
          description = "Pattern of the rule entry";
        };

        options.destinations = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          description = "Servers used for the matched DNS query traffic";
        };
      }
    );
    description = "Clash style DNS routing rules (`dns.nameserver-policy`)";
    default = [ ];
  };

  computation = { requisites, extensions, ... }: {
    extensions."system/filesystem/ephemeral-root" = {
      systemPersistence = {
        directories = [ "/var/lib/private/mihomo" ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      services.mihomo = {
        enable = true;
        webui = pkgs.metacubexd;
        tunMode = true;
        configFile = config.vaultix.templates."mihomo.yaml".path;
      };

      networking.proxy.default = "http://127.0.0.1:7890";

      networking.firewall.trustedInterfaces = [ "mihomo" ];

      vaultix =
        let
          providers = [
            "coffeecloud"
            "mesl"
          ];

          addIndentation =
            n: content:
            lib.pipe content [
              (lib.strings.splitString "\n")
              (lib.lists.map (line: (lib.strings.replicate n "  ") + line))
              (lib.strings.concatStringsSep "\n")
            ];

          toListEntry = entry: "- \"${entry}\"";
          toListStr = lib.strings.concatMapStringsSep "\n" toListEntry;
        in
        {
          secrets = lib.attrsets.foldAttrs lib.attrsets.recursiveUpdate { } (
            lib.lists.map (name: {
              "mihomo-subscription-${name}".file = ./proxy/${name}.age;
            }) providers
          );

          templates."mihomo.yaml".content = ''
            mixed-port: 7890
            allow-lan: true
            bind-address: "*"
            ipv6: true
            log-level: info
            external-controller: 127.0.0.1:9090

            mode: rule

            tun:
              enable: true
              stack: mixed
              device: mihomo
              auto-route: true
              auto-detect-interface: true
              strict-route: false
              dns-hijack:
                - tcp://any:53
              mtu: 1500
              exclude-interface:
            ${addIndentation 2 (toListStr extensions.excludedLanInterfaces)}
              route-exclude-address:
            ${addIndentation 2 (toListStr extensions.excludedAddressRanges)}

            dns:
              enable: true
              ipv6: true
              default-nameserver:
                - 1.1.1.1
                - 8.8.8.8
                - 9.9.9.9
                - 223.5.5.5
                - 119.29.29.29
              nameserver:
                - https://doh.pub/dns-query
                - https://dns.alidns.com/dns-query
              proxy-server-nameserver:
                - https://doh.pub/dns-query
                - https://dns.alidns.com/dns-query
              nameserver-policy:
            ${addIndentation 2 (
              lib.strings.concatMapStringsSep "\n" (entry: ''
                "${entry.pattern}":
                ${addIndentation 1 (toListStr entry.destinations)}
              '') extensions.dnsRules
            )}
              enhanced-mode: redir-host
              respect-rules: true
              listen: 127.0.0.1:1053

            sniffer:
              enable: true
              force-dns-mapping: true
              parse-pure-ip: true
              override-destination: true
              sniff:
                HTTP:
                  ports: [80, 8080-8880]
                  override-destination: true
                TLS:
                  ports: [443, 8443]
                QUIC:
                  ports: [443, 8443]

            geodata-mode: true
            geo-auto-update: true
            geo-update-interval: 24
            geox-url:
              geoip: https://testingcf.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@release/geoip.dat
              geosite: https://testingcf.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@release/geosite.dat
              mmdb: https://testingcf.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@release/country.mmdb

            proxy-providers:
            ${addIndentation 1 (
              lib.strings.concatMapStringsSep "\n" (provider: ''
                ${provider}:
                  type: http
                  url: ${config.vaultix.placeholder."mihomo-subscription-${provider}"}
                  interval: 7200
                  path: ./${provider}-nodes.yaml
                  override:
                    additional-prefix: "[${provider}] "
                  health-check:
                    enable: true
                    url: https://www.gstatic.com/generate_204
                    interval: 300
                    timeout: 5000
                    lazy: true
                    expected-status: 204
              '') providers
            )}

            proxy-groups:
              - name: PROXY
                type: select
                proxies:
                  - AUTO
                use:
            ${addIndentation 3 (toListStr providers)}
              - name: AUTO
                type: url-test
                use:
            ${addIndentation 3 (toListStr providers)}
                url: http://www.gstatic.com/generate_204
                interval: 300
                tolerance: 50

            rules:
            ${addIndentation 1 (
              lib.strings.concatMapStringsSep "\n" (
                entry:
                if entry.noResolve then
                  "- ${entry.type},${entry.pattern},${entry.action},no-resolve"
                else
                  "- ${entry.type},${entry.pattern},${entry.action}"
              ) extensions.rules
            )}
              - GEOSITE,private,DIRECT
              - GEOIP,private,DIRECT,no-resolve
              - GEOSITE,geolocation-!cn,PROXY
              - GEOIP,!cn,PROXY
              - MATCH,DIRECT
          '';
        };
    };
  };
}
