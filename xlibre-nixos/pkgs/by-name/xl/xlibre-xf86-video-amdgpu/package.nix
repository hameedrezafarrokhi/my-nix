{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  libdrm,
  libgbm,
  libGL,
  udev,
  xorgproto,
  xlibre-xserver,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "xf86-video-amdgpu";
  version = "25.1.3";

  src = fetchFromGitHub {
    owner = "X11Libre";
    repo = "xf86-video-amdgpu";
    tag = "xlibre-xf86-video-amdgpu-${finalAttrs.version}";
    hash = "sha256-lCnCdTiePDiPSpAG9MA8aHRajc+iNndcc5bOZ9LYwDM=";
  };

  hardeningDisable = [ "bindnow" ];
  strictDeps = true;

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    libdrm
    libgbm
    libGL
    udev
    xorgproto
    xlibre-xserver
  ];

  mesonFlags = [
    "-Dmoduledir=xorg/modules"
    "-Dconfigdir=share/X11/xorg.conf.d"
  ];

  meta = {
    description = "XLibre driver for AMD Radeon GPUs using the amdgpu kernel driver";
    homepage = "https://github.com/X11Libre/xf86-video-amdgpu";
    license = with lib.licenses; [
      hpndSellVariant
      mit
      x11
    ];
    platforms = lib.platforms.linux;
  };
})
