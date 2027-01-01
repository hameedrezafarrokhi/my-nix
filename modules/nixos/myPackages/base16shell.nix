{
  lib,
  stdenvNoCC ,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation rec {
  pname = "base16-shell";
  version = "2022-09-13";

  src = fetchFromGitHub {
    owner = "chriskempson";
    repo = "base16-shell";
    rev = "588691ba71b47e75793ed9edfcfaa058326a6f41";
    hash = "sha256-X89FsG9QICDw3jZvOCB/KsPBVOLUeE7xN3VCtf0DD3E=";
  };

  installPhase = ''
    mkdir -p $out/share/base16-shell
    cp -r ./scripts $out/share/base16-shell/
    cp -r ./templates $out/share/base16-shell/
  '';

  meta = with lib; {
    homepage = "https://github.com/chriskempson/base16-shell";
    description = " ";
    longDescription = '' '';
    license = licenses.mit;
    maintainers = with maintainers; [ meee ];
    platforms = platforms.all;
    mainProgram = "base16-shell";
  };
}
