{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  dri-pkgconfig-stub,
  libdrm,
  libpciaccess,
  libpng,
  libx11,
  libxcb,
  libxcb-util,
  libxcursor,
  libxdamage,
  libxfixes,
  libxinerama,
  libxrandr,
  libxrender,
  libxscrnsaver,
  libxshmfence,
  libxtst,
  libxv,
  libxvmc,
  libxxf86vm,
  pixman,
  valgrind,
  xorgproto,
  xlibre-xserver,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "xlibre-xf86-video-intel";
  version = "25.0.3";

  src = fetchFromGitHub {
    owner = "X11Libre";
    repo = "xf86-video-intel";
    tag = "xlibre-xf86-video-intel-${finalAttrs.version}";
    hash = "sha256-zD1LeZiDzFGj/Dn+Id8QnPoOtt9izhXy7CDK77JD9yI=";
  };

  hardeningDisable = [ "bindnow" ];
  strictDeps = true;

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    dri-pkgconfig-stub
    libdrm
    libpciaccess
    libpng
    libx11
    libxcb
    libxcb-util
    libxcursor
    libxdamage
    libxfixes
    libxinerama
    libxrandr
    libxrender
    libxscrnsaver
    libxshmfence
    libxtst
    libxv
    libxvmc
    libxxf86vm
    pixman
    valgrind
    xorgproto
    xlibre-xserver
  ];

  mesonFlags = [
    "-Dxorg-module-dir=${placeholder "out"}/lib/xorg/modules"
  ];

  meta = {
    description = "XLibre driver for Intel graphics";
    homepage = "https://github.com/X11Libre/xf86-video-intel";
    license = with lib.licenses; [
      mit
      hpndSellVariant
    ];
    platforms = lib.platforms.linux;
  };
})
