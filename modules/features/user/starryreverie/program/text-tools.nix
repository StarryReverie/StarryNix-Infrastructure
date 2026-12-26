{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [
          pkgs.jq
          pkgs.serpl
          pkgs.tokei
        ];
      };
    };
  };
}
