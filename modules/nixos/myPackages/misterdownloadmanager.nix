{
  lib,
  stdenv,
  stdenvNoCC,
  rustPlatform,
  fetchFromGitHub,
  fetchurl,
  appimageTools,
  autoPatchelfHook,
  pkg-config,
  makeWrapper,
  dbus,
  libxkbcommon,
  libGL,
  vulkan-loader,
  wayland,
  libx11,
  libxcursor,
  libxi,
  libxrandr,
  libxcb,
  yt-dlp,
  ffmpeg,

  # Pick at most one; with both false (default) it builds from source.
  # useBinary   -> install the prebuilt release tarball (x86_64-linux only)
  # useAppImage -> wrap the release AppImage with appimageTools (x86_64-linux only)
  useBinary ? true,
  useAppImage ? false,
}:

assert lib.assertMsg (
  !(useBinary && useAppImage)
) "misterdownloadmanager: set only one of useBinary / useAppImage";

let
  pname = "misterdownloadmanager";
  version = "0.5.2";

  releaseUrl = "https://github.com/anefzaoui/misterdownloadmanager/releases/download/v${version}";

  # Libraries linked at build time
  linkLibs = [
    dbus
    libxkbcommon
    libGL
    wayland
    libx11
    libxcursor
    libxi
    libxrandr
    libxcb
  ];

  # Libraries dlopen()ed by the GUI toolkit at runtime
  dlopenLibs = [
    libGL
    libxkbcommon
    vulkan-loader
    wayland
    libx11
    libxcb
    libxcursor
    libxi
    libxkbcommon
    libxrandr
    ffmpeg
    yt-dlp
  ];

  # Optional helpers MDM shells out to for video pages
  helperPkgs = [
    yt-dlp
    ffmpeg
  ];
  helperPath = lib.makeBinPath helperPkgs;

  meta = {
    description = "Open-source, clean-room download manager with torrent and video support, written in Rust";
    homepage = "https://misterdownloadmanager.com";
    changelog = "https://github.com/anefzaoui/misterdownloadmanager/releases/tag/v${version}";
    license = lib.licenses.gpl3Plus;
    maintainers = [ ];
    mainProgram = "misterdownloadmanager";
  };

  fromSource = rustPlatform.buildRustPackage (finalAttrs: {
    inherit pname version;

    src = fetchFromGitHub {
      owner = "anefzaoui";
      repo = "misterdownloadmanager";
      tag = "v${finalAttrs.version}";
     #hash = "sha256-2zRfd+lij1b7Zz+ktPkJbhurRDlwTBVqDuIMLZ0+Bec="; #v0.5.0
      hash = "sha256-WRBG1npj6+//0YjWooMmw03ngVRkDx1WyhvwOL2+7sc="; #v0.5.2
    };

   #cargoHash = "sha256-pTg4nXiskJWbIasqEys6fNqI4jXWnuztXCiqEm/s4n8="; #v0.5.0
    cargoHash = "sha256-+l1+VATWsXyAD/JRq8tIfED7lIRsfJK95bWhVR6NSGE="; #v0.5.2

    nativeBuildInputs = [
      pkg-config
      makeWrapper
    ];

    buildInputs = linkLibs;

    # Tests start a local fault-injecting HTTP server and torrent swarms
    doCheck = false;

    postFixup = ''
      for bin in misterdownloadmanager misterdownloadmanager-cli; do
        wrapProgram $out/bin/$bin \
          --prefix PATH : ${helperPath} \
          --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath dlopenLibs}
      done
    '';

    meta = meta // {
      platforms = lib.platforms.linux;
    };
  });

  fromBinary = stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "${pname}-bin";
    inherit version;

    src = fetchurl {
      url = "${releaseUrl}/MisterDownloadManager-${finalAttrs.version}-linux-x86_64.tar.gz";
      hash = "sha256-Myfr1rVWUYbD4Shrv9yF/8lfpoHMKlelGwvAf/QqAJ8=";
    };

    sourceRoot = ".";

    nativeBuildInputs = [
      autoPatchelfHook
      makeWrapper
    ];

    buildInputs = [ stdenv.cc.cc.lib ] ++ linkLibs;

    runtimeDependencies = dlopenLibs;

    dontConfigure = true;
    dontBuild = true;

    installPhase = ''
      runHook preInstall

      cd MisterDownloadManager-${version}-linux-x86_64

      install -Dm755 -t $out/bin \
        misterdownloadmanager \
        misterdownloadmanager-cli \
        misterdownloadmanager-mcp \
        misterdownloadmanager-nmhost

      wrapProgram $out/bin/misterdownloadmanager \
        --prefix PATH : ${helperPath}

      runHook postInstall
    '';

    meta = meta // {
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      platforms = [ "x86_64-linux" ];
    };
  });

  fromAppImage =
    let
      appImagePname = "${pname}-appimage";

      src = fetchurl {
        url = "${releaseUrl}/MisterDownloadManager-${version}-linux-x86_64.AppImage";
        hash = "sha256-cLytlne3VN//0RjOoenwvLS38o+PcL0xKPvBs61qdPQ=";
      };

      appimageContents = appimageTools.extract {
        pname = appImagePname;
        inherit version src;
      };
    in
    appimageTools.wrapType2 {
      pname = appImagePname;
      inherit version src;

      # Libraries the FHS sandbox needs besides the AppImage's own bundle
      extraPkgs = _: dlopenLibs ++ linkLibs ++ helperPkgs;

      # Install the desktop entry and icons shipped inside the AppImage, if any
      extraInstallCommands = ''
        desktop=$(find ${appimageContents} -maxdepth 2 -name '*.desktop' | head -n1)
        if [ -n "$desktop" ]; then
          install -Dm444 "$desktop" $out/share/applications/${pname}.desktop
          substituteInPlace $out/share/applications/${pname}.desktop \
            --replace-warn 'Exec=AppRun' 'Exec=${pname}-appimage'
        fi
        if [ -d ${appimageContents}/usr/share/icons ]; then
          mkdir -p $out/share
          cp -r ${appimageContents}/usr/share/icons $out/share/
        fi
      '';

      meta = meta // {
        mainProgram = "${pname}-appimage";
        sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
        platforms = [ "x86_64-linux" ];
      };
    };
in
if useAppImage then
  fromAppImage
else if useBinary then
  fromBinary
else
  fromSource
