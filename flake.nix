{
  description = "Nix flake to build Kapowarr";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system: let
      pkgs = import nixpkgs { inherit system; };
        pythonPkgs = pkgs.python313Packages;
      python = pkgs.python313;
      
      # Package bencoding since it's not in nixpkgs
      bencoding = pythonPkgs.buildPythonPackage rec {
        pname = "bencoding";
        version = "0.2.6";
        format = "setuptools";
        
        src = pkgs.fetchFromGitHub {
          owner = "dust8";
          repo = "bencoding";
          rev = "6877fa64dc513c2a10aad1cc1a957050f708a62c";
          sha256 = "sha256-faB4c++MfWXjj3pxMLqe/mwD+ry6/3EpZl1wZE4vyDI=";
        };
        
        # No dependencies needed
        propagatedBuildInputs = [ ];
        nativeBuildInputs = with pythonPkgs; [ setuptools ];
        
        # Package has tests
        doCheck = false; # Skip tests for now
        
        meta = with pkgs.lib; {
          description = "Bencoding implementation for Python 3";
          homepage = "https://github.com/dust8/bencoding";
          license = licenses.mit;
          platforms = platforms.unix;
        };
      };
    in {
      # Use Nix Python packaging to express dependencies via pythonPackages where possible.

      packages.kapowarr = pythonPkgs.buildPythonApplication rec {
        pname = "kapowarr";
        version = "1.2.0";
        format = "other";  # Not a standard Python package

        src = pkgs.fetchFromGitHub {
          owner = "Casvt";
          repo = "Kapowarr";
          rev = "V${version}";
          sha256 = "sha256-iK9rPo079ikbDloN4y37TMqD01Rzvg1P20HUtmIpzxw=";
        };
        
        dontBuild = true;
        dontConfigure = true;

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
          bencoding  # Custom package defined above
        ];

        installPhase = ''
          runHook preInstall
          
          mkdir -p $out/share/kapowarr
          cp -r backend frontend Kapowarr.py $out/share/kapowarr/
          
          mkdir -p $out/bin
          cat > $out/bin/.kapowarr-unwrapped <<EOF
#!/bin/sh
# Set up data directory for Kapowarr
KAPOWARR_DATA_DIR="\''${XDG_DATA_HOME:-\$HOME/.local/share}/kapowarr"
mkdir -p "\$KAPOWARR_DATA_DIR"

# Change to the application directory
cd $out/share/kapowarr

# Set environment variable to enable full argument parsing
export KAPOWARR_RUN_MAIN=1

# Run Kapowarr with data and log directories
exec ${python.interpreter} Kapowarr.py \\
  --DatabaseFolder "\$KAPOWARR_DATA_DIR" \\
  --LogFolder "\$KAPOWARR_DATA_DIR" \\
  "\$@"
EOF
          chmod +x $out/bin/.kapowarr-unwrapped
          
          runHook postInstall
        '';
        
        # Let buildPythonApplication automatically wrap with PYTHONPATH
        postFixup = ''
          wrapProgram $out/bin/.kapowarr-unwrapped --prefix PYTHONPATH : "$PYTHONPATH"
          mv $out/bin/.kapowarr-unwrapped $out/bin/kapowarr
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
