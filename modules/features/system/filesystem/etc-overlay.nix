{ lib, efLib, ... }:
{
  requires = [
    (efLib.useExplicitly "system/filesystem/ephemeral-root")
  ];

  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      system.etc.overlay.enable = true;
      # Immutable etc overlay even prevents preservation from working.
      system.etc.overlay.mutable = true;
    };
  };
}
