final: prev:
let
  xlibre-xserver = final.callPackage ./pkgs/by-name/xl/xlibre-xserver/package.nix { };
  xlibre-xf86-video-amdgpu =
    final.callPackage ./pkgs/by-name/xl/xlibre-xf86-video-amdgpu/package.nix
      { inherit xlibre-xserver; };
  xlibre-xf86-video-nouveau =
    final.callPackage ./pkgs/by-name/xl/xlibre-xf86-video-nouveau/package.nix
      { inherit xlibre-xserver; };
  xlibre-xf86-video-fbdev = final.callPackage ./pkgs/by-name/xl/xlibre-xf86-video-fbdev/package.nix {
    inherit xlibre-xserver;
  };
  xlibre-xf86-video-intel = final.callPackage ./pkgs/by-name/xl/xlibre-xf86-video-intel/package.nix {
    inherit xlibre-xserver;
  };
  xlibre-xf86-video-ati = final.callPackage ./pkgs/by-name/xl/xlibre-xf86-video-ati/package.nix {
    inherit xlibre-xserver;
  };
  xlibre-xf86-video-qxl = final.callPackage ./pkgs/by-name/xl/xlibre-xf86-video-qxl/package.nix {
    inherit xlibre-xserver;
  };
  xlibre-xf86-video-vmware =
    final.callPackage ./pkgs/by-name/xl/xlibre-xf86-video-vmware/package.nix
      { inherit xlibre-xserver; };
  xlibre-xf86-input-libinput =
    final.callPackage ./pkgs/by-name/xl/xlibre-xf86-input-libinput/package.nix
      { inherit xlibre-xserver; };
  xlibre-xf86-input-evdev = final.callPackage ./pkgs/by-name/xl/xlibre-xf86-input-evdev/package.nix {
    inherit xlibre-xserver;
  };
  xlibre-xf86-input-wacom = final.callPackage ./pkgs/by-name/xl/xlibre-xf86-input-wacom/package.nix {
    inherit xlibre-xserver;
  };
in
{
  inherit xlibre-xserver;

  # NixOS's existing xserver module refers to these attributes.  Redirecting
  # them here keeps the module and all existing services.xserver options
  # unchanged while making this configuration use XLibre.
  xorg-server = xlibre-xserver;

  # Keep Xvfb based on the original Xorg server.
  xvfb = prev.xvfb.override {
    xorg-server = prev.xorg-server;
  };

  plasma-desktop = prev.plasma-desktop.override {
    xorg-server = prev.xorg-server;
    xf86-input-libinput = prev.xf86-input-libinput;
    xf86-input-evdev = prev.xf86-input-evdev;
  };

  gdm = prev.gdm.override {
    xorg-server = prev.xorg-server;
  };

  mutter = prev.mutter.override {
    xorg-server = prev.xorg-server;
  };

  xf86-video-amdgpu = xlibre-xf86-video-amdgpu;
  xf86-video-nouveau = xlibre-xf86-video-nouveau;
  xf86-video-fbdev = xlibre-xf86-video-fbdev;
  xf86-video-intel = xlibre-xf86-video-intel;
  xf86-video-ati = xlibre-xf86-video-ati;
  xf86-video-qxl = xlibre-xf86-video-qxl;
  xf86-video-vmware = xlibre-xf86-video-vmware;
  xf86-input-libinput = xlibre-xf86-input-libinput;
  xf86-input-evdev = xlibre-xf86-input-evdev;
  xf86-input-wacom = xlibre-xf86-input-wacom;

  inherit
    xlibre-xf86-video-amdgpu
    xlibre-xf86-video-nouveau
    xlibre-xf86-video-fbdev
    xlibre-xf86-video-intel
    xlibre-xf86-video-ati
    xlibre-xf86-video-qxl
    xlibre-xf86-video-vmware
    xlibre-xf86-input-libinput
    xlibre-xf86-input-evdev
    xlibre-xf86-input-wacom
    ;
}
