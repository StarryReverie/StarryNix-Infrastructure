{ lib, efLib, ... }:
{
  requires = [
    (efLib.useExplicitly "network")
  ];

  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      networking.nameservers = lib.mkDefault [
        "1.1.1.1"
        "8.8.8.8"
      ];
    };
  };
}
