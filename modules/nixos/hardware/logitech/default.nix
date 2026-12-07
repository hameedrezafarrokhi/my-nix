{ config, pkgs, lib, ... }:

let

  cfg = config.my.hardware.logitech;

in

{

  options.my.hardware.logitech.enable = lib.mkEnableOption "enable logi peripherals";

  config = lib.mkIf cfg.enable {

    hardware.logitech = {
      wireless = {
        enable = true;
        enableGraphical = true;
      };
    };

    programs.openlogi = {
      package = pkgs.openlogi;
      enable = true;
    };

    programs.solaar = {
      enable = true;
      package = pkgs.solaar;
      userService = {
        enable = true;
        window = "hide"; # one of "show", "hide", "only"
       #extraArgs = [ "--restart-on-wake-up" ];
        batteryIcons = "regular";  # one of "regular", "symbolic", "solaar"
      };
    };

  };

}
