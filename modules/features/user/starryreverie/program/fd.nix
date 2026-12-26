{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        packages = [ pkgs.fd ];

        file.xdg_config."fd/ignore".text = ''
          **/node_modules/**
          **/dist/**
          **/{,_}build/**
          **/target/**
          **/{,.}venv/**
          **/__pycache__/**
          **/vendor/**
          **/.gradle/**
        '';
      };
    };
  };
}
