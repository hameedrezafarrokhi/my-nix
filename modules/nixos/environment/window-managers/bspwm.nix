{ config, pkgs, lib, admin, ... }:

{ config = lib.mkIf (builtins.elem "bspwm" config.my.window-managers) {

  services.xserver.windowManager.bspwm = {
    enable = true;
   #package = pkgs.bspwm;
    package = config.home-manager.users.${admin}.xsession.windowManager.bspwm.package;
   #configFile = "${pkgs.bspwm}/share/doc/bspwm/examples/bspwmrc";
    sxhkd = {
      package = pkgs.sxhkd;
     #configFile = "${pkgs.bspwm}/share/doc/bspwm/examples/sxhkdrc";
    };
  };

  environment.systemPackages = [
   #pkgs.bsp-layout
  ];

    # ACTION=="change", SUBSYSTEM=="drm", RUN+="${pkgs.su}/bin/su m --command='systemctl --user start bspwm-reload.service'"
 #services.udev.extraRules = ''
 #  ACTION=="add|remove", SUBSYSTEM=="drm", RUN+="${pkgs.systemd}/bin/systemctl --user start bspwm-reload.service"
 #'';

};}
