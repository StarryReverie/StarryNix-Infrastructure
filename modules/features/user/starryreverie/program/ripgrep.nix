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
            basePackage = pkgs.ripgrep;

            prependFlags = [
              "--smart-case"

              "--glob=!**/node_modules/**"
              "--glob=!**/dist/**"
              "--glob=!**/{,_}build/**"
              "--glob=!**/target/**"
              "--glob=!**/{,.}venv/**"
              "--glob=!**/__pycache__/**"
              "--glob=!**/vendor/**"
              "--glob=!**/pkg/**"
              "--glob=!**/bin/**"
              "--glob=!**/.gradle/**"
            ];
          })
        ];
      };
    };
  };
}
