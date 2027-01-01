{
  lib,
  stdenv,
  fetchFromGitHub,

  libx11,
  libxft,
  libxrandr,
  libxrender,
  libxres,
  libxcursor,
  libxext,
  libxi,
  libxinerama,
  libxmu,
  libxpm,
  libxmp,
  libxt,
  libxdamage,
  libxdmcp,
  libxcomp,
  libxcomposite,
  libxkbcommon,

  libxcb,
  libxcb-wm,
  libxcb-util,
  libxcb-render-util,
  libxcb-keysyms,
  libxcb-image,
  libxcb-errors,
  libxcb-cursor,

  pkg-config,
  cairo,
}:

stdenv.mkDerivation rec {
  pname = "EvoX11";
  version = "2023-12-25";

  src = fetchFromGitHub {
    owner = "REED14";
    repo = "EvoX11";
    rev = "e80a9f4e5be4052883495f58f3a445b4c2e1c778";
    hash = "sha256-fAPdv2L77y7AaY0QGNhwxG+kIR68BXycmBh+8xgHORk=";
  };

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    libx11
    libxft
    libxrandr
    libxrender
    libxres
    libxcursor
    libxext
    libxi
    libxinerama
    libxmu
    libxpm
    libxmp
    libxt
    libxdamage
    libxdmcp
    libxcomp
    libxcomposite
    libxkbcommon

    libxcb
    libxcb-wm
    libxcb-util
    libxcb-render-util
    libxcb-keysyms
    libxcb-image
    libxcb-errors
    libxcb-cursor
    cairo

  ];

  installPhase = ''
    mkdir -p $out/bin
    cp EvoX11 $out/bin/xcompmgr-wind
  '';

  meta = with lib; {
    homepage = "https://github.com/REED14/EvoX11";
    description = " ";
    longDescription = '' '';
    license = licenses.mit;
    maintainers = with maintainers; [ meee ];
    platforms = platforms.all;
    mainProgram = "EvoX11";
  };
}
