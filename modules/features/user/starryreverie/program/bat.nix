{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [ pkgs.bat ];

        file.xdg_config."bat/config".text = ''
          --style="-changes,-numbers,-snip"
          --theme="OneHalfDark"
        '';
      };
    };
  };
}
