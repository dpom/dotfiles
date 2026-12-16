{
  config,
  lib,
  ...
}:
{
  options = {
    dpom-solaar.enable = lib.mkEnableOption "Add solaar service";
  };

  config = lib.mkIf config.dpom-solaar.enable {
    programs.solaar = {
      enable = true;
      userService = {
        enable = true;
        window = "hide"; # show, hide, only
        batteryIcons = "regular"; # regular, symbolic, solaar
      };
    };
  };
}
