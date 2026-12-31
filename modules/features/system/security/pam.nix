{ lib, efLib, ... }:
{
  schemas.extensions.services = lib.mkOption {
    type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
    description = "PAM services";
    default = { };
  };

  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      security.pam.services = extensions.services;
    };
  };
}
