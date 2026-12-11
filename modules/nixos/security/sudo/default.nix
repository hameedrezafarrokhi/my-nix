{ config, pkgs, lib, ... }:

let

  cfg = config.my.security.sudo;

in

{

  options.my.security.sudo.enable = lib.mkEnableOption "enable sudo";

  config = lib.mkIf cfg.enable {

    security = {

      sudo = {
        enable = false;
        package = pkgs.sudo;
        wheelNeedsPassword = false;
        execWheelOnly = false;
        keepTerminfo = true;

       #extraRules = [
       #  {
       #    groups = [ "wheel" ];
       #    commands = [
       #     { command = "ALL"; options = [ "NOPASSWD" ];}
       #    ];
       #  }
       #];

       #extraConfig = ''  '';
       #defaultOptions = [ "SETENV" ];
       #configFile = ''  '';
      };

     #sudo-rs = {                          # only one of "sudo" or "sudo-rs" must exist, not both
     #  enable = true;
     #  package = pkgs.sudo-rs;
     #  wheelNeedsPassword = false;
     #  execWheelOnly = false;
     # #extraRules = [  ];
     # #extraConfig = ''  '';
     # #defaultOptions = [ "SETENV" ];
     # #configFile = ''  '';
     #};

     #please = {                            # a sudo alternative to run commnads
     #  enable = true;
     #  wheelNeedsPassword = false;
     #  package = pkgs.please;
     # #settings = {                        # this is an example
     # #  jim_edit_etc_hosts_as_root = {
     # #    editmode = 644;
     # #    name = "jim";
     # #    require_pass = true;
     # #    rule = "/etc/hosts";
     # #    target = "root";
     # #    type = "edit";
     # #  };
     # #  jim_run_any_as_root = {
     # #    name = "jim";
     # #    require_pass = false;
     # #    rule = ".*";
     # #    target = "root";
     # #    type = "run";
     # #  };
     # #};
     #};

      run0 = {
        enable = true;
        wheelNeedsPassword = false;
        enableSudoAlias = true;
        sudo-shim = {
          enable = true;
          package = pkgs.run0-sudo-shim;
        };
        persistentAuth = {
          enable = true; # (Timeout configurable via security.polkit.settings.Polkitd.ExpirationSeconds)
          enableRemote = false;
        };
      };

    };

    environment.variables = {
      # to turn off the red bg color that run0 has for sudo commands
     #"SYSTEMD_TINT_BACKGROUND" = 0;
      # For Colors Use:
      # run0 --background="5;44" echo hello
      # 40-49 are colors; 0-10 are modes, (also supports RGB valuse as a third param)
      # for a persistent color in shells use funtions as aliaes (like the one with CD)
    };

  };

}
