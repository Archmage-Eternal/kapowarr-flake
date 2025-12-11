# Kapowarr Nix Flake

This repository provides a minimal `flake.nix` to build Kapowarr for personal use. It is a scaffold to iterate on a proper `buildPythonPackage` derivation and desktop integration.

Usage
-----

- Enter development shell:

```pwsh
nix develop
```

- Build the package:

```pwsh
nix build .#kapowarr
```

Desktop template
----------------
See `kapowarr.desktop.template` for a starter `.desktop` file you can adapt and place in `~/.local/share/applications/`.
