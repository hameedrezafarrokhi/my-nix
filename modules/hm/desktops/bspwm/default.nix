{ config, pkgs, lib, nix-path, nix-path-alt, mypkgs, ... }:

let

  cfg = config.my.bspwm;

 #bsp-tabbed = pkgs.callPackage ./tabbed/bsp-tabbed.nix { };
 #bsptab = pkgs.callPackage ./tabbed/bsptab.nix { tabbed = bsp-tabbed; };
 #
  bsp-layout-ext = pkgs.callPackage ./bsp-layout-ext/bsp-layout-ext.nix { };
  bsp-layout = pkgs.callPackage ./bsp-layout/bsp-layout.nix { };

in

{

  options.my.bspwm.enable = lib.mkEnableOption "bspwm";

  imports = [

    ./bsp-scripts.nix

  ];

  config = lib.mkIf cfg.enable {

    xsession.windowManager.bspwm = {

      enable = true;
     #package = pkgs.bspwm;
      package = pkgs.bspwm.overrideAttrs (old: {
        patches = [
          ./bspwm-extra-inner-gaps.patch
          ./bspwm-node-reserve.patch
        ];
      });
      alwaysResetDesktops = true;

     #monitors = { };

      # bspc monitor -d 1 2 3 4 5 6 7 8 9 10
      extraConfigEarly = ''

        #export XDG_CURRENT_DESKTOP=BSPWM &
        #export desktop=BSPWM &
        #dbus-update-activation-environment --systemd --all
        #dbus-update-activation-environment --systemd XDG_CURRENT_DESKTOP=bspwm
        #systemctl --user import-environment

        #bspc monitor -d 1 2 3 4 5 6 7 8 9 10

        INTERNAL_MONITOR="${config.my.display.primary.name}"
        EXTERNAL_MONITOR="${config.my.display.external.name}"

        # on first load setup default workspaces
        if [[ "$1" = 0 ]]; then
          if [[ $(xrandr -q | grep "${config.my.display.external.name} connected") ]]; then
            bspc monitor "$INTERNAL_MONITOR" -d 1 2 3 4 5
            bspc monitor "$EXTERNAL_MONITOR" -d 6 7 8 9 10
            bspc wm -O "$INTERNAL_MONITOR" "$EXTERNAL_MONITOR"
            systemctl --user start bsppoly-2.service &
          else
            bspc monitor -d 1 2 3 4 5 6 7 8 9 10
            systemctl --user stop bsppoly-2.service &
          fi
        fi

        monitor_add() {
          # Move first 5 desktops to external monitor
          for desktop in $(bspc query -D --names -m "$INTERNAL_MONITOR" | sed 5q); do
            bspc desktop "$desktop" --to-monitor "$EXTERNAL_MONITOR"
          done

          # Remove default desktop created by bspwm
          bspc desktop Desktop --remove

          # reorder monitors
          bspc wm -O "$INTERNAL_MONITOR" "$EXTERNAL_MONITOR"

          systemctl --user restart bsppoly-2.service &
        }

        monitor_remove() {
          # Add default temp desktop because a minimum of one desktop is required per monitor
          bspc monitor "$EXTERNAL_MONITOR" -a Desktop

          # Move all desktops except the last default desktop to internal monitor
          for desktop in $(bspc query -D -m "$EXTERNAL_MONITOR");	do
            bspc desktop "$desktop" --to-monitor "$INTERNAL_MONITOR"
          done

          # delete default desktops
          bspc desktop Desktop --remove

          # reorder desktops
          bspc monitor "$INTERNAL_MONITOR" -o 1 2 3 4 5 6 7 8 9 10

          systemctl --user stop bsppoly-2.service &
        }

        if [[ $(xrandr -q | grep "${config.my.display.external.name} connected") ]]; then
          # set xrandr rules for docked setup
          xrandr --output "$INTERNAL_MONITOR" --mode ${config.my.display.primary.x}x${config.my.display.primary.y} --pos 0x0 --rotate normal --output "$EXTERNAL_MONITOR" --primary --mode ${config.my.display.external.x}x${config.my.display.external.y} --pos ${config.my.display.primary.x}x0 --rotate normal
          if [[ $(bspc query -D -m "${config.my.display.external.name}" | wc -l) -ne 5 ]]; then
            monitor_add
          fi
          bspc wm -O "$EXTERNAL_MONITOR" "$INTERNAL_MONITOR"
        else
          # set xrandr rules for mobile setup
          xrandr --output "$INTERNAL_MONITOR" --primary --mode ${config.my.display.primary.x}x${config.my.display.primary.y} --pos 0x0 --rotate normal --output "$EXTERNAL_MONITOR" --off
          if [[ $(bspc query -D -m "${config.my.display.primary.name}" | wc -l) -ne 10 ]]; then
            monitor_remove
          fi
        fi

      '';

      # killall -q polybar
      # polybar -c ~/.config/bspwm/polybar/config.ini &
      extraConfig = ''

        numlockx on &

        rm -f "$HOME/.cache/bsp"* 2>/dev/null

        if hash sxhkd >/dev/null 2>&1; then
        	  pkill sxhkd
        	  sleep 0.5
        	  sxhkd -c "${nix-path}/modules/hm/desktops/bspwm/sxhkdrc" &
        fi &

        systemctl --user restart bsppoly.service &
        systemctl --user restart bsptint.service &
        #bsp-touchegg &

        #if hash fusuma >/dev/null 2>&1; then
        #	  pkill fusuma
        #	  sleep 0.5
        #	  fusuma -c ${nix-path}/modules/hm/desktops/bspwm/fusuma.yaml -d &
        #fi &

        pw-play "$HOME/.local/share/desktop-sounds/startup" &

        if [ -f "$HOME/.bsp_conf" ]; then
            "$HOME/.bsp_conf"
        fi &
        if [ -f "$HOME/.bsp_conf_color" ]; then
            "$HOME/.bsp_conf_color"
        fi &
        if [ -f "$HOME/.config/bspwm/bsp-power-state" ]; then
            bsp-power-man $(cat $HOME/.config/bspwm/bsp-power-state)
        else
            bsp-power-man manual
        fi &

        bspc rule -a Tilda state=floating layer=above # rectangle=0x0+0+0
        bspc rule -a ulauncher border=off layer=above
        bspc rule -a Ulauncher border=off layer=above
        bspc rule -a "scratchpad" state=floating layer=above
        bspc rule -a "scratchpad-ext" state=floating layer=above marked=on
        bspc rule -a "scratchpad-sticky" state=floating sticky=on layer=above rectangle=720x360+320+60
        bspc rule -a XCalc state=floating layer=above
        bspc rule -a ".blueman-manager-wrapped" state=floating layer=above
        bspc rule -a bluetuith state=floating layer=above
        bspc rule -a pavucontrol state=floating layer=above
        bspc rule -a pwvucontrol state=floating layer=above
        bspc rule -a cdim layer=above state=floating border=off focus=off
        bspc rule -a *:*:"Dimming Window" layer=above state=floating border=off
        bspc rule -a copyq state=floating layer=above
        bspc rule -a copyq:copyq layer=above state=floating
        bspc rule -a ".protonvpn-app-wrapped" state=floating layer=above
        bspc rule -a protonvpn-app state=floating layer=above
        bspc rule -a Protonvpn-app state=floating layer=above
        bspc rule -a "Vboard.py" state=floating sticky=on layer=above
        bspc rule -a "vboard.py" state=floating sticky=on layer=above
        bspc rule -a kitty-picker layer=above state=floating
        bspc rule -a kruler state=floating layer=above
        bspc rule -a "xsct_gui.py" state=floating layer=above
        bspc rule -a kruler border=off layer=above
        bspc rule -a Xephyr state=floating
        bspc rule -a Clock state=floating layer=below sticky=on
        bspc rule -a tetris layer=above state=floating rectangle=370x450+500+150
        bspc rule -a peaclock layer=above state=floating border=off sticky=on focus=on follow=on rectangle=414x138+460+48
        bspc rule -a Gsimplecal layer=above state=floating rectangle=277x188+1045+55
        bspc rule -a "" id=0x4e00001 state=floating rectangle=750x400+560+300 layer=above   # zoom apps float and size (xzoom and magnify)
        bspc rule -a "XFilesFloat" state=floating rectangle=520x380+10+40
        bspc rule -a "Xmessage" state=floating layer=above
        bspc rule -a "Gxmessage" state=floating layer=above
        bspc rule -a "baobab" state=floating layer=above
        bspc rule -a "fehprev" state=floating layer=above
        bspc rule -a "xpad" state=floating layer=above sticky=on focus=on follow=on
        bspc rule -a "Traymd" state=floating layer=above sticky=on focus=on follow=on
        bspc rule -a "com.vixalien.sticky" state=floating layer=above sticky=on focus=on follow=on
        bspc rule -a *:*:"sticky.py" state=floating layer=above sticky=on focus=on follow=on
        bspc rule -a mpv:mpvprev state=floating layer=above
        bspc rule -a "Better_control.py" state=floating sticky=on layer=above rectangle=900x600+240+50
        bspc rule -a systemctltui layer=above state=floating rectangle=1150x650+100+55
        bspc rule -a "Bongo Cat" layer=above state=floating sticky=on focus=off follow=off border=off
        bspc rule -a "SWGT" layer=above state=floating follow=off focus=off manage=on border=off sticky=on
        bspc rule -a "Notif_center.py" state=floating layer=above
        bspc rule -a "btop-app" layer=above state=floating
        bspc rule -a ".scrcpy-wrapped" state=floating
        bspc rule -a "kew" state=floating layer=top rectangle=860x300+10+40
        bspc rule -a "Playerctl_center.py" state=floating




        bspc rule -a kate:kate:"Open File" layer=above state=floating
        bspc rule -a "xdg-desktop-portal-kde":"xdg-desktop-portal-kde":"Open File" layer=above state=floating
        bspc rule -a *:*:"Open" layer=above state=floating
        bspc rule -a *:*:"Open File" layer=above state=floating
        bspc rule -a *:*:"Open Folder" layer=above state=floating
        bspc rule -a *:*:"Choose Application" layer=above state=floating
        bspc rule -a *:*:"Choose Files" layer=above state=floating
        bspc rule -a *:*:"Open File - Mozilla Firefox" layer=above state=floating
        bspc rule -a *:*:"Save As - Mozilla Firefox" layer=above state=floating
        bspc rule -a *:*:"Open File"* layer=above state=floating
        bspc rule -a *:*:"Open Archive" layer=above state=floating
        bspc rule -a *:*:"Open Document" layer=above state=floating
        bspc rule -a *:*:"Select one or more files" layer=above state=floating
        bspc rule -a *:*:"Select one or more files to open" layer=above state=floating
        bspc rule -a *:*:"Open Image" layer=above state=floating
        bspc rule -a *:*:"All Files" layer=above state=floating
        bspc rule -a *:*:"Save File" layer=above state=floating
        bspc rule -a *:*:"Save Image" layer=above state=floating
        bspc rule -a *:*:"Save As" layer=above state=floating
        bspc rule -a *:*:"Select file to open" layer=above state=floating
        bspc rule -a *:*:"Select file to save to" layer=above state=floating

        bspc rule -a *:*:"HiFile - Properties" layer=above state=floating
        bspc rule -a *:*:"Delete item" layer=above state=floating
        bspc rule -a *:*:"Delete items" layer=above state=floating
        bspc rule -a *:*:"Copy path" layer=above state=floating
        bspc rule -a *:*:"Copy item" layer=above state=floating
        bspc rule -a *:*:"Copy items" layer=above state=floating
        bspc rule -a *:*:"Move or copy" layer=above state=floating
        bspc rule -a *:*:"Make folder" layer=above state=floating
        bspc rule -a *:*:"Create file" layer=above state=floating
        bspc rule -a *:*:"Rename item" layer=above state=floating
        bspc rule -a *:*:"Open folder with" layer=above state=floating

        # bspc rule -a *:*:"Open *. with" layer=above state=floating
        # bspc rule -a *:*:"Open *.png with" layer=above state=floating
        # bspc rule -a *:*:"Open *.jpg with" layer=above state=floating
        # bspc rule -a *:*:"Open *.jpeg with" layer=above state=floating
        # bspc rule -a *:*:"Open *.mp4 with" layer=above state=floating
        # bspc rule -a *:*:"Open *.mpeg with" layer=above state=floating
        # bspc rule -a *:*:"Open *.mp3 with" layer=above state=floating
        # bspc rule -a *:*:"Open *.sh with" layer=above state=floating
        # bspc rule -a *:*:"Open *.txt with" layer=above state=floating
        # bspc rule -a *:*:"Open *.mkv with" layer=above state=floating
        # bspc rule -a *:*:"Open *.tar with" layer=above state=floating
        # bspc rule -a *:*:"Open *.tar.gz with" layer=above state=floating
        # bspc rule -a *:*:"Open *.gz with" layer=above state=floating
        # bspc rule -a *:*:"Open *.pdf with" layer=above state=floating
        # bspc rule -a *:*:"Open *.py with" layer=above state=floating
        # bspc rule -a *:*:"Open *.c with" layer=above state=floating
        # bspc rule -a *:*:"Open *.h with" layer=above state=floating
        # bspc rule -a *:*:"Open *.cpp with" layer=above state=floating
        # bspc rule -a *:*:"Open *.nix with" layer=above state=floating
        # bspc rule -a *:*:"Open *.josn with" layer=above state=floating
        # bspc rule -a *:*:"Open *.toml with" layer=above state=floating
        # bspc rule -a *:*:"Open *.yaml with" layer=above state=floating
        # bspc rule -a *:*:"Open *.conf with" layer=above state=floating
        # bspc rule -a *:*:"Open *.ini with" layer=above state=floating
        # bspc rule -a *:*:"Open *.rs with" layer=above state=floating
        # bspc rule -a *:*:"Open *.go with" layer=above state=floating
        # bspc rule -a *:*:"Open *.odt with" layer=above state=floating
        # bspc rule -a *:*:"Open *.md with" layer=above state=floating
        # bspc rule -a *:*:"Open *.css with" layer=above state=floating
        # bspc rule -a *:*:"Open *.scss with" layer=above state=floating
        # bspc rule -a *:*:"Open *.glsl with" layer=above state=floating
        # bspc rule -a *:*:"Open *.cfg with" layer=above state=floating
        # bspc rule -a *:*:"Open *.html with" layer=above state=floating
        # bspc rule -a *:*:"Open *.theme with" layer=above state=floating
        # bspc rule -a *:*:"Open *.docx with" layer=above state=floating
        # bspc rule -a *:*:"Open *.xlsx with" layer=above state=floating
        # bspc rule -a *:*:"Open *.js with" layer=above state=floating
        # bspc rule -a *:*:"Open *.1 with" layer=above state=floating
        # bspc rule -a *:*:"Open *.xz with" layer=above state=floating
        # bspc rule -a *:*:"Open *.svg with" layer=above state=floating
        # bspc rule -a *:*:"Open *.diff with" layer=above state=floating
        # bspc rule -a *:*:"Open *.zip with" layer=above state=floating
        # bspc rule -a *:*:"Open *.rar with" layer=above state=floating
        # bspc rule -a *:*:"Open *.lock with" layer=above state=floating
        # bspc rule -a *:*:"Open *.tgz with" layer=above state=floating
        # bspc rule -a *:*:"Open *.yml with" layer=above state=floating
        # bspc rule -a *:*:"Open *.lua with" layer=above state=floating
        # bspc rule -a *:*:"Open *.vim with" layer=above state=floating
        # bspc rule -a *:*:"Open *.wav with" layer=above state=floating
        # bspc rule -a *:*:"Open *.rasi with" layer=above state=floating
        # bspc rule -a *:*:"Open *.xpm with" layer=above state=floating
        # bspc rule -a *:*:"Open *.xbm with" layer=above state=floating
        # bspc rule -a *:*:"Open *.db with" layer=above state=floating
        # bspc rule -a *:*:"Open *.m4a with" layer=above state=floating
        # bspc rule -a *:*:"Open *.gif with" layer=above state=floating
        # bspc rule -a *:*:"Open *.flac with" layer=above state=floating
        # bspc rule -a *:*:"Open *.mov with" layer=above state=floating


        bspc rule -a *:*:"Error" layer=above state=floating
        bspc rule -a *:*:"Find" layer=above state=floating
        bspc rule -a *:*:"Question" layer=above state=floating
        bspc rule -a *:*:"Replace" layer=above state=floating
        bspc rule -a *:*:"Preferences" layer=above state=floating

        bspc rule -a zenity layer=above state=floating

        xdotool keyup Super_L
        rm -f "$HOME/.cache/poly-super-state"
        polybar-msg action "#power.hook.1"
        polybar-msg action "#idle.hook.1"
        polybar-msg action "#bspwm.hook.1"
        polybar-msg action "#keyboard-layout.hook.0"
        polybar-msg action "#picom.hook.1"
        polybar-msg action "#pp.hook.1"
        notify-send -e -u low -t 1 'Hello:)'

        #bsp-shake &
        systemctl --user restart xcursorshake.service

        if hash xbanish >/dev/null 2>&1; then
          pkill xbanish
          sleep 0.5
          #xbanish -t 5 -s
          xbanish
        fi &

        #if hash dockx >/dev/null 2>&1; then
        #  pkill dockx
        #  sleep 0.5
        #  dockx
        #fi &

        cp -f ${nix-path}/modules/hm/desktops/bspwm/fittsmonrc $HOME/.config/fittsmon/fittsmonrc

        if hash fittsmon >/dev/null 2>&1; then
          pkill fittsmon
          sleep 0.5
          fittsmon
        fi &

        #if hash swgt >/dev/null 2>&1; then
        #  pkill swgt
        #  sleep 0.5
        #  swgt & xdotool mousemove "$(($(xdisplayinfo --width)-1))" "$(($(xdisplayinfo --height)/2))" && xdotool mousemove "$(($(xdisplayinfo --width)/2))" "$(($(xdisplayinfo --height)/2))"
        #fi &

        #sleep 2
        #wmctrl -r "SWGT" -b add,skip_taskbar
      '';

      startupPrograms = [
       #"numlockx on"
       #"tilda"
       #"feh --bg-fill /home/hrf/Pictures/Wallpapers/catppuccin-astro-macchiato/background.png"
       #"polybar example"
       #"plank"
      ];

      settings = {

        #border_width = 8;
        #window_gap = 8;
        #left_padding = 0;
        #right_padding = 0;
        #top_padding = 0;
        #bottom_padding = 0;

        split_ratio = 0.5;
        single_monocle = false;
        focus_follows_pointer = true;
        borderless_monocle = true;
        gapless_monocle = true;

      };

     #rules = {
     #  Plank = {
     #    layer = "above";
     #  };
     #};

     #rules = {
     #  "<name>" = {
     #    sticky = ;
     #    state = ;
     #    splitRatio = ;
     #    splitDir = ;
     #    rectangle = ;
     #    private = ;
     #    node = ;
     #    monitor = ;
     #    marked = ;
     #    manage = ;
     #    locked = ;
     #    layer = ;
     #    hidden = ;
     #    follow = ;
     #    focus = ;
     #    desktop = ;
     #    center = ;
     #    border = ;
     #  };
     #  "Gimp" = {
     #    desktop = "^8";
     #    state = "floating";
     #    follow = true;
     #  };
     #};

    };

    home.packages = [

      pkgs.sxhkd
      pkgs.tilda
     #pkgs.plank
      pkgs.dockbarx
     #pkgs.xdpyinfo
      pkgs.xwininfo
      pkgs.xprop
      pkgs.xdotool
      mypkgs.stable.tint2
      pkgs.bc
      pkgs.conky
      pkgs.xdo
     #pkgs.xbacklight
      pkgs.xkblayout-state
      pkgs.skippy-xd
      pkgs.xprop

     #pkgs.bsp-layout
      bsp-layout
     #pkgs.touchegg
     #pkgs.tabbed
     #bsp-tabbed
     #bsptab
     #bsp-layout-ext
     #pkgs.tabbed

    ];

    xdg.configFile."bsp-layout/layoutrc".text = ''
      # Layout Ratios
      TALL_RATIO=0.6;
      WIDE_RATIO=0.6;
      CENTER_RATIO=0.6;
      RCENTER_RATIO=0.6;
      DCENTER_RATIO=0.5;
      HDCENTER_RATIO=0.5;
      DECK_RATIO=0.5;

      # Windows To Ignore
      FLAGS="!hidden.!floating";

      # Use desktop names(1) or ids(0)
      USE_NAMES=0;
    '';

    home.sessionVariables = {

      SWALLOW_APPLICATIONS = "sxiv|zathura|mpv|feh|vlc|gwenview|showtime|resources";
     #SWALLOW_TERMINALS = "xterm|gnome-terminal";
      SWALLOW_TERMINALS = "wezterm|ghostty";

    };

    systemd.user.services.bspwm-reload = {
      Unit = {
        Description = "Reload BSPWM";
      };
      Service = {
        Type = "oneshot";
        ExecStart = ''/bin/bash -c "bspc wm -r"'';
        StandardOutput = "journal";
       #ExecCondition = "${pkgs.bash}/bin/bash -c 'pgrep -u $USER bspwm'";
      };
    };

   #systemd.user.services.bsp-conf = {
   #  Unit = {
   #    Description = "Save Bspwm Config";
   #    ConditionEnvironment = "XDG_CURRENT_DESKTOP=none+bspwm";
   #  };
   #  Service = {
   #    Type = "oneshot";
   #    ExecStart = ''/bin/bash -c "bsp-conf && bsp-conf-color"'';
   #  };
   #};
   #systemd.user.timers.bsp-conf = {
   #  Unit = {
   #    Description = "Bspwm Config Save Every 20min";
   #    ConditionEnvironment = "XDG_CURRENT_DESKTOP=none+bspwm";
   #  };
   #  Install = {
   #    WantedBy = [ "timers.target" ];
   #  };
   #  Timer = {
   #    OnBootSec = "20min";
   #    OnUnitActiveSec = "20min";
   #    AccuracySec = "1min";
   #    Persistent = true;
   #  };
   #};

  };

}



