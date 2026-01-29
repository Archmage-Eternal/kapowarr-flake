Purpose
-------
Package the Kapowarr comic-management application as a Nix flake so it can be added to a personal NixOS configuration and maintained declaratively.

Repository
----------
- Upstream: `https://github.com/Casvt/Kapowarr.git`

High-level goals
----------------
- Produce a `flake.nix` that builds Kapowarr as a user-installable package.
- Provide a `devShell` for development and reproducible builds.
- Supply a runtime wrapper (and optional `.desktop`) to integrate the GUI on NixOS.

Current environment and limitations
----------------------------------
- Host OS: Ubunutu with a multi-user installation of nix
- Limitations: GUI testing inside a dev MV may require an X server or Wayland bridge; building with `nix` on other systems may behave differently than on native NixOS. Some desktop integration tests may need a NixOS VM or a separate Linux machine.

Approach (overview)
-------------------
1. Inspect the Kapowarr repository for its Python packaging method (e.g. `pyproject.toml`, `poetry.lock`, `requirements.txt`).
2. Choose a build strategy: prefer `buildPythonPackage` using the repository's `requirements.txt` (pin versions in the flake), or use `poetry2nix` if a `poetry.lock` appears.
3. Create a minimal `flake.nix` with `packages`, `devShell`, and `apps` outputs.
4. Add a small wrapper that sets necessary environment variables for GUI runtimes and desktop integration (`XDG_DATA_DIRS`, icon paths, etc.).
5. Test the derivation via `nix build` in VM; if GUI tests are required, boot a NixOS VM or use a container that provides an X server.
6. Some dependencies my not be available in nixpkgs. So far bencoding has been identified (get exact package name and version number for the sake of clarity)
	- **RESOLVED**: Created custom `bencoding` package by fetching from GitHub (dust8/bencoding v0.2.6)
	- Package is simple with no dependencies - builds successfully with setuptools
	- Hash: `sha256-5b7pzIa7sRDXOz/9PCDRHuXwPfg8zWCaK9V0Iue3h3E=`

Packaging recommendation
------------------------
- The repository contains a `pyproject.toml`, `requirements.txt` and `requirements-dev.txt`.
- The `pyproject.toml` contains metadata but **no dependency declarations** - all runtime dependencies are in `requirements.txt`
- Used `buildPythonApplication` with `format = "other"` since Kapowarr is a Flask application, not a traditional installable Python package
- Dependencies from requirements.txt mapped to nixpkgs pythonPackages:
  - typing_extensions → typing-extensions
  - requests → requests  
  - beautifulsoup4 → beautifulsoup4
  - flask → flask
  - waitress → waitress
  - cryptography → cryptography
  - bencoding → custom package (see above)
  - aiohttp → aiohttp
  - flask-socketio → flask-socketio
  - websocket-client → websocket-client
- Critical: Must use `wrapProgram` in `postFixup` to set PYTHONPATH for runtime dependencies

Runtime shape and desktop integration
------------------------------------
- `requirements.txt` includes `flask`, `waitress`, `aiohttp` and other web libs; Kapowarr runs a local web server and serves a browser-based UI. Packaging can therefore:
	- Provide a systemd/user service or `.desktop` file that launches the packaged server and opens the user browser to `http://localhost:PORT`.
	- Optionally create a wrapper that sets `XDG_DATA_DIRS` and provides an `xdg-open` call so it behaves like a desktop app on NixOS.

Planned steps (tracked)
-----------------------
- Audit upstream repo for packaging files and dependencies.
- Choose packaging method (poetry2nix vs. buildPythonPackage).
- Scaffold `flake.nix` and `devShell`.
- Implement Python derivation and desktop wrapper.
- Test build on VM and a NixOS VM; document results.

Notes
-----
Keep this file as the single source of truth for packaging decisions, environment notes, and step-by-step instructions for reproducing builds and tests.
