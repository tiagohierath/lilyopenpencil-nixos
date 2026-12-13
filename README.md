# LilyOpenPencil NixOS package

Declarative Nix packaging for the official OpenPencil Linux AppImage, with
Fuzzel/XDG desktop integration.

This repository is intentionally separate from a machine's private NixOS
configuration. It does not contain personal paths, credentials, or system
configuration.

## Use as a flake

```nix
{
  inputs.lilyopenpencil.url = "github:tiagohierath/lilyopenpencil-nixos";

  # In your NixOS module:
  environment.systemPackages = [
    inputs.lilyopenpencil.packages.${pkgs.system}.default
  ];
}
```

The package installs the official OpenPencil desktop launcher and icons, so it
appears in Fuzzel after the next NixOS rebuild. It supports opening `.fig`,
`.pen`, `.sketch`, `.jam`, and `.deck` files through the upstream desktop
metadata.

## Local test

```bash
nix run github:tiagohierath/lilyopenpencil-nixos
```

The package is pinned to the stable OpenPencil release recorded in
[`package.nix`](./package.nix). Update the version, URL, and SRI hash together;
do not track nightly builds for production use.

## Attribution

This package redistributes the OpenPencil AppImage. OpenPencil is an
independent open-source project; this repository is not endorsed by it.
The upstream application is released under the MIT License and carries its
own third-party notices inside the AppImage.

- [OpenPencil](https://openpencil.dev/)
- [OpenPencil releases](https://github.com/open-pencil/open-pencil/releases)
- [MIT License](https://github.com/open-pencil/open-pencil/blob/master/LICENSE)
