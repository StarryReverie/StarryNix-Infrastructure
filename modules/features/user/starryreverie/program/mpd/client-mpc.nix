{ lib, efLib, ... }:
{
  requires = [
    (efLib.useExplicitly "program/mpd")
  ];

  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [
          (pkgs.writeShellScriptBin "mpc" ''
            # Mpc connects to a TCP socket by default. We force it to use a Unix
            # domain socket here.
            exec -- ${lib.getExe pkgs.mpc} --host "${requisites."program/mpd".socketAddress}" "$@"
          '')
        ];
      };
    };
  };
}
