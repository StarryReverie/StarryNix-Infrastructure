{ lib, efLib, ... }:
{
  schemas.extensions.supportedLocales = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    description = "Locales that the system should support.";
    default = [ ];
    example = [ "zh_CN.UTF-8/UTF-8" ];
  };

  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      i18n.defaultLocale = "en_US.UTF-8";
      i18n.extraLocales = lib.lists.uniqueStrings extensions.supportedLocales;
    };
  };
}
