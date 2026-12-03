{ config, lib, pkgs, mypkgs, utils, ... }:

{ config = lib.mkIf (config.my.software.codecs.enable) {

  environment.systemPackages =

  (utils.removePackagesByName ( with pkgs; [

    ffmpeg-full
   #((ffmpeg-full.override {
   #    withUnfree = true;
   #    withHeadlessDeps = true;
   #    withFullDeps = true;
   #    withNvcodec = true;
   #    withGPL = true;
   #  }).overrideAttrs (_:{doCheck = false; }))
   #ffmpeg
    ffmpegthumbnailer
    flac
    fdk_aac
    libopenaptx
   #libfreeaptx
    lame

    taglib_extras
    wslay
  ##previewqt

    x265
    x264
    libde265
    openh264
    libvpx

    libdvdnav
    libdvdcss
    libdvdread
    libbluray

    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-ugly
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-libav
   #gst_all_1.gst-vaapi    # WARNING REMOVED PACKAGE

   #imagemagick
    imagemagickBig

  ] ) config.my.software.codecs.exclude)

   ++

  config.my.software.codecs.include

   ++

  [
   #mypkgs.stable.previewqt
  ];

};}
