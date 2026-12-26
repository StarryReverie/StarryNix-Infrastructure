{ lib, efLib, ... }:
{
  schemas.extensions.default = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    description = "Default applications for each MIME type";
    default = { };
  };

  schemas.extensions.added = lib.mkOption {
    type = lib.types.attrsOf (lib.types.listOf lib.types.str);
    description = "Added applications for each MIME type";
    default = { };
  };

  schemas.extensions.removed = lib.mkOption {
    type = lib.types.attrsOf (lib.types.listOf lib.types.str);
    description = "Removed applications for each MIME type";
    default = { };
  };

  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      users.users."starryreverie".maid = {
        file.xdg_config."mimeapps.list".text = ''
          [Default Applications]
          ${lib.pipe extensions.default [
            (lib.attrsets.mapAttrsToList (mime: app: "${mime}=${app}"))
            (lib.strings.concatStringsSep "\n")
          ]}

          [Added Applications]
          ${lib.pipe extensions.added [
            (lib.attrsets.mapAttrsToList (mime: apps: "${mime}=${lib.strings.concatStringsSep ";" apps}"))
            (lib.strings.concatStringsSep "\n")
          ]}

          [Removed Applications]
          ${lib.pipe extensions.removed [
            (lib.attrsets.mapAttrsToList (mime: apps: "${mime}=${lib.strings.concatStringsSep ";" apps}"))
            (lib.strings.concatStringsSep "\n")
          ]}
        '';
      };
    };
  };
}
