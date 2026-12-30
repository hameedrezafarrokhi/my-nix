{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  util-macros,
  xorgproto,
  libdrm,
  libgbm,
  libGL,
  libpciaccess,
  udev,
  xlibre-xserver,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "xlibre-xf86-video-ati";
  version = "25.0.1";

  src = fetchFromGitHub {
    owner = "X11Libre";
    repo = "xf86-video-ati";
    tag = "xlibre-xf86-video-ati-${finalAttrs.version}";
    hash = "sha256-PR3z/hn/k15q1Npbb9f5Ca2OfEmQx8edYbOPPKNd3hI=";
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
    libdrm
    libgbm
    libGL
    libpciaccess
    udev
  ];

  configureFlags = [
    "--with-xorg-module-dir=${placeholder "out"}/lib/xorg/modules"
  ];

  meta = {
    description = "XLibre driver for ATI and Radeon graphics";
    homepage = "https://github.com/X11Libre/xf86-video-ati";
    license = with lib.licenses; [
      mit
      x11
      hpndSellVariant
    ];
    platforms = lib.platforms.unix;
  };
})
