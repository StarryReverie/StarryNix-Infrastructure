{ lib, efLib, ... }:
{
  extends = [
    "core/shell"
    "filesystem/ephemeral-root"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."core/shell" = {
      runCommand = ''
        # ===== Zoxide integration
        eval "$(zoxide init zsh --cmd cd)"
      '';
    };

    extensions."filesystem/ephemeral-root" = {
      userPersistence = {
        directories = [
          ".local/share/zoxide"
        ];
      };
    };

    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [ pkgs.zoxide ];
      };
    };
  };
}
