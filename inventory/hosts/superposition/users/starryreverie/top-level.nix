{
  config,
  lib,
  pkgs,
  ...
}:
{
  users.users.starryreverie = {
    enable = true;
    uid = 1000;
    group = config.users.groups.starryreverie.name;
    isNormalUser = true;
    extraGroups = [ "wheel" ];
  };

  users.groups.starryreverie = {
    gid = config.users.users.starryreverie.uid;
  };
}
