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
  libx11,
  libxext,
  udev,
  xlibre-xserver,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "xlibre-xf86-video-vmware";
  version = "25.0.0";

  src = fetchFromGitHub {
    owner = "X11Libre";
    repo = "xf86-video-vmware";
    tag = "xlibre-xf86-video-vmware-${finalAttrs.version}";
    hash = "sha256-tMLVEFyMFEsRyHGaxQmx46zsloDYcXp8qZ3AwGypm/w=";
  };

  hardeningDisable = [ "bindnow" ];
  strictDeps = true;
  env.NIX_CFLAGS_COMPILE = "-Wno-error=address";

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
    libx11
    libxext
    udev
  ];

  configureFlags = [
    "--with-xorg-module-dir=${placeholder "out"}/lib/xorg/modules"
  ];

  meta = {
    description = "XLibre driver for VMware virtual GPUs";
    homepage = "https://github.com/X11Libre/xf86-video-vmware";
    license = with lib.licenses; [
      x11
      mit
    ];
    platforms = lib.intersectLists lib.platforms.linux lib.platforms.x86;
  };
})
