{ lib, efLib, ... }:
{
  requires = [
    (efLib.useExplicitly "wireless")
  ];

  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      vaultix.secrets."wireless-secrets.env".file = ./wireless-secrets.env.age;

      networking.networkmanager.ensureProfiles = {
        environmentFiles = [ config.vaultix.secrets."wireless-secrets.env".path ];

        profiles."BIT-Mobile" = {
          connection = {
            id = "BIT-Mobile";
            type = "wifi";
          };
          wifi = {
            mode = "infrastructure";
            ssid = "BIT-Mobile";
          };
          wifi-security = {
            key-mgmt = "wpa-eap";
          };
          "802-1x" = {
            eap = "peap";
            identity = "$IDENTITY_BIT_MOBILE";
            password = "$PASSWORD_BIT_MOBILE";
            phase2-auth = "mschapv2";
          };
          ipv4 = {
            method = "auto";
            ignore-auto-dns = true;
            route1 = "10.63.0.0/16,10.63.0.1,100";
          };
          ipv6 = {
            method = "auto";
            ignore-auto-dns = true;
            addr-gen-mode = "default";
          };
        };

        profiles."ChinaNet-1202-5G" = {
          connection = {
            id = "ChinaNet-1202-5G";
            type = "wifi";
          };
          wifi = {
            mode = "infrastructure";
            ssid = "ChinaNet-1202-5G";
          };
          wifi-security = {
            key-mgmt = "wpa-psk";
            auth-alg = "open";
            psk = "$PASSWORD_CHINANET_1202_5G";
          };
          ipv4 = {
            method = "auto";
            ignore-auto-dns = true;
          };
          ipv6 = {
            method = "auto";
            ignore-auto-dns = true;
            addr-gen-mode = "default";
          };
        };
      };
    };
  };
}
