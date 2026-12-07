{ config, pkgs, lib, ... }:

{ config = lib.mkIf (config.my.hardware.cpu.opt == "intel-lpmd") {

  services.intel-lpmd = {
    package = pkgs.intel-lpmd;
    enable = true;
   #configOverrides = { };
   #configFile = ;
  };

};}
