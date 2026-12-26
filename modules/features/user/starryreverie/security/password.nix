{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      users.users.starryreverie = {
        hashedPassword = "$y$j9T$JqXWG6rQ/s06t5sPLrO9q.$cajpsiN78j2kwgbZ2WSH4WWFblhUL57qjfFpixt3UP2";
      };
    };
  };
}
