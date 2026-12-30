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
  spice-protocol,
  udev,
  xlibre-xserver,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "xlibre-xf86-video-qxl";
  version = "25.0.0";

  src = fetchFromGitHub {
    owner = "X11Libre";
    repo = "xf86-video-qxl";
    tag = "xlibre-xf86-video-qxl-${finalAttrs.version}";
    hash = "sha256-CHqmOehS01JZAtp4pGU7j6mR2ccqI6w2TpK2hhd/XR0=";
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
    spice-protocol
    udev
  ];

  configureFlags = [
    "--with-xorg-module-dir=${placeholder "out"}/lib/xorg/modules"
  ];

  meta = {
    description = "XLibre driver for QXL virtual GPUs";
    homepage = "https://github.com/X11Libre/xf86-video-qxl";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
})
