{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      services.keyd.enable = true;

      services.keyd.keyboards.default = {
        ids = [ "*" ];
        settings.main = {
          capslock = "overload(control, esc)";
          esc = "capslock";
          mouse1 = "overload(alt, mouse1)";
          mouse2 = "overload(meta, mouse2)";
        };
      };

      # Make palm rejection work with keyd.
      # See <https://github.com/rvaiya/keyd/issues/723>.
      environment.etc."libinput/local-overrides.quirks".text = ''
        [Serial Keyboards]
        MatchUdevType=keyboard
        MatchName=keyd virtual keyboard
        AttrKeyboardIntegration=internal
      '';
    };
  };
}
