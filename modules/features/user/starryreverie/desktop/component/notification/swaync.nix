{
  lib,
  efLib,
  extraArgs,
  ...
}:
{
  extends = [
    "desktop/component/notification"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."desktop/component/notification" = {
      implementation = {
        run = lib.getExe' extraArgs.pkgs.swaynotificationcenter "swaync";
        togglePanel = "${lib.getExe' extraArgs.pkgs.swaynotificationcenter "swaync-client"} --toggle-panel --skip-wait";
        toggleDnd = "${lib.getExe' extraArgs.pkgs.swaynotificationcenter "swaync-client"} --toggle-dnd --skip-wait";
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [ pkgs.swaynotificationcenter ];

        file.xdg_config."swaync/config.json".source = ./swaync/config.json;
        file.xdg_config."swaync/style.css".source = ./swaync/style.css;
      };
    };
  };
}
