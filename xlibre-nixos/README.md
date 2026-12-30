# xlibre-nixos

XLibre packaging for NixOS, following the structure and conventions of
[nixpkgs](https://github.com/NixOS/nixpkgs).

![XLibre running on NixOS](assets/xlibre-nixos.png)

The project targets NixOS unstable and the XLibre 25.2.4 release. The overlay
replaces the X.Org package attributes consumed by the standard NixOS X server
module. This keeps the normal `services.xserver` interface intact while
allowing a system configuration to use XLibre without a local NixOS module.

## Current package set

The overlay provides the XLibre server and the following drivers:

```text
xlibre-xserver

xf86-video-amdgpu
xf86-video-ati
xf86-video-fbdev
xf86-video-intel
xf86-video-nouveau
xf86-video-qxl
xf86-video-vmware

xf86-input-evdev
xf86-input-libinput
xf86-input-wacom
```

The standard attributes redirected by the overlay are:

```text
xorg-server
xf86-video-amdgpu
xf86-video-ati
xf86-video-fbdev
xf86-video-intel
xf86-video-nouveau
xf86-video-qxl
xf86-video-vmware
xf86-input-libinput
xf86-input-evdev
xf86-input-wacom
```

`modesetting` is built into the XLibre server. It uses the kernel DRM/KMS
driver and Mesa rather than a separate `xf86-video-modesetting` package.
`libinput` is the primary input driver; `evdev` remains available as a
legacy fallback, and `wacom` is provided for tablet/digitizer compatibility.

The package set is intentionally curated instead of including every historical
X.Org video driver. Drivers will be added gradually when they provide useful
coverage, can be built against XLibre, and fit the project's scope.

Compatibility and legacy drivers currently include:

- `xf86-video-ati` for older Radeon hardware;
- `xf86-video-fbdev` as a generic framebuffer fallback;
- `xf86-input-evdev` as a legacy input fallback.

`xf86-input-wacom` is an optional specialized driver, not a replacement for
`libinput`. It provides Wacom-specific X11 features for tablets and pens.

The virtual-machine drivers have specific uses:

- `qxl` for QEMU/KVM guests using QXL/SPICE;
- `vmware` for VMware guests;
- `modesetting` for modern virtual GPUs such as `virtio-gpu`.

## Using the overlay

Import the overlay from `configuration.nix`:

```nix
nixpkgs.overlays = [
  (import /path/to/xlibre-nixos/overlay.nix)
];
```

No local NixOS module is required. Removing the overlay restores the normal
X.Org package set. NixOS generations keep the transition reversible.

## Development

For a pinned development shell, local source builds, GDB, sanitizers, and
isolated upstream regression tests, see [Developing XLibre](docs/development.md).
The development environment is separate from the deployment overlay and does
not change the running system.

## Validation

Validate the system configuration without activating it:

```sh
sudo nixos-rebuild dry-build --show-trace
```

Prepare a new boot generation without changing the current session:

```sh
sudo nixos-rebuild boot --show-trace
```

Individual packages can be built without changing the system:

```sh
nix build --impure --no-link --print-build-logs --expr '
  let
    pkgs = import <nixpkgs> {
      overlays = [ (import ./overlay.nix) ];
    };
  in pkgs.xlibre-xf86-video-intel
'
```

Check the running server and session log with:

```sh
X -version 2>&1 | head
grep -Ei 'XLibre|modesetting|libinput|evdev' \
  ~/.local/state/xorg/Xorg.0.log
```

## Layout

```text
pkgs/by-name/xl/xlibre-xserver/
pkgs/by-name/xl/xlibre-xf86-*/
overlay.nix
shell.nix
docs/development.md
```
