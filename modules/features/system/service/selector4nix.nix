{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      services.selector4nix.enable = true;

      services.selector4nix.configureSubstituter = "overwrite";
      services.selector4nix.enablePersistentCaching = true;

      services.selector4nix.settings = {
        server = {
          ip = "127.0.0.1";
          port = 5496;
        };

        substituters = [
          {
            url = "https://cache.nixos.org/";
            priority = 40;
          }
          {
            url = "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store/";
            priority = 30;
          }
          {
            url = "https://mirrors.ustc.edu.cn/nix-channels/store/";
            priority = 30;
          }
          {
            url = "https://mirror.sjtu.edu.cn/nix-channels/store/";
            priority = 50;
          }
          {
            url = "https://nix-community.cachix.org/";
            priority = 40;
          }

          {
            url = "https://drvgraph.cachix.org/";
            priority = 40;
          }
          {
            url = "https://selector4nix.cachix.org/";
            priority = 40;
          }
          {
            url = "https://starrynix-derivations.cachix.org/";
            priority = 40;
          }
        ];
      };
    };
  };
}
