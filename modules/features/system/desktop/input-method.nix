{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      i18n.inputMethod = {
        enable = true;
        type = "fcitx5";

        fcitx5 = {
          waylandFrontend = true;

          addons = [
            pkgs.fcitx5-gtk

            pkgs.fcitx5-pinyin-zhwiki
            pkgs.fcitx5-pinyin-moegirl
            pkgs.fcitx5-pinyin-minecraft
            pkgs.kdePackages.fcitx5-chinese-addons

            pkgs.fcitx5-fluent
          ];
        };
      };

      # Fcitx5 should not be automatically started before the Wayland compositor,
      # otherwise it will occupy the DBus name and prevent other applications from
      # successful initialization.
      systemd.user.units."app-org.fcitx.Fcitx5@autostart.service".enable = false;
    };
  };
}
