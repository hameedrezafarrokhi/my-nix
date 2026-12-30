{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  util-macros,
  xorgproto,
  libinput,
  xlibre-xserver,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "xlibre-xf86-input-libinput";
  version = "25.0.2";

  outputs = [
    "out"
    "dev"
  ];

  src = fetchFromGitHub {
    owner = "X11Libre";
    repo = "xf86-input-libinput";
    tag = "xlibre-xf86-input-libinput-${finalAttrs.version}";
    hash = "sha256-dmPfJKGIRybDuRRspB0e0D/W3tEaHJYC5RIVouKBr+I=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    util-macros
  ];

  buildInputs = [
    xorgproto
    libinput
    xlibre-xserver
  ];

  configureFlags = [
    "--with-xorg-module-dir=${placeholder "out"}/lib/xorg/modules"
    "--with-sdkdir=${placeholder "dev"}/include/xorg"
  ];

  meta = {
    description = "XLibre input driver based on libinput";
    homepage = "https://github.com/X11Libre/xf86-input-libinput";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
})
