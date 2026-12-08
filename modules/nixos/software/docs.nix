{ config, lib, pkgs, utils, ... }:

{ config = lib.mkIf (config.my.software.docs.enable) {

  environment.systemPackages =

  (utils.removePackagesByName ( with pkgs; [

   #libreoffice-qt6-fresh         ##Office (qt/kde unwrapped)
   #libreoffice-fresh             ##Office (rolling)
   #libreoffice                   ##Office (stable)          # lots of overrides
    libreoffice-stable            ##Office (stable Another)

   #onlyoffice-desktopeditors     ##Office only!

   #wpsoffice

   #evince                        ##PDF (Gnome)
   #xreader                       ##PDF (Cinnamon)
    sioyek
   #papers
    kdePackages.okular
   #calibre                       ##PDF/ebook (not that good)
   #pdfarranger                   ##PDF editor
   #karp                          ##KDEs pdfarranger Alternative

   #foliate

    kdePackages.kate              ##text editor GUI (KDE)
    kdePackages.ghostwriter       ##markdown editor GUI (KDE)

   #pulsar
    ledit

    nedit

   #geany
    geany-with-vte

   #notesnook                     ##Online notes
   #joplin-desktop                ##Online notes

    iotas                         ##Markdown
   #kdePackages.marknote          ##Markdown (kde)
   #apostrophe                    ##Markdown
   #folio                         ##Markdown

    rnote                         ##Handwriting notes
    drawy

    kdePackages.kompare           ##Compare Documents and Texts
    meld

   #morphosis                     ##Convert docs
   #gnome-frog                    ##PDF/img text extractor

  ] ) config.my.software.docs.exclude)

   ++

  config.my.software.docs.include

 #++ [(pkgs.callPackage ../myPackages/geany-plugins.nix { enableAllPlugins = true; })]
 #++ [(pkgs.callPackage ../myPackages/geany-plugins-wrapper.nix {
 #       geany-plugins = pkgs.callPackage ../myPackages/geany-plugins.nix {
 #         enableAllPlugins = true;
 #       };
 #   })]

  ;

  programs = {

    vim = {
      enable = true;
      package = pkgs.vim-full;
      defaultEditor = false;
    };

    neovim = {
      enable = true;
      package = pkgs.neovim-unwrapped;
      withNodeJs = false;
      withPython3 = true;
      withRuby = true;
      defaultEditor = true;
     #configure = { };
      viAlias = false;
      vimAlias = false;
     #runtime = { };
    };

    evince.enable = false;

  };

};}
