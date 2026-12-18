{ lib, efLib, ... }:
{
  requires = [
    (efLib.useExplicitly "network")
  ];

  extends = [
    "system/filesystem/ephemeral-root"
  ];

  schemas.extensions.allowedLanInterfaces = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    description = "LAN Network interfaces that are allowed to be managed by the proxy.";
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
          ];

          addIndentation =
            n: content:
            lib.pipe content [
              (lib.strings.splitString "\n")
              (lib.lists.map (line: (lib.strings.replicate n "  ") + line))
              (lib.strings.concatStringsSep "\n")
            ];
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
              dns-hijack:
                - any:53
                - tcp://any:53
              mtu: 1500

            dns:
              enable: true
              ipv6: true
              default-nameserver:
                - 8.8.8.8
              nameserver:
                - https://doh.pub/dns-query
                - https://dns.alidns.com/dns-query
              proxy-server-nameserver:
                - https://doh.pub/dns-query
                - https://dns.alidns.com/dns-query
              enhanced-mode: redir-host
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
              lib.pipe providers [
                (lib.lists.map (provider: ''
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
                ''))
                (lib.strings.concatStringsSep "\n")
              ]
            )}

            proxy-groups:
              - name: PROXY
                type: select
                proxies:
                  - AUTO
                use:
            ${addIndentation 3 (
              lib.pipe providers [
                (lib.lists.map (provider: "- ${provider}"))
                (lib.strings.concatStringsSep "\n")
              ]
            )}
              - name: AUTO
                type: url-test
                use:
            ${addIndentation 3 (
              lib.pipe providers [
                (lib.lists.map (provider: "- ${provider}"))
                (lib.strings.concatStringsSep "\n")
              ]
            )}
                url: http://www.gstatic.com/generate_204
                interval: 300
                tolerance: 50

            rules:
              - GEOSITE,private,DIRECT
              - GEOSITE,cn,DIRECT
              - GEOIP,private,DIRECT,no-resolve
              - GEOIP,CN,DIRECT,no-resolve
              - MATCH,PROXY
          '';
        };
    };
  };
}
