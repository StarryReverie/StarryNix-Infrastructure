{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      console = {
        earlySetup = true;
        packages = [ pkgs.terminus_font ];
        font = "${pkgs.terminus_font}/share/consolefonts/ter-d24b.psf.gz";
      };
    };
  };
}
