{ config, lib, pkgs, mypkgs, admin, ... }:

{

  imports = [ ./nixos ];

  my = lib.mkDefault {

    boot = {
      bootloader = "systemd-boot";
      kernel = pkgs.linuxPackages_latest;
    };

    systemd.enable = true;
    hardware = {
      gpu = "none";
      cpu = {
        brand = "intel";
        scx.enable = true;
        thermald.enable = true;
        opt = "power-profiles-daemon";
      };
      ram-tmp = {
        zram.enable = true;
        tmpfs.enable = true;
        nohang.enable = true;
      };
     #fan = "cooler-control";
      mounts = [ ];
      bluetooth.enable = true;
      sound = "pipewire";
      dbus.enable = true;
      fwupd.enable = true;
      libinput.enable = true;
      touchegg.enable = false;
      fusuma.enable = true;
      keyboard = {
        enable = true;
       #xremap.enable = false;
      };
      storage.enable = true;
      gamepads.enable = true;
      logitech.enable = false;
      printer.enable = false;
      scanner.enable = false;
      power = {
        upower.enable = false;
      };
      cd.enable = false;
      screen.enable = true;
      rgb.enable = false;
      android.enable = true;
    };

    tty = {
      startx.enable = true;
      sx.enable = true;
    };
    remoteDesktop = {
      xpra.enable = false;
      vnc.enable =  false;
    };
    display-manager = "ly";
    defaultSession = "none+bspwm"; # "plasma";
    desktops = [

      # Wayland
      "plasma"
     #"cosmic"

      # Gnome-Based
     #"cinnamon"
     #"mate"
     #"budgie"
     #"gnome" "pantheon"  # WARNING THE DEVIL

      # X11
      "xfce"
     #"lumina"
     #"lxqt"
     #"enlightenment"

      # Misc
     #"retroarch"
     #"cde"

    ];
    default-gnome-based-de = "gnome";
    window-managers = [

      # Wayland

        # Tiling
     #"hyprland"
     #"niri"
     #"qtile"
     #"dwl" "mango"
     #"sway" "river"

       # Floating
     #"wayfire" "labwc"
     #"miracle-wm" "miriway"

      # X11

        # Manual
     #"notion" "i3" "ratpoison" "hypr" "herbstluftwm"
      "bspwm"

        # Dynamic
     #"awesome" "leftwm" "dk" "wmderland"
     #"jwm" "spectrwm" "pekwm" "oxwm"
     #"xmonad" "ragnarwm" "exwm"
     #"titus-wm" "drew-wm" "dwm" "chadwm"

        # Floating
      "openbox" "icewm" "fluxbox"
     #"windowlab" "windowmaker" "berry"
     #"fvwm3" "mlvwm" "twm"
     #"fvwm2"
     #"e16"

      # NEW
      #"tinywm" "2bwm" "windowchef" "evilwm" "lwm" "wmfs"
      #"shod" "smallwm" "katriawm" "wmii"
      #"hackedbox" "mwm" "cwm" "stumpwm" "clfswm"
      #"nimdow"

      #"sawfish" "afterstep" # WARNING REMOVED / PACKAGE UNMAINATED / PACKAGE YOURSELF


      # Git-Wms

        # Dynamic
     #"vxwm-x"
     #"hana" "ragnar" "suswm" "chibiwm" "custard" "monsterwm" "monsterwm-xcb" "moody"
     #"catwm-og" "catwm-djmasde" "catwm-ahmadinne" "sara" "dminiwm" "eowm"
     #"meow" "meowwm" "sexywm" "mmwm" "coma" "philoswm" "devoidwm" "calavera"
     #"frankenwm" "howm" "matchbox" "zwm-c" "zwm" "zwm-zig" "wingo" "worm" "pwm"
     #"moonwm" "worm-quad" "dowm" "rubywm" "hadlock" "wtftw" "minyaty" "oxwm-r"
     #"hsdwm" "gar" "kopiwm" "critwm" "ferriswm" "karuiwm" "cupidwm" "devwm"
     #"glitch" "heawm" "gowm" "pointblank" "troodon" "tatami" "gridwm" "cluless"
     #"torba" "scrotwm" "cocowm" "mxswm" "crubwm" "voxwm" "sweetwm" "subtle-rs"
     #"rustile" "poorwm" "neowm" "ltwm" "dael" "miawm" "irwm" "ttwm" "2am-qwm"
     #"rondo" "pywm" "qtwm" "dash" "ferawm" "dxwm" "boringwm" "oxidewm" "sirenwm"
     #"seiwm" "fleon" "absent" "chamferwm" "legacywm" "minimalwm" "pgwm" "nwm"
     #"rdwm" "rustwm" "fensterchef" "nyxwm" "fluid-wm" "wmwm" "tile" "raijuwm"
     #"treewm" "musca" "matwm2" "sdorfehs" "zdwm" "reversewm" "librarywm" "nora"
     #"fluorite"

        # Floating
     #"sowm" "aphelia" "mcwm" "jbwm" "ewm" "safwm" "sophy" "rwm" "cygnus"
     #"fowm" "hogewm" "barigui" "iguassu" "verysmallwm" "verystupidwm"
     #"xpywm" "xswm" "biscuitwm" "aewmpp" "clarawm" "blackbox" "goomwwm"
     #"compiz-reloaded" "echinus" "progman" "karmen" "9wm" "ctwm"
     #"wmx" "flwm" "adwm" "vtwm" "larswm" "emwm" "eggwm" "uwm" "vswm"
     #"simplewm" "superiorxwm" "marswm" "notewm" "ywm" "NsCDE" "srwm"
     #"dfpwm" "stevewm" "nyxwm-float" "mitewm-go" "mitewm" "qpwm" "wm0"
     #"makron" "fwwm" "sewm" "go-afwm" "dubwm" "wmsquared"
     #"yafwm"

       # Bouncy :)
     #"bouncy-window-manager" /*Rust*/ "bouncy-wm" /*Go*/ "stressfulwm" /*C*/
     #"bouncewm" /*C,not-working*/  "bouncewm-kacper" /*C,not-working*/
     #"bounce-wm"/*C,not-working*/  "bouncywm-ruby" /*Ruby,not-working*/

        # Bad Builds (needs fix)
     #"plwm" "octopus" "page" "nimwin"
     #"yggdrasilwm" "bond-wm" "fyrwm"
     #"waimea" "moksha" "nsfwm" "mdtwm"
     #"customwm" cant find wlroots
     #"xwm" needs 'mk' compiler
     #"sswm" needs cargo lock
     #"amiwb" i have to fix all the makefiles in subdirs in src for /usr stuff
     #"slacker" same as amiwb
     #"foxwm" no cmakelist
     #"basketcase" cant find fltk
     #"gooeyde" cmake problems
     #"solbourne" Imake shit

        # Broken Builds
     #"zwm-zig2" "zwm-cpp" "derpy-wm"
     #"lwm-c" "xmt" "unknowwm"
     #"compiz" "windwm" "qvwm" "fxwm"
     #"bouncywm"/*nim*/ "window_manager"
     #"mswm"

    ];
    rices-shells = config.home-manager.users.${admin}.my.rices-shells;
    x11.enable = true;
    xdg.enable = true;
    dconf.enable = true;

    security = {
      sudo.enable = true;
      polkit.enable = true;
      pam.enable = true;
      tpm.enable = true;
      keyring.enable = true;
    };

    network = {
      enable = true;
      ssh.enable = true;
      vpn.enable = true;
      shares.enable = true;
      avahi.enable = true;
      nm-applet.enable = false;
      nfs.enable = false;
      torrent.enable = false;
      tools.enable = true;
    };

    services.enable = true;

    locale = "en_US.UTF-8";
    geoclue.enable = false;
    timeZone = "Asia/Tehran";
    fonts.enable = true;

    tasks.enable = false;
    search.enable = false;

    user = {
      enable = true;
      users = [

        admin
        "test"
        "root"
       #"hello"
       #"omarchy"

      ];
    };

    shell = {
      shells = config.home-manager.users.${admin}.my.shells;
      default = config.home-manager.users.${admin}.my.defaultShell;
      alias.enable = true;
    };

    nix.enable = true;

    containers = {
      flatpak.enable = true;
      appimage.enable = true;
      podman.enable = true;
      docker.enable = false;
      waydroid.enable = false;
    };

    backup = {
      borg.enable = true;
      rsync.enable = true;
    };

    systemTheme = config.home-manager.users.${admin}.my.theme;

    software = {
      ai = {
        enable = false;
        exclude = with pkgs; [ gpt4all gpt4all-cuda chatd aichat yai ];
        include = with pkgs; [ ];
      };
      codecs = {
        enable = true;
        exclude = with pkgs; [ ];
        include = with pkgs; [ ];
      };
      internet = {
        enable = true;
        exclude = with pkgs; [ ];
        include = with pkgs; [ ];
      };
      multimedia = {
        enable = true;
        exclude = with pkgs; [ ];
        include = with pkgs; [ ];
      };
      wallpaper = {
        enable = true;
        exclude = with pkgs; [ ];
        include = with pkgs; [ ];
      };
      disk-utils = {
        enable = true;
        exclude = with pkgs; [ ];
        include = with pkgs; [ ];
      };
      files = {
        enable = true;
        exclude = with pkgs; [ ];
        include = with pkgs; [ ];
      };
      docs = {
        enable = true;
        exclude = with pkgs; [ ];
        include = with pkgs; [ ];
      };
      tools = {
        enable = true;
        exclude = with pkgs; [ ];
        include = with pkgs; [ ];
      };
      audio-control = {
        enable = true;
        exclude = with pkgs; [ ];
        include = with pkgs; [ ];
      };
      daw = {
        enable = true;
        exclude = with pkgs; [ ];
        include = with pkgs; [ ];
      };
      productivity = {
        enable = true;
        exclude = with pkgs; [ ];
        include = with pkgs; [ ];
      };
      fetch = {
        enable = true;
        exclude = with pkgs; [ ];
        include = with pkgs; [ ];
      };
      basic-cli = {
        enable = true;
        exclude = with pkgs; [ ];
        include = with pkgs; [ ];
      };
      terminals = {
        enable = true;
        exclude = with pkgs; [ ];
        include = with pkgs; [ ];
      };
      wine = {
        enable = true;
        exclude = with pkgs; [ ];
        include = with pkgs; [ ];
      };
      hardware-monitor = {
        enable = true;
        exclude = with pkgs; [ ];
        include = with pkgs; [ ];
      };
      peripherals = {
        enable = true;
        exclude = with pkgs; [ ];
        include = with pkgs; [ ];
      };
      social = {
        enable = true;
        exclude = with pkgs; [ ];
        include = with pkgs; [ ];
      };
      theming = {
        enable = true;
        exclude = with pkgs; [ ];
        include = with pkgs; [ ];
      };
    };

    gaming = {
      steam.enable = true;
      native-games.enable = true;
      launchers.enable = true;
      tools.enable = true;
      emulators.enable = true;
      cli-games.enable = true;
    };

    default = config.home-manager.users.${admin}.my.default;

    inputs-readme-files.enable = true;
    home-manager.enable = true;

  };

 #systemd.services."home-manager-hrf".serviceConfig.TimeoutStartSec = lib.mkForce "5m";

  home-manager = {
    users = {

      ${admin} = {

        imports = [ ./hm ];

        home = {
          username = admin;
          homeDirectory = "/home/${admin}";
        };

        my = lib.mkDefault {

          nix.enable = true;

          shells = [ "bash" "fish" "nu" "dash" ];
          defaultShell = "fish";
          shellAliases = true;
          xdg.enable = true;
          uwsm.enable = true;
          x11.enable = true;

          ssh.enable = true;

          audio.enable = true;
          display.enable = true;
          keyboard = {
            xremap.enable = true;
          };

          kde = {
            plasma.enable = true;
            appletrc = null;
            kate.enable = true;
           #konsole.enable = true;
            elisa.enable = false;
            ghostwriter.enable = true;
            okular.enable = true;
            wallpaper-engine.enable = false;
          };
         #cosmic.enable = true;
          gnome.enable = true;
         #cinnamon.enable = true;
         #mate.enable = true;
          xfce.enable = true;
         #hypr = {
         #  hyprland.enable = true;
         #};
         #niri.enable = true;
         #sway.enable = true;
         #river.enable = true;
         #wayfire.enable = true;
          labwc.enable = false;
          dwm.enable = true;
          i3.enable = true;
          openbox.enable = true;
         #xmonad.enable = true;
         #awesome.enable = true;
         #qtile.enable = true;
          bspwm.enable = true;
         #spectrwm.enable = true;
         #herbstluftwm.enable = true;
         #fluxbox.enable = true;
         #mango.enable = false;
          ragnar.enable = true;
          rices-shells = [

           #"niri-dms" "niri-noctalia"
            /*"hyprland-uwsm"*/ /*"hyprland-noctalia"*/ /*"hyprland-caelestia"*/ /*"hyprland-dms"*/ /*"hyprland-ax"*/ /*"hyprland-ashell"*/ /*"hyprland-exo"*/ /*"hyprland-ambxst" */

          ];

          distrobox.enable = true;

          bar-shell.shells = [
            "quickshell"
            # wayland
            /*"ags"*/ /*"waybar"*/ /*"ashell"*/ /*"ignis"*/
            # x11
            "polybar"
            "tint2"
            "yambar"
           #"trayer"
          ];
          apps = {
            alacritty.enable = true;
            amberol.enable = true;
            atuin.enable = true;
            bat.enable = true;
            bazaar.enable = false;
            better-control.enable = true;
            bluetuith.enable = true;
            borg.enable = true;
            broot.enable = true;
            btop.enable = true;
            cava.enable = true;
            copyq.enable = true;
            crystal-dock.enable = true;
            direnv.enable = true;
            dockbarx.enable = true;
            dunst.enable = true;
            fastfetch.enable = true;
            fetch.enable = true;
            fd.enable = true;
            flameshot.enable = true;
            foliate.enable = false;
            freetube.enable = true;
            fzf.enable = true;
            fusuma.enable = false;
            geany.enable = true;
            git.enable = true;
            ghostty.enable = true;
            gpg.enable = true;
            helix.enable = true;
            htop.enable = true;
            jgmenu.enable = true;
            joplin.enable = false;
            kdeconnect.enable = true;
            keepass.enable = true;
            keyrings.enable = true;
            kitty.enable = true;
            lf.enable = true;
            libreoffice.enable = true;
            ludusavi.enable = false;
            lutris.enable = true;
            mangohud.enable = true;
            mpd.enable = false;
            mpv.enable = true;
            neovim.enable = true;
            nautilus.enable = false;
            notes.enable = true;
            obs.enable = true;
            obsidian.enable = false;
            onboard.enable = true;
            onlyoffice.enable = true;
            pay-respects.enable = true;
            plank.enable = false;
            qutebrowser.enable = true;
            rbw.enable = true;
            resources.enable = true;
            rofi.enable = true;
            sioyek.enable = true;
            starship.enable = true;
            superfile.enable = true;
            awww.enable = true;
            taskwarrior.enable = true;
            television.enable = true;
            tldr.enable = true;
            tmux.enable = true;
            udiskie.enable = false;
            vim.enable = true;
            yazi.enable = true;
            yt-dlp.enable = true;
            wezterm.enable = true;
            wlogout.enable = true;
            zed.enable = true;
            zoxide.enable = true;

            webapps.enable = true;
          };

          gaming = {
            proton = {
              cachy.enable = true;
              ge.enable = true;
              sarek.enable = false;
            };
          };

          default = {

            terminal = "kitty";

            tui-editor = "nvim";
            gui-editor = "org.kde.kate";
            gui-editor-alt-name = "kate";

           #file-manager = "org.kde.dolphin";
           #file-alt = "dolphin";
            file-manager = "HiFile";
           #file-alt = "hifile";
            file-alt = "hifile-wrapper";

            browser = "brave-origin";
            browser-alt-name = "brave-origin";
            browser-package = pkgs.brave-origin;

           #image-viewer = "org.kde.gwenview";
           #image-alt = "gwenview";
            image-viewer = "pix";
            image-alt = "pix";

            video-player = "mpv"; #"org.gnome.Showtime";

            audio-player = "io.bassi.Amberol";
            audio-alt = "amberol";

            pdf-viewer = "org.kde.okular";
            pdf-alt = "okular";

           #archive-manager = "org.kde.ark";
           #archive-alt = "ark";
            archive-manager = "org.gnome.FileRoller";
            archive-alt = "file-roller";
          };

          firefox.enable = true;

          custom-desktop-entries.enable = true;

          theme = "catppuccin-uni";
          fonts.enable = true;
          nix-artwork.enable = true;

          flatpak.enable = true;

          inputs-readme-files.enable = true;

        };
      };

      test = {

        home = {
          username = "test";
          homeDirectory = "/home/test";
        };

        catppuccin.autoEnable = false;

        imports = [
          ./hm/keyboard
          ./hm/xdg
        ];

        my.keyboard.xremap.enable = true;

        xdg.enable = true;

        my = {
          default = {

            terminal = "kitty";

            tui-editor = "nvim";
            gui-editor = "org.kde.kate";
            gui-editor-alt-name = "kate";

           #file-manager = "org.kde.dolphin";
           #file-alt = "dolphin";
            file-manager = "HiFile";
            file-alt = "hifile";

            browser = "brave-browser";
            browser-alt-name = "brave";
            browser-package = pkgs.brave-origin;

           #image-viewer = "org.kde.gwenview";
           #image-alt = "gwenview";
            image-viewer = "pix";
            image-alt = "pix";

            video-player = "mpv"; #"org.gnome.Showtime";

            audio-player = "io.bassi.Amberol";
            audio-alt = "amberol";

            pdf-viewer = "org.kde.okular";
            pdf-alt = "okular";

           #archive-manager = "org.kde.ark";
           #archive-alt = "ark";
            archive-manager = "org.gnome.FileRoller";
            archive-alt = "file-roller";
          };
        };

      };

    };
  };

}
