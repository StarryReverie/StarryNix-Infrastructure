{
  lib,
  efLib,
  extraArgs,
  ...
}:
{
  extends = [
    "desktop/component/wallpaper"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."desktop/component/wallpaper" = {
      implementation = {
        run =
          let
            nurInput = extraArgs.inputs.starrynix-resources;
            system = extraArgs.pkgs.stdenvNoCC.hostPlatform.system;
            wallpaperPackage = nurInput.legacyPackages.${system}.wallpaperPackages.anime-girls;
            wallpaperPath = "${wallpaperPackage.wallpaperDir}/haowallpaper-17799466375433600.jpg";

            manager = extraArgs.pkgs.writeShellApplication {
              name = "awww-manager";

              runtimeInputs = [
                extraArgs.pkgs.awww
                extraArgs.pkgs.coreutils
                extraArgs.pkgs.procps
              ];

              inheritPath = false;

              text = ''
                awww-daemon --no-cache &
                trap 'pkill awww-daemon || true' EXIT

                show_image() {
                  original_image="$1"
                  # Showing wallpaper may fail right after the startup of the daemon
                  while true; do
                    awww img "$original_image" && break
                    sleep 0.25
                  done
                }

                if [ -f "${wallpaperPath}" ]; then
                  show_image "${wallpaperPath}"
                  sleep infinity
                elif [ -d "${wallpaperPath}" ]; then
                  while true; do
                    for image in ${wallpaperPath}/*.{jpg,jpeg,png,gif,bmp,tif,tiff,webp,heic,avif}; do
                      if [ -f "$image" ]; then
                        show_image "$image"
                        sleep 300
                      fi
                    done
                  done
                fi
              '';
            };
          in
          lib.getExe manager;
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [ pkgs.awww ];
      };
    };
  };
}
