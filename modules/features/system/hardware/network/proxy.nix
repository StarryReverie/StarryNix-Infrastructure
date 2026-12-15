{ lib, efLib, ... }:
{
  requires = [
    (efLib.useExplicitly "network")
  ];

  extends = [
    "system/filesystem/ephemeral-root"
  ];

  schemas.extensions.wanInterfaces = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    description = ''
      All network interfaces that connect to the WAN. If none is specified, automatic detection will
      be enabled.
    '';
    default = [ ];
  };

  schemas.extensions.lanInterfaces = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    description = "All network interfaces that connect to the LAN.";
    default = [ ];
  };

  computation = { requisites, extensions, ... }: {
    extensions."system/filesystem/ephemeral-root" = {
      systemPersistence = {
        directories = [ "/var/lib/private/mihomo" ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      services.dae = {
        enable = true;

        config =
          let
            concatInterfaces =
              interfaces: empty:
              let
                xs = lib.lists.uniqueStrings interfaces;
              in
              if xs != [ ] then lib.strings.concatStringsSep "," xs else empty;
          in
          ''
            node {
              mihomo: 'socks://localhost:7890'
            }

            global {
              tproxy_port: 12345
              tproxy_port_protect: true
              so_mark_from_dae: 0x9
              log_level: info

              wan_interface: '${concatInterfaces extensions.wanInterfaces "auto"}'
              lan_interface: '${concatInterfaces extensions.lanInterfaces ""}'

              auto_config_kernel_parameter: true

              tcp_check_url: 'http://cp.cloudflare.com,1.1.1.1,2606:4700:4700::1111'
              tcp_check_http_method: HEAD
              udp_check_dns: 'dns.google:53,8.8.8.8,2001:4860:4860::8888'
              check_interval: 30s
              check_tolerance: 50ms

              dial_mode: domain
              sniffing_timeout: 100ms

              tls_implementation: tls
              allow_insecure: false
            }

            group {
              proxy {
                policy: min_moving_avg
              }
            }

            routing {
              pname(NetworkManager) -> direct
              pname(systemd-networkd) -> direct
              pname(mihomo) -> direct
              pname(dnsproxy) -> must_direct
              pname(tailscaled) -> must_direct

              dip(224.0.0.0/3, 'ff00::/8') -> direct
              dip(geoip:private) -> direct
              domain(suffix: tailscale.com) -> direct

              dport(22) -> direct

              dip(geoip:cn) -> direct
              domain(geosite:cn) -> direct

              fallback: proxy
            }
          '';
      };

      services.mihomo = {
        enable = true;
        webui = pkgs.metacubexd;
        configFile = config.vaultix.templates."mihomo.yaml".path;
      };

      vaultix =
        let
          providers = [
            "coffeecloud"
            "wgetcloud"
            "wgetcloud2"
            "xsus"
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
              - GEOIP,CN,DIRECT
              - MATCH,PROXY
          '';
        };
    };
  };
}
