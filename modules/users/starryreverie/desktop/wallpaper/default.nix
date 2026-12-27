{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  selfCfg = config.custom.users.starryreverie or { };
  customCfg = selfCfg.desktop.wallpaper or { };
in
{
  config = {
    custom.users.starryreverie = {
      desktop.wallpaper = lib.mkIf (customCfg.enable or false) {
        wallpaperPath =
          let
            nurInput = inputs.starrynix-resources;
            system = pkgs.stdenvNoCC.hostPlatform.system;
            wallpaperPackage = nurInput.legacyPackages.${system}.wallpaperPackages.anime-girls;
            wallpaperPath = "${wallpaperPackage.wallpaperDir}/haowallpaper-17799466375433600.jpg";
          in
          wallpaperPath;
      };
    };
  };
}
