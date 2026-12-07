{ config, pkgs, lib, ... }:

{ config = lib.mkIf (config.my.apps.onlyoffice.enable) {

  programs.onlyoffice = {
    enable = true;
    package = pkgs.onlyoffice-desktopeditors.override {
      extraFontPackages = #config.my.fonts.packages; #++ [ pkgs.nanum pkgs.liberation_ttf ];
      with pkgs; [
        junction-font

        noto-fonts /*noto-fonts-emoji*/ noto-fonts-color-emoji noto-fonts-monochrome-emoji noto-fonts-emoji-blob-bin

        terminus_font tamsyn termsyn terminus_font_ttf

        roboto roboto-mono roboto-serif roboto-flex

        dejavu_fonts hack-font font-awesome bront_fonts

        ir-standard-fonts vazirmatn vazir-code-font
        nika-fonts behdad-fonts shabnam-fonts samim-fonts sahel-fonts
        parastoo-fonts nahid-fonts gandom-fonts

        corefonts   # ms unfree fonts
        comic-mono

        inter

        fira-sans
        fira-code-symbols
        fira-code
        fantasque-sans-mono
        icomoon-feather

        liberation_ttf
      ];
    };
    settings = {
     #titlebar = "custom";
      maximized = true;
     #forcedRtl = false;
      editorWindowMode = false;
     #UITheme = "theme-contrast-dark";
    };
  };

};}