# junk config


        #bspc subscribe node_add | while read -r event; do
        #    node_id=$(echo "$event" | cut -d' ' -f5)
        #    desktop=$(bspc query -D -d focused --names)
        #    if [ "$desktop" = "10" ]; then
        #        bspc node "$node_id" -t floating
        #    fi
        #done &


        #bspc rule -a plank layer=top    # manage=on border=off  # locked=on focus=off follow=off
        #bspc rule -a Plank layer=top    # manage=on border=off  # locked=on focus=off follow=off
        #bspc rule -a dockx layer=top    # manage=on border=off  # locked=on focus=off follow=off
        #bspc rule -a Dockx layer=top    # manage=on border=off  # locked=on focus=off follow=off
        #bspc rule -a dockbarx layer=top # manage=on border=off  # locked=on focus=off follow=off
        #bspc rule -a Dockbarx layer=top # manage=on border=off  # locked=on focus=off follow=off

        #bspc subscribe node_add | while read -r _; do
        #   xdo raise -N dockbarx &
        #done

        #rm -f ~/.cache/bspwm_zoom_last_1
        #rm -f ~/.cache/bspwm_zoom_last_2
        #rm -f ~/.cache/bspwm_zoom_last_3


        #if hash polybar >/dev/null 2>&1; then
        #	  pkill polybar
        #	  sleep 1.5
        #	  #polybar ${config.my.poly-name} &
        #     polybar-start
        #fi

        #$HOME/.polybar_modules

        #if hash conky >/dev/null 2>&1; then
        #	  pkill conky
        #	  sleep 0.5
        #	  conky -c "${nix-path}/modules/hm/bar-shell/conky/Deneb/Deneb.conf" &
        #fi

        #if hash plank >/dev/null 2>&1; then
        #	  pkill plank
        #	  sleep 0.5
        #	  plank &
        #fi

        #if hash dockx >/dev/null 2>&1; then
        #	  pkill dockx
        #	  sleep 0.5
        #	  dockx &
        #fi

        #if hash tint2 >/dev/null 2>&1; then
        #	  pkill tint2
        #	  sleep 0.5
        #	  #tint2 -c ${nix-path}/modules/hm/bar-shell/tint2/dock/liness/tint.tint2rc &
        #     tint2 &
        #fi

        #if hash skippy-xd >/dev/null 2>&1; then
        #	  skippy-xd --stop-daemon
        #	  sleep 0.5
        #	  skippy-xd --start-daemon &
        #fi


         # Auto Swallower With Exclude List (Set With XDG ConfigFile in bsp-scripts.nix)
        #pgrep bspswallow || bspswallow &

         # Generic Swallower (Doesnt Work)
        #export PIDSWALLOW_SWALLOW_COMMAND='bspc node $pwid --flag hidden=on'
        #export PIDSWALLOW_VOMIT_COMMAND='bspc node $pwid --flag hidden=off'
        ##export PIDSWALLOW_PREGLUE_HOOK='bspc query -N -n $pwid.floating >/dev/null && bspc node $cwid --state floating'
        #pgrep -fl 'pidswallow -gl' || pidswallow -gl &

         # Manual Swallowe With Include List (Set Env Vars Below)
        #export SWALLOW_APPLICATIONS="sxiv|zathura|mpv"
        #export SWALLOW_TERMINALS="xterm|gnome-terminal"
        #bspwmswallow &

        #bspc subscribe node_add | while read -r _; do
        #   xdo raise -N Plank &
        #done
        #bspc subscribe node_add | while read -r _; do
        #   xdo raise -N dockx &
        #done &
        #bspc subscribe node_add | while read -r _; do
        #   xdo raise -N Dockx &
        #done &


        #rm -f $HOME/.config/touchegg/touchegg.conf
        #cp ${nix-path}/modules/hm/desktops/bspwm/touchegg.conf $HOME/.config/touchegg/touchegg.conf
        #if hash touchegg >/dev/null 2>&1; then
        #	  pkill touchegg
        #	  sleep 0.5
        #	  touchegg --daemon &
        #fi

        #bsp-subscribtions

        #pkill bsp-icon-bar
        #bsp-icon-bar &

        #pkill poly-bsp-lay
        #poly-bsp-lay &

        #pkill -f "live-bg-auto"
        #sleep 0.5
        #if [ -f "$HOME/.config/bspwm/bsp-live-auto-pause" ]; then
        #    $HOME/.config/bspwm/bsp-live-auto-pause
        #fi

        #pkill -f "bsp-app-border"
        #sleep 0.5
        #if [ -f "$HOME/.config/bspwm/bsp-auto-color" ]; then
        #    $HOME/.config/bspwm/bsp-auto-color
        #fi

        #pkill -f "bsp-de-sounds"
        #sleep 0.5
        #if [ -f "$HOME/.config/bspwm/bsp-sounds-toggle" ]; then
        #    $HOME/.config/bspwm/bsp-sounds-toggle
        #fi

        #pkill -f "bsp-abhide"
        #pkill -f "bsp-s-autohide"
        #sleep 0.5
        #if [ -f "$HOME/.config/bspwm/bsp-autohide" ]; then
        #  bsp-s-autohide
        #  sleep 0.5
        #  bsp-s-autohide
        #fi

