{
  lib,
  efLib,
  extraArgs,
  ...
}:
{
  extends = [
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".config/QQ"
        ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [
          (extraArgs.inputs.wrapper-manager.lib.wrapWith pkgs {
            basePackage = pkgs.qq;
            prependFlags = [ "--disable-gpu" ];
          })
        ];
      };
    };
  };
}
