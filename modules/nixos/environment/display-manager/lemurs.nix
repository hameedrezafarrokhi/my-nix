{ config, pkgs, lib, ... }:

{ config = lib.mkIf (config.my.display-manager == "lemurs") {

  services.xserver.enable = true;

  services.displayManager.lemurs = {
    enable = true;
    package = pkgs.lemurs;
   #settings = { };
  };

};}
