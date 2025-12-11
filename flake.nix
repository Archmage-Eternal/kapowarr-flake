{
  description = "Nix flake to build Kapowarr";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-23.11";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system: let
      pkgs = import nixpkgs { inherit system; };
        pythonPkgs = pkgs.python313Packages;
      python = pkgs.python313;
    in {
      # Use Nix Python packaging to express dependencies via pythonPackages where possible.

      packages.kapowarr = pythonPkgs.buildPythonApplication rec {
        pname = "kapowarr";
        version = "1.2.0";

        src = ./.;

        # Map requirements from requirements.txt to pythonPackages attributes (best-effort).
        propagatedBuildInputs = with pythonPkgs; [
          typing-extensions
          requests
          beautifulsoup4
          flask
          waitress
          cryptography
          aiohttp
          flask-socketio
          websocket-client
        ];

        # Keep a small install hook to ensure the Kapowarr entrypoint is available
        postInstall = ''
          mkdir -p $out/bin
          # If bencoding isn't available in nixpkgs, install it from PyPI into the output
          ${pkgs.python313.interpreter} -m pip install --no-deps --target="$out/lib/python${pythonPkgs.python.sitePackagesSuffix}" bencoding==0.2 || true

          cat > $out/bin/kapowarr <<EOF
#!/bin/sh
          exec ${pkgs.python313.interpreter} "$out/lib/python${pythonPkgs.python.sitePackagesSuffix}/Kapowarr.py" "$@"
EOF
          chmod +x $out/bin/kapowarr
        '';

        meta = with pkgs.lib; {
          description = "Kapowarr comic library manager (packaged by personal flake)";
          license = licenses.mit;
          platforms = platforms.unix;
        };
      };

      devShell = pkgs.mkShell {
        buildInputs = [ python pythonPkgs.pip pkgs.git pkgs.vim ];
      };

      apps = {
        kapowarr = {
          type = "app";
          program = [ "${self.packages.${system}.kapowarr}/bin/kapowarr" ];
        };
      };
    });
}
