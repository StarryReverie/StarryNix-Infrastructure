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

    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGfMp8TSE9+MYV4dPMxt9fDzA+gvowO7BkFimhpJ1k5I starryreverie@entanglement"
    ];
  };

  users.groups.starryreverie = {
    gid = config.users.users.starryreverie.uid;
  };
}
