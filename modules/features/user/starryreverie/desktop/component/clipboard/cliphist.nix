{
  lib,
  efLib,
  extraArgs,
  ...
}:
{
  extends = [
    "desktop/component/clipboard"
  ];

  computation =
    { requisites, extensions, ... }:
    let
      clipboardSelect = extraArgs.pkgs.replaceVarsWith {
        src = ./cliphist/clipboard-select.sh;
        replacements = {
          "fzf" = lib.getExe extraArgs.pkgs.fzf;
          "cliphist" = lib.getExe extraArgs.pkgs.cliphist;
          "wlCopy" = lib.getExe' extraArgs.pkgs.wl-clipboard "wl-copy";
        };
        name = "clipboard-select";
        dir = "bin";
        isExecutable = true;
      };
    in
    {
      extensions."desktop/component/clipboard" = {
        implementation = {
          run = "${lib.getExe' extraArgs.pkgs.wl-clipboard "wl-paste"} --watch ${lib.getExe extraArgs.pkgs.cliphist} store";
          select = "${clipboardSelect}/bin/clipboard-select";
        };
      };

      effects."nixos" = { config, pkgs, ... }: {
        users.users."starryreverie".maid = {
          packages = [
            pkgs.wl-clipboard
            pkgs.cliphist
            clipboardSelect
          ];
        };
      };
    };
}
