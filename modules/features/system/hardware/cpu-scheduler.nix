{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      services.scx-loader.enable = true;

      services.scx-loader.config.default_sched = "scx_lavd";
    };
  };
}
