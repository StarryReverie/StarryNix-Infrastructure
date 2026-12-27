{
  lib,
  efLib,
  extraArgs,
  ...
}:
{
  extends = [
    "core/environment"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/environment" = {
      anySessions = {
        "QT_QPA_PLATFORMTHEME" = "qt6ct:qt5ct";
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [
          pkgs.libsForQt5.qt5ct
          pkgs.libsForQt5.qtstyleplugin-kvantum
          pkgs.kdePackages.qt6ct
          pkgs.kdePackages.qtstyleplugin-kvantum
        ];

        file.xdg_config =
          let
            nurInput = extraArgs.inputs.starrynix-derivations;
            system = pkgs.stdenvNoCC.hostPlatform.system;

            kvlibadwaita = nurInput.legacyPackages.${system}.kvlibadwaita.overrideAttrs {
              # Kvantum tries to modify the files directly when applying customizations
              postFixup = ''
                for file in $out/share/Kvantum/KvLibadwaita/*.kvconfig; do
                  substituteInPlace $file --replace-fail 'tooltip_delay=0' 'tooltip_delay=-1'
                done
              '';
            };
          in
          {
            "Kvantum/KvLibadwaita".source = "${kvlibadwaita}/share/Kvantum/KvLibadwaita";

            "Kvantum/kvantum.kvconfig".text = ''
              [General]
              theme = KvLibadwaitaDark
            '';

            "qt5ct/qt5ct.conf".source = pkgs.replaceVars ./qt/qt5ct.conf {
              colorSchemePath = pkgs.libsForQt5.qt5ct + /share/qt5ct/colors/darker.conf;
              iconTheme = "Reversal-dark";
              style = "kvantum-dark";
              font = "Open Sans";
            };

            "qt6ct/qt6ct.conf".source = pkgs.replaceVars ./qt/qt6ct.conf {
              colorSchemePath = pkgs.kdePackages.qt6ct + /share/qt6ct/colors/darker.conf;
              iconTheme = "Reversal-dark";
              style = "kvantum-dark";
              font = "Open Sans";
            };
          };
      };
    };
  };
}
