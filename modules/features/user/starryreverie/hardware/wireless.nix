{ lib, efLib, ... }:
{
  extends = [
    "system/hardware/network/wireless"
  ];

  computation = { requisites, extensions, ... }: {
    extensions."system/hardware/network/wireless" = {
      allowedUsers = [
        "starryreverie"
      ];
    };
  };
}
