{ config, pkgs, lib, ... }:

{ config = lib.mkIf (config.my.apps.libreoffice.enable) {

  programs.libreoffice = {

    enable = true;

    package = pkgs.libreoffice-stable;

   #settings = { };

  };

};}
