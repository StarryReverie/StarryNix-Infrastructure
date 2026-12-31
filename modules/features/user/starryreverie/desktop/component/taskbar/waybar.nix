{
  lib,
  efLib,
  extraArgs,
  ...
}:
{
  requires = [
    (efLib.useExplicitly "@root/system/hardware/bluetooth")
    (efLib.useExplicitly "@root/system/hardware/sound")
    (efLib.useExplicitly "@root/system/desktop/font")
    (efLib.useImplicitly "desktop/component/launcher")
    (efLib.useImplicitly "desktop/component/locker")
    (efLib.useImplicitly "desktop/component/notification")
  ];

  extends = [
    "desktop/component/taskbar"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."desktop/component/taskbar" = {
      implementation = {
        run =
          let
            waybar = extraArgs.inputs.wrapper-manager.lib.wrapWith extraArgs.pkgs {
              basePackage = extraArgs.pkgs.waybar;

              pathAdd = [
                extraArgs.pkgs.wireplumber
                extraArgs.pkgs.helvum
                extraArgs.pkgs.blueman
                extraArgs.pkgs.brightnessctl
              ];
            };
          in
          lib.getExe waybar;
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        file.xdg_config."waybar/config.jsonc".source =
          let
            launcher = requisites."desktop/component/launcher";
            locker = requisites."desktop/component/locker";
            notification = requisites."desktop/component/notification";
          in
          pkgs.replaceVars ./waybar/config.jsonc {
            "launcherRun" = if launcher == null then "" else launcher.run;
            "lockerRun" = if locker == null then "" else locker.run;
            "notificationTogglePanel" = if notification == null then "" else notification.togglePanel;
            "notificationToggleDnd" = if notification == null then "" else notification.toggleDnd;
            "DEFAULT_AUDIO_SINK" = null;
          };

        file.xdg_config."waybar/style.css".source = ./waybar/style.css;
      };
    };
  };
}
