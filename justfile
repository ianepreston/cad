# Flag-pole holder / OpenSCAD project tasks.
# Run inside `nix develop` (direnv loads it automatically). OPENSCADPATH is
# exported by the dev shell so BOSL2 resolves everywhere.

build_dir := "build"
scad_model := "src/scad/flagpole_holder.scad"
stl := build_dir / "flagpole_holder.stl"
py_scad := build_dir / "flagpole_holder_py.scad"
py_stl := build_dir / "flagpole_holder_py.stl"

# List available tasks
default:
    @just --list

# Render the SCAD model to an STL (headless)
render:
    mkdir -p {{build_dir}}
    openscad -o {{stl}} {{scad_model}}
    @echo "Rendered {{stl}}"

# Render the solidpython2 model: Python -> SCAD -> STL
render-py:
    mkdir -p {{build_dir}}
    PYTHONPATH=src/python python src/python/flagpole_holder.py {{py_scad}}
    openscad -o {{py_stl}} {{py_scad}}
    @echo "Rendered {{py_stl}}"

# Validate an STL is manifold / error-free with admesh (renders first)
check-stl: render
    admesh {{stl}}

# Open the model in the OpenSCAD GUI for preview
preview:
    openscad {{scad_model}}

# Slice an STL to gcode/3mf if a slicer is available, else explain
slice: render
    #!/usr/bin/env bash
    set -euo pipefail
    mkdir -p {{build_dir}}
    if command -v orca-slicer >/dev/null 2>&1; then
        orca-slicer --slice 0 --export-3mf {{build_dir}}/flagpole_holder.3mf {{stl}}
        echo "Sliced with OrcaSlicer -> {{build_dir}}/flagpole_holder.3mf"
    elif command -v prusa-slicer >/dev/null 2>&1; then
        prusa-slicer --export-gcode -o {{build_dir}}/flagpole_holder.gcode {{stl}}
        echo "Sliced with PrusaSlicer -> {{build_dir}}/flagpole_holder.gcode"
    else
        echo "No CLI slicer on PATH (OrcaSlicer is Linux-only in nixpkgs)."
        echo "On macOS, open {{stl}} in Bambu Studio (installed separately)."
    fi

# Format the Nix flake
fmt:
    alejandra flake.nix

# Remove build artifacts
clean:
    rm -rf {{build_dir}}
