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
- Document WSL2 and NixOS testing steps, and record any gotchas.

Current environment and limitations
----------------------------------
- Host OS: Windows with an Ubuntu WSL2 instance (nix installed inside WSL2).
- Limitations: GUI testing inside WSL2 may require an X server or Wayland bridge; building with `nix` in WSL can behave differently than on native NixOS. Some desktop integration tests may need a NixOS VM or a separate Linux machine.

Approach (overview)
-------------------
1. Inspect the Kapowarr repository for its Python packaging method (e.g. `pyproject.toml`, `poetry.lock`, `requirements.txt`).
2. Choose a build strategy: prefer `buildPythonPackage` using the repository's `requirements.txt` (pin versions in the flake), or use `poetry2nix` if a `poetry.lock` appears.
3. Create a minimal `flake.nix` with `packages`, `devShell`, and `apps` outputs.
4. Add a small wrapper that sets necessary environment variables for GUI runtimes and desktop integration (`XDG_DATA_DIRS`, icon paths, etc.).
5. Test the derivation via `nix build` in WSL2; if GUI tests are required, boot a NixOS VM or use a container that provides an X server.

Packaging recommendation
------------------------
- The repository currently contains a `pyproject.toml` and a `requirements.txt` but no `poetry.lock` file. Use `buildPythonPackage` / `python3Packages.buildPythonApplication` and convert `requirements.txt` into pinned inputs (or vendor a `requirements.lock`) inside the flake.
- If the project later adopts Poetry with a `poetry.lock`, `poetry2nix` becomes a better option.

Runtime shape and desktop integration
------------------------------------
- `requirements.txt` includes `flask`, `waitress`, `aiohttp` and other web libs; Kapowarr runs a local web server and serves a browser-based UI. Packaging can therefore:
	- Provide a systemd/user service or `.desktop` file that launches the packaged server and opens the user browser to `http://localhost:PORT`.
	- Optionally create a wrapper that sets `XDG_DATA_DIRS` and provides an `xdg-open` call so it behaves like a desktop app on NixOS.

Practical WSL2 tips
--------------------
- Install and run an X server on Windows (e.g. `VcXsrv` or `X410`) or use `wslg` if available.
- Export `DISPLAY` and ensure networking allows the WSL2 instance to connect to the X server.
- Some `nix` operations are slow in WSL; prefer a NixOS VM for final runtime validation if build/test performance becomes a blocker.

Planned steps (tracked)
-----------------------
- Audit upstream repo for packaging files and dependencies.
- Choose packaging method (poetry2nix vs. buildPythonPackage).
- Scaffold `flake.nix` and `devShell`.
- Implement Python derivation and desktop wrapper.
- Test build in WSL2 and a NixOS VM; document results.

Next action
-----------
I'll start by auditing the upstream Kapowarr repository to determine the correct packaging method and dependency list. Findings and any necessary changes will be recorded here.

Notes
-----
Keep this file as the single source of truth for packaging decisions, environment notes, and step-by-step instructions for reproducing builds and tests.
