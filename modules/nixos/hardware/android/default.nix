{ config, pkgs, lib, admin, mypkgs, ... }:

let

  android-mount = pkgs.writeShellScriptBin "android-mount" ''
    if [ -e ~/Android/"Internal shared storage" ]; then
      notify-send "Andriod Device" "Already Mounted at ~/Andriod"
      exit 0
    fi
    notify-send "Andriod Device" "Mounting at ~/Andriod"

    # go-mtpfs method
    #pkill go-mtpfs
    #fusermount3 -u ~/Android
    #mkdir -p ~/Android
    #go-mtpfs -android ~/Android/ &

    # mtp-mount method
    pkill mtp-mount
    fusermount3 -u ~/Android
    mkdir -p ~/Android
    mtp-mount ~/Android/

    sleep 3
    [ -e ~/Android/"Internal shared storage" ] && notify-send "Andriod Device" "Mounted"
  '';

  android-umount = pkgs.writeShellScriptBin "android-umount" ''
    if [ ! -e ~/Android/"Internal shared storage" ]; then
      notify-send "Andriod Device" "No Device Mounted"
      exit 0
    fi
    notify-send "Andriod Device" "Unmounting from ~/Andriod"

    #pkill go-mtpfs
    pkill mtp-mount

    fusermount3 -u ~/Android
    mkdir -p ~/Android


    [ ! -e ~/Android/"Internal shared storage" ] && notify-send "Andriod Device" "Unmounted"
  '';

 #fusermount = pkgs.writeShellScriptBin "fusermount" ''
 #  ${pkgs.u-root-cmds}/bin/fusermount "$@"
 #'';

in

{

  options.my.hardware.android = {

    enable = lib.mkEnableOption "enable android stuff";

  };

  config = lib.mkIf (config.my.hardware.android.enable) {

    programs = {

     #adb.enable = true;  # WARNING DEPRICATED

      kdeconnect = {
        enable = true;
        package = lib.mkForce config.home-manager.users.${admin}.services.kdeconnect.package;
        openFirewall = config.programs.kdeconnect.enable;
      };

      droidcam.enable = true;

      localsend = {
        enable = true;
        package = pkgs.localsend;
        openFirewall = true;
      };

    };

    environment.systemPackages = [

      pkgs.scrcpy                        ##Andriod screen mirror
      pkgs.qtscrcpy
      pkgs.android-tools
      pkgs.android-file-transfer
     #pkgs.go-mtpfs
     #mypkgs.old-stable.mtpfs  # WARNING REMOVED PACKAGE (depends on the unmaintained fuse2 library)
      pkgs.mtp-mount

      android-mount
      android-umount
     #pkgs.u-root-cmds # has "fusermount" command that has been removed and go-mtpfs needs it in /bin/fusermount
     #fusermount

    ];

  };

}
