{ config, pkgs, lib, admin, mypkgs, ... }:

let

  driver = "nvidia"; # "nvidia" or "nouveau"

  proton-sarek-async = pkgs.callPackage ../../myPackages/sarek.nix { };

in

{ config = lib.mkIf (config.my.hardware.gpu == "nvidia-660m") {

  nixpkgs.config = lib.mkIf (driver == "nvidia") {
    nvidia.acceptLicense = true;
    cudaSupport = false;
   #cudaCapabilities = [ <target-architectures> ]; # Example: [ "8.9" ]
   #cudaForwardCompat = false;
  };

  # To See Kernel Drivers in Use ( or available ): lspci -k -d ::03xx

  boot = {
   #kernelPackages = lib.mkForce pkgs.linuxPackages_6_12;
   #kernelPackages = lib.mkForce pkgs.linuxPackages_6_18;
    kernelPackages = lib.mkForce pkgs.linuxPackages_7_3;
   #extraModulePackages = [ config.hardware.nvidia.package.bin ];  # DOES NOTHING
    kernelModules = [   # HANDLED BY NIXOS AND NVIDIA OPTIONS
   #  "nvidia"
   #  "nvidia_modeset"
   # #"nvidia_uvm"
   #  "nvidia_drm"
   # #"nvidiafb"
   #  "i915"
    ];
    kernelParams = [   # HANDLED BY NIXOS AND NVIDIA OPTIONS
   #  "nvidia-drm.modeset=1"
     #"video=1366x768@60"
     #"fbcon=nodefer"
   #  "nvidia.NVreg_preserveVideoMemoryAllocations=1" # DO NOT USE UNLESS NEEDED (ONLY TRY TO USE IF FSYNC DOESNT WORK)
     #"module_blacklist=i915"                         # Causes Problem
    ];
    initrd.kernelModules = [
   #  "nvidia"           # WARNING CAUSES LONGER BOOT TIMES
      "i915"             # for Correct early resolution intel available: amdgpu, i915, nouveau, (nvidia nvidia_modeset nvidia_uvm nvidia_drm) all togheter for nvidia
   #  "nvidia_modeset"
   #  "nvidia_uvm"
   #  "nvidia_drm"
    ];
  };

  environment = {
   #variables = {};           # this is for system wide early boot services stuff

    sessionVariables = {      # this is for the session of the logged in user

     #GDK_BACKEND="x11";
      PROTON_DXVK_SAREK = 1;

      # WARNING WARNING WARNING UNSET ALL IF ISSUES SHOW UP ( MESA HAS DEFAULTS ANYWAYS )

      # VAAPI (nvidia is basically useless)
      LIBVA_DRIVER_NAME = "i965";     # "i965" "iHD" for intel, "nvidia" "nouveau" for nvidia, "radeonsi" for amd

      # VDPAU (nvidia is basically useless)
      VDPAU_DRIVER = "va_gl";          # "va_gl" fot intel, "radeonsi" for amd, "nouveau" "nvidia" for nvidia

      # VULKAN ( WARNING MAY BREAK APPS IN OLDER GPUs )
    # ANV_DEBUG = "video-decode,video-encode";       # For intel
     #RADV_PERFTEST = "video_decode,video_encode";  # For AMD

      # VULKAN DEVICE FOR HYBRIDS ( to see available devices: MESA_VK_DEVICE_SELECT=list vulkaninfo )
    # MESA_VK_DEVICE_SELECT = "10de:fd4";               # WARNING ONLY THIS DEVICE: 10de:fd4 for nvidia, 8086:166 for intel ( Using “vid:did!” will have the same effect as using the MESA_VK_DEVICE_SELECT_FORCE_DEFAULT_DEVICE variable ) # WARNING BREAKS GAMESCOPE
     #MESA_VK_DEVICE_SELECT_FORCE_DEFAULT_DEVICE = 1;   # Forces the default

     #DRI_PRIME = 1;                    # For Prime Hybrid Laptops

    };
  };

  hardware = {

    nvidiaOptimus.disable = false;             # Completely disable and turn off nvidia GPU

    graphics = {
      enable = true;
     #package = config.boot.kernelPackages.nvidiaPackages.legacy_470;
      extraPackages = with pkgs; [ # (Nvidia-utils handles vaapi/vdpau)

        # General Libs (not neede)
       #libva-vdpau-driver                    # Vdpau For Hybrid Nvidia
       #libva                                 # Vaapi/Vdpau libs
       #libvdpau                              # Vaapi/Vdpau libs

        # Nvidia VAAPI (useless)
       #nvidia-vaapi-driver                   # CUDA based Translation for VAAPI

        # Intel VAAPI
        (intel-vaapi-driver.override {        # Old intel
          enableHybridCodec = true; })
       #intel-media-driver                    # New intel

        # Intel VDPAU
        libvdpau-va-gl                        # VDPAU Driver with OpenGL/VAAPI Backend

        # Intel VPL
       #intel-compute-runtime
     #  libvpl
     #  vpl-gpu-rt
     #  intel-compute-runtime-legacy1
       #intel-media-sdk                       # WARNING use stable only, legacy package

        # Intel OCL
     #  intel-ocl                             # Intel OCL

        # General OCL # OpenCL:(Not Needed/Works with Nvidia-utils/CHOOSE_ONLY_ONE)
     #  ocl-icd                               #StandAlone OpenCL For All!
       #khronos-ocl-icd-loader                #Khronos StandAlone OpenCL For All!
       #pocl                                  #LLVM Based/Hardware Indipendent

       # Intel VULKAN ( NOT NEEDED, IN MESA )
       #vulkan-loader                        # LunarG Vulkan loader
       #vulkan-validation-layers             # Official Khronos Vulkan validation layers

      ] ++
      [
       #mypkgs."_25-05".intel-media-sdk
      ];

      enable32Bit = true;
     #package32 = ;
      extraPackages32 = with pkgs.pkgsi686Linux; [
       #nvidia-vaapi-driver
       #libva-vdpau-driver
        intel-vaapi-driver                    # Intel CPU Graphics
        libvdpau-va-gl                        # Intel CPU Graphics
      ];
    };

    nvidia = lib.mkIf (driver == "nvidia") {
     #enabled = lib.mkForce true;
      package = config.boot.kernelPackages.nvidiaPackages.legacy_470;

      # Setting The Nvidia Package Manually Overrides This Completely
      # Available Names:
      # Newest Thing Available: bleeding_edge
      # Newer Than Production and New_Features: latest
      # Official Nvidia Names: beta, new_feature, production
      # Default: stable
      # Legacy: legacy_580
      # Vulkan: vulkan_beta
     #branch = if config.hardware.nvidia.datacenter.enable then "dc" else "stable";

     #moduleParams = { };                   # Kernel Params like Nvreg goes here. Dont use Kernel Params in above. use here
      modesetting.enable = true;
      nvidiaPersistenced = true;            # ensures all GPUs stay awake even during headless mode
      open = false;                         # Turing and later, and driver 515.43.04+
      videoAcceleration = true;
      nvidiaSettings = true;
      dynamicBoost.enable = false;          # Balance CPU GPU powerManagement using nvidia-powerd daemon (>510)
      forceFullCompositionPipeline = false; # Not Usually Recommended (for screen tearing)
     #datacenter.enable = true;
      powerManagement = {
        enable = true;                     # Experimental,can cause sleep/suspend fail.Enable if graphical issues or crashes after sleep
        finegrained = false;               # Experimental,Turns off GPU when not in use. ONLY works on Turing or newer
       #kernelSuspendNotifier = true;      # Requires 595 and above, replaces the systemd way of managing sleep/resume cases
      };

      prime = {                             # "sudo lshw -c display" to find PCI ID
        nvidiaBusId = "PCI:1:0:0";
        intelBusId = "PCI:0:2:0";
       #amdgpuBusId = "PCI:54:0:0";         # For AMD GPU
        allowExternalGpu = true;            # Enable if using an external GPU

        sync.enable = false;                 # Sync is dGPU Always on and being used

        reverseSync = {
         enable = false;
         setupCommands.enable = true;       # Disable in order to configure the NVIDIA GPU outputs manually using xrandr
        };

        offload = {                         # Offload is iGPU default and dGPU usage with "offload" command
            enable = true;
            enableOffloadCmd = config.hardware.nvidia.prime.offload.enable;
            offloadCmdMainProgram = "nvidia-run";   # default: "nvidia-offload"
        };
      };
    };
    nvidia-container-toolkit = lib.mkIf (driver == "nvidia") {
      enable = false;
      package = pkgs.nvidia-container-toolkit;
     #mounts = [ ]; # submodules
     #extraArgs = [ ];
     #csv-files = [ ];
      discovery-mode = "auto"; # one of "auto", "csv", "nvml", "wsl"
      suppressNvidiaDriverAssertion = false; # for wsl
      mount-nvidia-docker-1-directories = true;
      device-name-strategy = "index"; # one of "index", "uuid", "type-index"
    };
  };

 #specialisation.nvidia-offload.configuration = {
 # #system.nixos.label = "nvidia-offload";
 # #system.nixos.tags = [ "nvidia-offload" ];
 #  hardware.nvidia.prime = {
 #    nvidiaBusId = myStuff.mydGPUBusId;
 #    intelBusId = myStuff.myiGPUBusId;
 #    sync.enable = lib.mkForce false;
 #    offload = {
 #       enable = lib.mkForce true;
 #       enableOffloadCmd = true;
 #       offloadCmdMainProgram = "nvidia-offload";
 #    };
 #  };
 #};

  services = {

    xserver = lib.mkIf (driver == "nvidia") {

      videoDrivers = [

        "nvidia"         # WARNING NVIDIA SHOULD PREFERABLY BE THE ONLY ONE
       #"i915"           # Adding i915 for intel wont break anything but not doing anything either!


       #"modesetting"    # WARNING DO NOT USE MODSETTING AND FBDEV WITH NVIDIA
       #"fbdev"

      ];  # Load NVIDIA driver for Xorg and Wayland

#      serverLayoutSection = ''
#        Identifier     "Layout0"
#        Screen      0  "Screen0"
#      '';
#
#     deviceSection = ''
#       Identifier     "Device0"
#       Driver         "nvidia"
#       Option         "NoLogo" "1"
#     '';
#
#     screenSection = ''
#       Identifier     "Screen0"
#       Device         "Device0"
#       DefaultDepth    24
#     '';
#
#     serverFlagsSection = ''
#       Option "IgnoreABI" "1"
#     '';

#     deviceSection = ''
#Identifier "Device-nvidia[0]"
#Driver "nvidia"
#VendorName     "NVIDIA Corporation"
#
#
#Option "SidebandSocketPath" "/run/nvidia-xdriver/"
#BusID "PCI:1:0:0"
#Option "AllowExternalGpus"
#Option "AllowEmptyInitialConfiguration"
#     '';

    };

    lact = {                        # OverClocking GUI App
      enable = false;
      package = pkgs.lact;
    };

   #cardwired
   #  enable = true;
   #  package = pkgs.cardwire;
   #  settings = {
   #    external_display_auto_switch = ;
   #    experimental_nvidia_block = ;
   #    battery_auto_switch_mode = ;
   #    battery_auto_switch = ;
   #    auto_apply_gpu_state = ;
   #  };
   #};

   #ollama = {
   #  acceleration = false;
   #};
    switcherooControl = {
      package = pkgs.switcheroo-control;
      enable = false;
    };
  };

 #programs.steam.extraCompatPackages = [ proton-sarek-async ];
 #home-manager.users.${admin} = {
 #  programs.lutris.protonPackages = [ proton-sarek-async ];
 #  home.activation = {
 #    SarekLink = lib.hm.dag.entryAfter ["writeBoundary"] ''
 #      ln -sf ${proton-sarek-async.steamcompattool} "$HOME/.steam/steam/compatibilitytools.d"
 #    '';
 #  };
 #};

  environment.systemPackages = [

    (pkgs.writeShellScriptBin "no" ''
      export __NV_PRIME_RENDER_OFFLOAD=1
      export __NV_PRIME_RENDER_OFFLOAD_PROVIDER=NVIDIA-G0
      export __GLX_VENDOR_LIBRARY_NAME=nvidia
      export __VK_LAYER_NV_optimus=NVIDIA_only
      exec "$@"
    '')

  ];

  programs.gamescope = {
    env = {
     #XDG_RUNTIME_DIR = "/run/user/1001";
     #WAYLAND_DISPLAY = "wayland-1";
     #DISPLAY = ":0";
     #__NV_PRIME_RENDER_OFFLOAD = "1";
     #__NV_PRIME_RENDER_OFFLOAD_PROVIDER="NVIDIA-G0";
     #__VK_LAYER_NV_optimus = "NVIDIA_only";
     #__GLX_VENDOR_LIBRARY_NAME = "nvidia";
     #MESA_VK_DEVICE_SELECT = "";
     #ANV_DEBUG = "";
    };
   #args = [  ];
  };

  programs.steam.gamescopeSession = {
   #args = [  ];
   #steamArgs = [  ];
    env = {
     #__NV_PRIME_RENDER_OFFLOAD = "1";
     #__NV_PRIME_RENDER_OFFLOAD_PROVIDER="NVIDIA-G0";
     #__VK_LAYER_NV_optimus = "NVIDIA_only";
     #__GLX_VENDOR_LIBRARY_NAME = "nvidia";
     #MESA_VK_DEVICE_SELECT = "";
     #ANV_DEBUG = "";
    };
  };

 #programs.moonlight-qt = {
 #  enable = true;
 #  package = pkgs.moonlight-qt;
 #  capSysNice = true;
 #};

  # NVIDIA issue after systemd v256; laptops freeze after sleep, randomly!
  systemd.services = {
    systemd-suspend = {
      overrideStrategy = "asDropinIfExists";
      serviceConfig = {
        Environment = ''"SYSTEMD_SLEEP_FREEZE_USER_SESSIONS=false"'';
      };
    };
    systemd-suspend-then-hibernate = {
      overrideStrategy = "asDropinIfExists";
      serviceConfig = {
        Environment = ''"SYSTEMD_SLEEP_FREEZE_USER_SESSIONS=false"'';
      };
    };
    systemd-hibernate = {
      overrideStrategy = "asDropinIfExists";
      serviceConfig = {
        Environment = ''"SYSTEMD_SLEEP_FREEZE_USER_SESSIONS=false"'';
      };
    };
    systemd-hybrid-sleep = {
      overrideStrategy = "asDropinIfExists";
      serviceConfig = {
        Environment = ''"SYSTEMD_SLEEP_FREEZE_USER_SESSIONS=false"'';
      };
    };
    nvidia-suspend = {
      overrideStrategy = "asDropinIfExists";
      serviceConfig = {
        Environment = ''"SYSTEMD_SLEEP_FREEZE_USER_SESSIONS=false"'';
      };
    };

    # powerUpCommands replacement
    post-resume-nvidia-script = {
      description = "run commands after sleep for nvidia issues";
      after = [
       #"suspend.target"
       #"hibernate.target"
       #"hybrid-sleep.target"
       #"suspend-then-hibernate.target"

       #"systemd-suspend.service"
       #"systemd-hibernate.service"
       #"systemd-hybrid-sleep.service"
       #"systemd-suspend-then-hibernate.service"

        "nvidia-resume.service"
        "nvidia-hibernate.service"
      ];
      wantedBy = [
        "suspend.target"
        "hibernate.target"
        "hybrid-sleep.target"
        "suspend-then-hibernate.target"
      ];
      serviceConfig = {
       #User = admin;
        Type = "oneshot";
        ExecStart =
          let
            post-resume-nvidia-script = pkgs.writeShellScriptBin "post-resume-nvidia-script" ''
              if [ -f "/tmp/protonvpn-stop" ]; then
                ${pkgs.util-linux}/bin/kill -CONT "$(${pkgs.procps}/bin/pgrep -n protonvpn)" || true
                rm -f /tmp/protonvpn-stop
              fi
            '';
          in
        "${post-resume-nvidia-script}/bin/post-resume-nvidia-script";
      };
    };
  };

            #${pkgs.util-linux}/bin/runuser -u "${admin}" -- ${pkgs.proton-vpn-cli}/bin/protonvpn disconnect || true && \
            #${pkgs.procps}/bin/pkill protonvpn || true && \
            #${pkgs.util-linux}/bin/runuser -u "${admin}" -- ${proton-vpn-old}/bin/proton-vpn-old || true & \

  powerManagement = {
    powerDownCommands =
      let
        proton-kill = pkgs.writeShellScriptBin "proton-kill" ''
          if ${pkgs.procps}/bin/pgrep protonvpn > /dev/null; then
            ${pkgs.util-linux}/bin/kill -STOP "$(${pkgs.procps}/bin/pgrep -n protonvpn)" || true
            ${pkgs.coreutils-full}/bin/touch /tmp/protonvpn-stop || true
          fi
        '';
      in
    ''
      ${proton-kill}/bin/proton-kill
    '';
   #powerUpCommands =  # Depricated, use oneshot systemd services instead
   #  let
   #    proton-resume = pkgs.writeShellScriptBin "proton-resume" ''
   #      if [ -f "/tmp/protonvpn-stop" ]; then
   #        ${pkgs.util-linux}/bin/kill -CONT "$(${pkgs.procps}/bin/pgrep -n protonvpn)" || true
   #        rm -f /tmp/protonvpn-stop
   #      fi
   #    '';
   #  in
   #''
   #  ${proton-resume}/bin/proton-resume
   #'';
  };



};}

/*
  config.boot.kernelPackages.nvidiaPackages.stable;
  config.boot.kernelPackages.nvidiaPackages.latest;
  config.boot.kernelPackages.nvidiaPackages.beta;
  config.boot.kernelPackages.nvidiaPackages.production;  # (installs 550)
  config.boot.kernelPackages.nvidiaPackages.vulkan_beta;
  config.boot.kernelPackages.nvidiaPackages.legacy_535;
  config.boot.kernelPackages.nvidiaPackages.legacy_470;
  config.boot.kernelPackages.nvidiaPackages.legacy_390;
  config.boot.kernelPackages.nvidiaPackages.legacy_340;

  # OR; Pair Nvidia Driver With Correct Package Kernel name
  pkgs-stable.linuxKernel.packages.linux_6_6.nvidia_x11_legacy470;
  pkgs.linuxKernel.packages.linux_6_14.nvidia_x11_legacy470;
  pkgs.linuxKernel.packages.linux_6_13.nvidia_x11_legacy470;
  pkgs.linuxKernel.packages.linux_6_12.nvidia_x11_legacy390;
  pkgs.linuxKernel.packages.linux_6_6.nvidia_x11_legacy535;
*/
