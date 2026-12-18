# darkline-flake

Nix flake for [Darkline](https://github.com/anomalyco/darkline).

It packages the prebuilt Linux release (`.deb`) from Anomaly's release service - nothing is built from source.

## Use

```sh
nix run github:patrykmil/darkline-flake            # runs the darkline CLI
nix profile install github:patrykmil/darkline-flake  # installs the app + CLI
```

As an input in another flake:

```nix
inputs.darkline.url = "github:patrykmil/darkline-flake";
# ...
environment.systemPackages = [ inputs.darkline.packages.${pkgs.system}.default ];
```

Or add `inputs.darkline.overlays.default` to `nixpkgs.overlays` and use `pkgs.darkline`.

## Update

The release is pinned in `sources.nix`. Bump it to the newest dev build with:

```sh
./update.sh
```

`.github/workflows/update.yml` does this daily and pushes the change.

## Platforms

`x86_64-linux` and `aarch64-linux`.