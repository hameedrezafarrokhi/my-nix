{
  lib,
  stdenv,
  autoreconfHook,
  fetchFromGitHub,
  xorgproto,
  libx11,
  libxext,
  libxi,
  libxinerama,
  libxrandr,
  libxrender,
  ncurses,
  pixman,
  pkg-config,
  udev,
  udevCheckHook,
  util-macros,
  xlibre-xserver,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "xlibre-xf86-input-wacom";
  version = "25.0.0";

  src = fetchFromGitHub {
    owner = "X11Libre";
    repo = "xf86-input-wacom";
    tag = "xlibre-xf86-input-wacom-${finalAttrs.version}";
    hash = "sha256-SJAj5jZm47JrDnckSeZP7le0pBt2T9EH8jQFx+3mn0w=";
  };

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    udevCheckHook
    util-macros
  ];

  buildInputs = [
    libx11
    libxext
    libxi
    libxinerama
    libxrandr
    libxrender
    ncurses
    pixman
    udev
    xorgproto
    xlibre-xserver
  ];

  configureFlags = [
    "--with-xorg-module-dir=${placeholder "out"}/lib/xorg/modules"
    "--with-sdkdir=${placeholder "out"}/include/xorg"
    "--with-xorg-conf-dir=${placeholder "out"}/share/X11/xorg.conf.d"
  ];

  strictDeps = true;

  meta = {
    description = "XLibre Wacom input driver";
    homepage = "https://github.com/X11Libre/xf86-input-wacom";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
  };
})
