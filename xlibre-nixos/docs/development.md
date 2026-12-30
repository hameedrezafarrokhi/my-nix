# Developing XLibre

`shell.nix` pins Nixpkgs and inherits the server package's build dependencies via
`mkShell.inputsFrom`. It adds debugging and test tools without applying the
system deployment overlay. Entering the shell does not build or start a server.

## Build a local checkout

From this repository, enter the shell and choose an existing XLibre checkout:

```sh
nix-shell --pure
src="$(realpath /path/to/xserver)"
build="$XLIBRE_DEV_ROOT/build-debug"
mkdir -p "$XLIBRE_DEV_ROOT"/{log,xkb}

git -C "$src" rev-parse HEAD
git -C "$src" status --short
meson setup "$build" "$src" "${XLIBRE_MESON_FLAGS[@]}" \
  --prefix="$XLIBRE_DEV_ROOT/install-debug" --buildtype=debug
meson compile -C "$build" -j 4
```

All build products and optional installations stay in this repository's ignored
`.dev/` directory. Nothing is installed into the system or source checkout.
Record the source revision, any local diff, Meson configuration, and test logs
with investigation results. A pinned toolchain does not pin a mutable checkout.
Use a fresh build directory when switching toolchains or incompatible revisions.

The shell reuses package Meson flags but replaces log and keyboard-output paths
with writable development paths. Documentation builds and LTO are disabled;
Xorg, Xvfb, Xephyr, Xnest, and upstream tests remain enabled. Fortify is disabled
only in this development shell to avoid injected optimization flags.

## Run upstream regression tests

```sh
meson test -C "$build" --list
env -u DISPLAY -u XAUTHORITY -u WAYLAND_DISPLAY -u PYTEST_ADDOPTS \
  "${XLIBRE_SOFTWARE_GL[@]}" \
  meson test -C "$build" -j 1 --print-errorlogs
```

The Meson tests use absolute paths to the XLibre servers in the build directory.
They start disposable Xvfb instances, including for nested Xephyr tests, using
`-displayfd`. The deployment overlay's packaged Xorg Xvfb is not the test server.
Inspect `meson-logs/testlog.txt` and `meson-info/intro-tests.json` to verify paths
and distinguish passes, failures, and skips. `unit` and `--suite pyxtest` select
smaller runs. Serial execution limits resource use and display-allocation races.

For a direct pytest run, always supply the local server explicitly:

```sh
env -u DISPLAY -u XAUTHORITY -u WAYLAND_DISPLAY -u PYTEST_ADDOPTS \
  "${XLIBRE_SOFTWARE_GL[@]}" \
  pytest "$src/test/pyxtest" --server-type=xvfb \
    --server-path="$build/hw/vfb/Xvfb" \
    -o "cache_dir=$build/pytest-cache" -v
```

Do not pass `--display` to these regression tests or point them at a desktop
session. Do not run the tests as root. Software Mesa paths are supplied from the
pinned environment, not the system graphics configuration. This is functional
session isolation, not a security sandbox.

## Debugging and sanitizers

GDB can launch a child process without changing system ptrace settings:

```sh
gdb --args "$build/test/tests"
```

Use a separate directory for ASan and UBSan:

```sh
san="$XLIBRE_DEV_ROOT/build-sanitize"
meson setup "$san" "$src" "${XLIBRE_MESON_FLAGS[@]}" \
  --prefix="$XLIBRE_DEV_ROOT/install-sanitize" --buildtype=debug \
  -Db_sanitize=address,undefined -Db_lundef=false \
  -Dc_args=-fno-omit-frame-pointer
meson compile -C "$san" -j 4
env -u DISPLAY -u XAUTHORITY -u WAYLAND_DISPLAY -u PYTEST_ADDOPTS \
  "${XLIBRE_SOFTWARE_GL[@]}" \
  UBSAN_OPTIONS=halt_on_error=1:print_stacktrace=1 \
  meson test -C "$san" -j 1 --print-errorlogs
```

Meson automatically enables upstream pyxtest's ASan handling. Direct pytest
runs against this build must also set `XSERVER_ASAN=1`. Do not combine ASan and
Valgrind; use the debug build for Valgrind investigations.

Upstream pyxtest disables ASan leak detection and does not fail on every Valgrind
leak category. For leak investigations, run a focused reproducer directly with
`ASAN_OPTIONS=detect_leaks=1`, or use Valgrind with explicit leak reporting and
error policy. A green regression run is not proof of leak freedom.

## Coverage and limitations

The minimal environment supports unit, XCB regression, display-information, and
pytest protocol tests, plus available nested-server tests. Some tests require
specific extensions or sanitizer instrumentation and legitimately skip.

Extended Piglit/XTS and Go XTS suites require separately pinned external test
trees and their dependencies (`XTEST_DIR`, `PIGLIT_DIR`, `GOXPROTO_DIR`). They skip
when those trees are absent. `rendercheck` is not packaged in the pinned Nixpkgs
revision; its optional tests are not registered. This environment does not claim
full upstream CI coverage. Missing prerequisites and absent tests are not passes.

Xvfb and software rendering cannot validate physical DPMS, KMS, scanout, GPU
power use, connector modes, or reverse PRIME. Hardware testing needs a separate
controlled session and recovery plan. Do not start the hardware Xorg binary,
change display-manager configuration, or deploy the development build as part
of this workflow.
