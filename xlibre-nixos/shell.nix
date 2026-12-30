let
  pkgs = import (builtins.fetchTarball {
    url = "https://github.com/NixOS/nixpkgs/archive/e713fda5ec9fad59317d86214b1ee646a11896ea.tar.gz";
    sha256 = "sha256-OKvZpNQnLc24N/vuklyiHDYmFT4ZQRb5b3Rovh1/Hkg=";
  }) { };

  server = pkgs.callPackage ./pkgs/by-name/xl/xlibre-xserver/package.nix { };
  devRoot = toString ./. + "/.dev";
  mesonFlags = builtins.filter (
    flag: !(pkgs.lib.hasPrefix "-Dlog_dir=" flag || pkgs.lib.hasPrefix "-Dxkb_output_dir=" flag)
  ) server.mesonFlags;
in
pkgs.mkShell {
  inputsFrom = [ server ];

  packages = with pkgs; [
    gdb
    valgrind
    (python3.withPackages (ps: [
      ps.pytest
      ps.pytest-timeout
      ps.python-xlib
    ]))
    xdpyinfo
    xrandr
    xvinfo
    xauth
  ];

  # Fortify adds optimization flags that interfere with debug/sanitizer builds.
  hardeningDisable = [
    "fortify"
    "fortify3"
  ];

  shellHook = ''
    export XLIBRE_DEV_ROOT=${pkgs.lib.escapeShellArg devRoot}
    export PYTHONDONTWRITEBYTECODE=1

    # Preserve the package's flags, replacing only development-specific paths.
    XLIBRE_MESON_FLAGS=(
      ${pkgs.lib.escapeShellArgs mesonFlags}
      "-Dlog_dir=$XLIBRE_DEV_ROOT/log"
      "-Dxkb_output_dir=$XLIBRE_DEV_ROOT/xkb"
      --wrap-mode=nodownload
      -Dtests=true
      -Ddocs=false
      -Ddevel-docs=false
      -Ddocs-pdf=false
      -Dlibunwind=true
      -Db_lto=false
      -Dstrip=false
    )

    # Apply these only to test subprocesses, never to the user's desktop.
    XLIBRE_SOFTWARE_GL=(
      LIBGL_ALWAYS_SOFTWARE=1
      GALLIUM_DRIVER=llvmpipe
      LIBGL_DRIVERS_PATH=${pkgs.mesa}/lib/dri
      __EGL_VENDOR_LIBRARY_FILENAMES=${pkgs.mesa}/share/glvnd/egl_vendor.d/50_mesa.json
      __GLX_VENDOR_LIBRARY_NAME=mesa
      LD_LIBRARY_PATH=${pkgs.lib.makeLibraryPath [ pkgs.mesa ]}
    )
  '';
}
