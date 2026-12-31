{ lib, efLib, ... }:
{
  extends = [
    "core/shell"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/shell" = {
      aliases = {
        "ff" = "fastfetch";
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [ pkgs.fastfetch-unwrapped ];
      };
    };
  };
}
