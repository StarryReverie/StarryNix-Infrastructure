{ lib, efLib, ... }:
{
  extends = [
    "system/service/libvirt"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."system/service/libvirt" = {
      allowedUsers = [
        "starryreverie"
      ];
    };
  };
}
