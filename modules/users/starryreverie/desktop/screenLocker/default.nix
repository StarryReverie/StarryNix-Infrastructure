{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  selfCfg = config.custom.users.starryreverie or { };
  customCfg = selfCfg.desktop.screenLocker or { };
in
{
  config = lib.mkIf (customCfg.enable or false) {
    users.users.starryreverie.maid = {
      packages = [ pkgs.hyprlock ];

      file.xdg_config."hypr/hyprlock.conf".source =
        let
          nurInput = inputs.starrynix-resources;
          system = pkgs.stdenvNoCC.hostPlatform.system;
          wallpaperPackage = nurInput.legacyPackages.${system}.wallpaperPackages.minimalism;
        in
        pkgs.replaceVars ./hyprlock.conf {
          backgroundPath = "${wallpaperPackage.wallpaperDir}/wallhaven-2y2wg6.jpg";
        };
    };
  };
}
