{ config, pkgs, lib, ... }:

{ config = lib.mkIf (config.my.xdg.enable) {

  xdg = {
    menus.enable = true;
    sounds.enable = true;
    autostart.enable = true;
    icons = {
      enable = true;
     #fallbackCursorThemes = [ "default" "breeze_cursors" "Breeze Dark" "Catppuccin Macchiato Sapphire" "Nordic-cursors" ];
    };
    directories = {
      enable = true;
      state-home = "$HOME/.local/state/";
      data-home = "$HOME/.local/share/";
      config-home = "$HOME/.config/";
      cache-home = "$HOME/.cache/";
    };
  };

  # XDG autostart files for sessions without a desktop manager
  services.xserver.desktopManager.runXdgAutostartIfNone = true;

};}
