{ config, pkgs, lib, mypkgs, ... }:

{ config = lib.mkIf (builtins.elem "nimdow" config.my.window-managers) {

  services.xserver.windowManager.nimdow = {
    enable = true;
    package = mypkgs.old-stable.nimdow;
  };

};}
