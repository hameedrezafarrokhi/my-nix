{ config, pkgs, lib, ... }:

{ config = lib.mkIf (config.my.hardware.cpu.opt == "watt") {

  services.watt = {

    enable = true;
    package = pkgs.watt;

   #extraFlags = [ ];

   #settings = { };

  };

};}
