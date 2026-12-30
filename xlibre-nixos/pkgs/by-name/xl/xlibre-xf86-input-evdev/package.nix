{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  util-macros,
  xorgproto,
  libevdev,
  udev,
  mtdev,
  xlibre-xserver,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "xlibre-xf86-input-evdev";
  version = "25.0.0";

  outputs = [
    "out"
    "dev"
  ];

  src = fetchFromGitHub {
    owner = "X11Libre";
    repo = "xf86-input-evdev";
    tag = "xlibre-xf86-input-evdev-${finalAttrs.version}";
    hash = "sha256-Wed22W6rYm/78v8i6TBBfyUN4RdmEsOEfCr1ecBgisE=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    util-macros
  ];

  buildInputs = [
    xorgproto
    libevdev
    udev
    mtdev
    xlibre-xserver
  ];

  configureFlags = [
    "--with-sdkdir=${placeholder "dev"}/include/xorg"
    "--with-xorg-module-dir=${placeholder "out"}/lib/xorg/modules"
  ];

  meta = {
    description = "XLibre generic Linux input driver";
    homepage = "https://github.com/X11Libre/xf86-input-evdev";
    license = with lib.licenses; [
      hpndSellVariant
      mit
    ];
    platforms = lib.platforms.unix;
  };
})
