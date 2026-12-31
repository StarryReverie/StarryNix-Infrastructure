{ lib, efLib, ... }:
{
  requires = [
    (efLib.useImplicitly "@root/system/desktop/manager/niri")
    (efLib.useImplicitly "desktop/component/clipboard")
    (efLib.useImplicitly "desktop/component/launcher")
    (efLib.useImplicitly "desktop/component/locker")
    (efLib.useImplicitly "desktop/component/notification")
    (efLib.useImplicitly "desktop/component/taskbar")
    (efLib.useImplicitly "desktop/component/wallpaper")
    (efLib.useExplicitly "desktop/input-method")
    (efLib.useExplicitly "program/alacritty")
  ];

  computation =
    { requisites, extensions, ... }:
    let
      taskbar = requisites."desktop/component/taskbar";
      notification = requisites."desktop/component/notification";
      launcher = requisites."desktop/component/launcher";
      locker = requisites."desktop/component/locker";
      clipboard = requisites."desktop/component/clipboard";
      wallpaper = requisites."desktop/component/wallpaper";
    in
    {
      effects."nixos" = { inputs, pkgs, ... }: {
        users.users."starryreverie".maid = {
          packages = [
            # Supporting utilities
            pkgs.xwayland-satellite
            pkgs.brightnessctl
            pkgs.libnotify
            pkgs.playerctl
            pkgs.brightnessctl

            # System
            pkgs.dconf-editor

            # Files
            pkgs.file-roller

            # Documents
            pkgs.newsflash
            pkgs.papers
            pkgs.textpieces

            # Pictures
            pkgs.loupe
            pkgs.switcheroo

            # Media
            pkgs.eartag
            pkgs.mousai

            # Efficiency
            pkgs.eyedropper
            pkgs.gnome-calculator
            pkgs.gnome-calendar
            pkgs.gnome-clocks
          ];

          file.xdg_config."niri/config.kdl".text =
            let
              renderTemplate =
                template: replacements:
                let
                  names = lib.attrsets.attrNames replacements;
                in
                lib.strings.replaceStrings (lib.lists.map (name: "@${name}@") names) (lib.lists.map (
                  name: builtins.toString replacements.${name}
                ) names) (builtins.readFile template);

              niriConfig = renderTemplate ./niri/config.kdl {
                launcherBind = launcher.run or "false";
                clipboardBind = "${clipboard.select or "false"} --copy ${launcher.runDmenu or "false"} -p Clipboard";
                notificationBind = notification.togglePanel or "false";
                lockerBind = locker.run or "false";
              };
            in
            lib.mkAfter niriConfig;

          systemd.services =
            let
              makeSessionService =
                exec: override:
                let
                  attrs = {
                    serviceConfig = {
                      ExecStart = exec;
                      Slice = "session.slice";
                    };
                    wantedBy = [ "niri-session.target" ];
                    partOf = [ "niri-session.target" ];
                    after = [ "niri-session.target" ];
                  };
                in
                attrs // (override attrs);
            in
            {
              "niri-kanshi" = makeSessionService (lib.getExe pkgs.kanshi) (_: { });

              "niri-swayidle" =
                let
                  lockCommand = locker.run or "true";

                  screensaverCommand =
                    let
                      nurInput = inputs.starrynix-derivations;
                      system = pkgs.stdenvNoCC.hostPlatform.system;
                      screensaverPackage = nurInput.legacyPackages.${system}.nclock-screensaver;
                    in
                    lib.strings.concatStringsSep " " [
                      (lib.getExe screensaverPackage)
                      "--grace-period-secs 30"
                      "--maximum-period-secs 900"
                      "--wallpaper-cmd 'nclock-background --exit-delay-ms 2000'"
                      "--locker-cmd '${lib.escapeShellArg lockCommand}'"
                    ];
                  monitorsOffCommand = "${lib.getExe pkgs.niri} msg action power-off-monitors";
                  monitorsOnCommand = "${lib.getExe pkgs.niri} msg action power-on-monitors";
                  suspendCommand = "${lib.getExe' pkgs.systemd "systemctl"} suspend";

                  swayidle = lib.strings.concatStringsSep " " [
                    (lib.getExe pkgs.swayidle)
                    "timeout 180 ${lib.escapeShellArg screensaverCommand}"
                    "timeout 1085 ${lib.escapeShellArg monitorsOffCommand}"
                    "timeout 1200 ${lib.escapeShellArg suspendCommand}"
                    "resume ${lib.escapeShellArg monitorsOnCommand}"
                    "before-sleep ${lib.escapeShellArg "${monitorsOffCommand}; ${lockCommand}"}"
                    "after-resume ${lib.escapeShellArg monitorsOnCommand}"
                    "lock ${lib.escapeShellArg "${monitorsOffCommand}; ${lockCommand}"}"
                    "unlock ${lib.escapeShellArg monitorsOnCommand}"
                  ];
                in
                makeSessionService swayidle (_: { });

              "niri-sway-audio-idle-inhibit" =
                makeSessionService (lib.getExe pkgs.sway-audio-idle-inhibit)
                  (attrs: {
                    serviceConfig = attrs.serviceConfig // {
                      Restart = "on-failure";
                    };
                    after = attrs.after ++ [ "niri-swayidle.service" ];
                  });

              "niri-polkit-authentication-agent" =
                makeSessionService "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1"
                  (_: { });

              "niri-alacritty" = makeSessionService "${lib.getExe pkgs.alacritty} --daemon" (_: {
                environment = lib.mkForce { };
                stopIfChanged = false;
                restartIfChanged = false;
              });
            }
            // lib.attrsets.optionalAttrs (clipboard != null) {
              "niri-clipboard" = makeSessionService clipboard.run (_: { });
            }
            // lib.attrsets.optionalAttrs (notification != null) {
              "niri-notification" = makeSessionService notification.run (_: { });
            }
            // lib.attrsets.optionalAttrs (taskbar != null) {
              "niri-taskbar" = makeSessionService taskbar.run (_: { });
            }
            // lib.attrsets.optionalAttrs (wallpaper != null) {
              "niri-wallpaper" = makeSessionService wallpaper.run (attrs: {
                after = attrs.after ++ [ "niri-kanshi.service" ];
              });
            };
        };
      };
    };
}
