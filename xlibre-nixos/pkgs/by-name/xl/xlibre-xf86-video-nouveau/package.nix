{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  util-macros,
  xorgproto,
  libdrm,
  libpciaccess,
  udev,
  xlibre-xserver,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "xf86-video-nouveau";
  version = "25.0.1";

  src = fetchFromGitHub {
    owner = "X11Libre";
    repo = "xf86-video-nouveau";
    tag = "xlibre-xf86-video-nouveau-${finalAttrs.version}";
    hash = "sha256-UOnAStqhcv1SlrDTBdyMVbSmrpn9TIiFjWcJ1xy/INg=";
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
    libpciaccess
    udev
  ];

  configureFlags = [
    "--with-xorg-module-dir=${placeholder "out"}/lib/xorg/modules"
  ];

  meta = {
    description = "XLibre driver for NVIDIA video cards using Nouveau";
    homepage = "https://github.com/X11Libre/xf86-video-nouveau";
    license = with lib.licenses; [
      mit
      hpndSellVariant
    ];
    platforms = lib.platforms.unix;
  };
})
