{ config, lib, pkgs, mypkgs, utils, ... }:

let

  base16-shell = pkgs.callPackage ../myPackages/base16shell.nix { };

in

{ config = lib.mkIf (config.my.software.theming.enable) {

  environment.systemPackages =

  (utils.removePackagesByName ( with pkgs; [

   #base16-schemes
   #base16-shell-preview
   #base16-universal-manager
   #flavours

   #nordic                        ##Nordic theme for kde
   #kdePackages.breeze-grub       ##Breeze for grub

    kdePackages.qtstyleplugin-kvantum
    libsForQt5.qtstyleplugin-kvantum

    libsForQt5.qt5ct
    kdePackages.qt6ct

    libsForQt5.qtgraphicaleffects
    libsForQt5.qtquickcontrols2
    libsForQt5.qtbase
   #libsForQt5.qt5.qtdeclarative
   #libsForQt5.kdeclarative
    libsForQt5.qtwayland
   #libsForQt5.plasma-wayland-protocols
   #libsForQt5.kwayland
   #libsForQt5.kwayland-integration
    libsForQt5.qtmultimedia
    libsForQt5.qtsvg

    kdePackages.qtbase.dev

   #catppuccin
   #catppuccin-kde
   #catppuccin-gtk
   #catppuccin-sddm
   #catppuccin-sddm-corners
   #catppuccin-papirus-folders
   #catppuccin-grub
   #catppuccin-qt5ct
   #catppuccin-kvantum
   #catppuccin-cursors
   #catppuccinifier-gui
   #catppuccinifier-cli
   #catppuccin-whiskers
   #catppuccin-catwalk

    papirus-folders

   #libsForQt5.bismuth

    # GRUB Themes
   #catppuccin-grub

    gowall
    dipc
    stylish
    wpgtk
   #wallrizz   # WARNING has insecure deps (quickjs)
   #hyprlax    # wayland only
   #sunpaper   # LARGE SIZE
    lutgen-studio

    base16-shell-preview
    base16-schemes
   #base16-universal-manager


  ] ) config.my.software.theming.exclude)

   ++

  config.my.software.theming.include

   ++

  [
   #mypkgs.stable.gradience                     ##Theming for gtk2/3/4
  ];

  environment.variables = {
    "BASE16_SHELL" = "${base16-shell}/share/base16-shell/";
  };

};}
