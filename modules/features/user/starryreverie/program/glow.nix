{
  lib,
  efLib,
  extraArgs,
  ...
}:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [
          (extraArgs.inputs.wrapper-manager.lib.wrapWith pkgs {
            basePackage = pkgs.glow;

            prependFlags = [
              "--pager"
              "--width=0"
            ];
          })
        ];
      };
    };
  };
}
