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

  meson,
  ninja,
}:

stdenv.mkDerivation rec {
  pname = "xcompmgr-zoom";
  version = "2026-10-31";

  src = fetchFromGitHub {
    owner = "crazyboycjr";
    repo = "xcompmgr-zoom";
    rev = "668d8180591c448f39e518035f1b78ea4aab903a";
    hash = "sha256-cvwiQsK3IZNKL9xPefETx68zML85z5Jc3SIF2AI/5i8=";
  };

  nativeBuildInputs = [
    pkg-config
    meson
    ninja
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

  ];

  postInstall = ''
    mv $out/bin/xcompmgr $out/bin/xcompmgr-zoom
  '';

  meta = with lib; {
    homepage = "https://github.com/crazyboycjr/xcompmgr-zoom";
    description = " ";
    longDescription = '' '';
    license = licenses.mit;
    maintainers = with maintainers; [ meee ];
    platforms = platforms.all;
    mainProgram = "xcompmgr-zoom";
  };
}
