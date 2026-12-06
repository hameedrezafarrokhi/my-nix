{ config, pkgs, lib, ... }:

{ config = lib.mkIf (config.my.network.avahi.enable) {

  services.avahi = {
    enable = true;
    package = pkgs.avahi;

    openFirewall = true;
    wideArea = false;

    settings = {
      publish = {
        disable-publishing = true;
        disable-user-service-publishing = true;
        publish-domain = false;
        publish-workstation = false;
        publish-hinfo = false;
        publish-addresses = false;
      };
      reflector = {
        enable-reflector = false;
      };
      server = {
        allow-point-to-point = false;
        use-ipv6 = config.networking.enableIPv6;
        use-ipv4 = true;
        host-name = config.networking.hostName;
       #domain-name = "local";
       #browseDomains = [ ];
       #cache-entries-max = [ "https" "http" ];
       #allow-interfaces = null;
       #deny-interfaces = null;
      };
    };

   #nssmdns4 = false;
   #nssmdns6 = false;
   #extraServiceFiles = { };
   #extraConfig = '' '';

  };

};}
