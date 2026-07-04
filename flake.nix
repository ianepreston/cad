{
  description = "OpenSCAD 3D-modeling dev environment (openscad + solidpython2 + BOSL2)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = {
    self,
    nixpkgs,
    flake-utils,
  }:
    flake-utils.lib.eachDefaultSystem (system: let
      pkgs = import nixpkgs {inherit system;};
      lib = pkgs.lib;

      # ---------------------------------------------------------------------
      # BOSL2 library (github:BelfrySCAD/BOSL2).
      # OpenSCAD resolves `include <BOSL2/std.scad>` by searching OPENSCADPATH
      # for a directory named `BOSL2`. fetchFromGitHub gives us the repo with
      # std.scad at the *root*, so we wrap it in a dir that contains a `BOSL2/`
      # subdirectory and put THAT dir on OPENSCADPATH.
      # ---------------------------------------------------------------------
      bosl2Src = pkgs.fetchFromGitHub {
        owner = "BelfrySCAD";
        repo = "BOSL2";
        rev = "fbcdfdd511b6abfde93c43c8f85c2bd24ee7a02d";
        sha256 = "0cgny4rnjds6p3r54w5027wx22979wypqdqzzmhlh9hi6d7qghfw";
      };

      bosl2Path = pkgs.runCommand "bosl2-openscad-path" {} ''
        mkdir -p "$out"
        ln -s ${bosl2Src} "$out/BOSL2"
      '';

      # ---------------------------------------------------------------------
      # admesh (STL validation / repair). Not packaged in nixpkgs, so we build
      # it from source. Simple autotools C project.
      # ---------------------------------------------------------------------
      admesh = pkgs.stdenv.mkDerivation {
        pname = "admesh";
        version = "0.98.5";
        src = pkgs.fetchFromGitHub {
          owner = "admesh";
          repo = "admesh";
          rev = "70ca24a9b4e6d8aa05e8572e768110dad9b4d47b";
          sha256 = "0lqa7w5yvpk0mmnd1wh7gh67w0nj7j3la251s9sq6xja39zgjnyf";
        };
        nativeBuildInputs = [pkgs.autoreconfHook];
        # The Makefile regenerates ChangeLog (via ./fortag.sh, a /bin/bash
        # script) and AUTHORS (via `git log`) at build time. Neither git nor
        # /bin/bash exist in the Nix sandbox, so pre-create both files: their
        # Makefile rules have no prerequisites, so an existing file is treated
        # as up to date and never regenerated.
        postPatch = ''
          touch ChangeLog AUTHORS
        '';
        meta = with lib; {
          description = "Tool for processing triangulated solid meshes (STL)";
          homepage = "https://github.com/admesh/admesh";
          license = licenses.gpl2Plus;
          mainProgram = "admesh";
          platforms = platforms.unix;
        };
      };

      # ---------------------------------------------------------------------
      # Python with solidpython2 (nixpkgs-native). The package's build-time
      # test suite has a BOSL2 example-diff test that fails on aarch64-darwin,
      # so we disable checks — the library itself imports and runs fine.
      # ---------------------------------------------------------------------
      solidpython2 =
        pkgs.python3Packages.solidpython2.overridePythonAttrs (_: {doCheck = false;});
      pythonEnv = pkgs.python3.withPackages (_: [solidpython2]);

      # Slicer: OrcaSlicer is Linux-only in nixpkgs (no darwin platform).
      # Degrade gracefully — only include it where it actually builds.
      slicerPkgs = lib.optionals pkgs.stdenv.isLinux [pkgs.orca-slicer];

      devTools =
        [
          pkgs.openscad
          pythonEnv
          admesh
          pkgs.openscad-lsp
          pkgs.go-task
          pkgs.alejandra
        ]
        ++ slicerPkgs;

      # Reproducible headless render helper. NOTE: OpenSCAD 2021.01 segfaults
      # when run inside the Nix build sandbox on aarch64-darwin (a Qt/sandbox
      # limitation) even though it renders fine in the dev shell. So these
      # render derivations are only wired into packages/checks on Linux; on
      # darwin the toolchain is exercised via `task render` in the dev shell.
      renderStl = name: scad:
        pkgs.runCommand name {
          nativeBuildInputs = [pkgs.openscad];
          OPENSCADPATH = bosl2Path;
          QT_QPA_PLATFORM = "offscreen";
        } ''
          export HOME="$TMPDIR"
          openscad -o "$out" ${scad}
          test -s "$out"
        '';

      flagpoleHolder = renderStl "flagpole-holder.stl" ./src/scad/flagpole_holder.scad;
      bosl2Smoke = renderStl "bosl2-smoke.stl" ./tests/bosl2_smoke.scad;

      renderOutputs = lib.optionalAttrs pkgs.stdenv.isLinux {
        default = flagpoleHolder;
        flagpole-holder = flagpoleHolder;
        bosl2-smoke = bosl2Smoke;
      };
    in {
      packages = {inherit admesh;} // renderOutputs;

      checks = lib.optionalAttrs pkgs.stdenv.isLinux {
        inherit flagpoleHolder bosl2Smoke;
      };

      formatter = pkgs.alejandra;

      devShells.default = pkgs.mkShell {
        packages = devTools;
        # Wire BOSL2 onto OPENSCADPATH so both the openscad CLI and any
        # generated .scad resolve `include <BOSL2/std.scad>` with zero setup.
        OPENSCADPATH = bosl2Path;
        shellHook = ''
          echo "OpenSCAD dev env ready."
          echo "  openscad     : $(openscad --version 2>&1 | head -1)"
          echo "  python/solid2: $(python -c 'import solid2, importlib.metadata as m; print(m.version("solidpython2"))' 2>/dev/null)"
          echo "  BOSL2 path   : $OPENSCADPATH"
          ${lib.optionalString (!pkgs.stdenv.isLinux) ''
            echo "  slicer       : OrcaSlicer unavailable on darwin — use Bambu Studio (see README)."
          ''}
          echo "Run 'task' to list tasks."
        '';
      };
    });
}
