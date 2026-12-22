{ lib, efLib, ... }:
{
  extends = [
    "system/filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."system/filesystem/ephemeral-root" = {
      systemPersistence = {
        directories = [ "/var/lib/containers" ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      virtualisation.oci-containers.backend = "podman";

      virtualisation.podman = {
        enable = true;
        dockerCompat = true;

        defaultNetwork.settings = {
          dns_enabled = true;
        };
      };
    };
  };
}
