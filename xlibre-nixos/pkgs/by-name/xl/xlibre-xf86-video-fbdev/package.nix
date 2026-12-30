{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  util-macros,
  xorgproto,
  libpciaccess,
  xlibre-xserver,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "xf86-video-fbdev";
  version = "25.0.0";

  src = fetchFromGitHub {
    owner = "X11Libre";
    repo = "xf86-video-fbdev";
    tag = "xlibre-xf86-video-fbdev-${finalAttrs.version}";
    hash = "sha256-b/zygUDsJDRc9n70KEtRPnHRiwuPWdiFQEojocCrTmE=";
  };

  hardeningDisable = [ "bindnow" ];
  strictDeps = true;

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    util-macros
    xlibre-xserver
  ];

  buildInputs = [
    xlibre-xserver
    xorgproto
    libpciaccess
  ];

  configureFlags = [
    "--with-xorg-module-dir=${placeholder "out"}/lib/xorg/modules"
  ];

  meta = {
    description = "XLibre framebuffer device video driver";
    homepage = "https://github.com/X11Libre/xf86-video-fbdev";
    license = lib.licenses.x11;
    platforms = lib.platforms.unix;
  };
})
