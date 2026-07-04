# cad — OpenSCAD 3D-modeling dev environment

A reproducible Nix flake + direnv environment for parametric 3D modeling with
[OpenSCAD](https://openscad.org/), [solidpython2](https://github.com/jeff-dh/SolidPython),
and the [BOSL2](https://github.com/BelfrySCAD/BOSL2) library — set up for FDM
3D-printing workflows.

## Quick start

```sh
direnv allow        # run ONCE — direnv then auto-loads the env on cd
```

That's it. `direnv allow` reads `.envrc` (`use flake`) and drops you into the
dev shell every time you enter the directory. Without direnv you can use the
shell manually:

```sh
nix develop
```

Then list tasks:

```sh
task
```

## What the environment provides

| Tool             | Purpose                                              |
| ---------------- | ---------------------------------------------------- |
| `openscad`       | CLI + GUI OpenSCAD (headless STL rendering)          |
| `python` (solid2)| Python 3 with **solidpython2** (`import solid2`)     |
| BOSL2            | Wired onto `OPENSCADPATH` — `include <BOSL2/std.scad>` just works |
| `admesh`         | STL validation / repair (manifold check)             |
| `openscad-lsp`   | Editor language server for `.scad`                   |
| `go-task` (`task`)| Task runner (see below)                             |
| `alejandra`      | Nix formatter (`nix fmt` / `task fmt`)               |

`OPENSCADPATH` is exported by the dev shell, so both the `openscad` CLI **and**
any generated `.scad` resolve BOSL2 with zero manual setup.

### `task` tasks

| Task            | What it does                                                  |
| --------------- | ------------------------------------------------------------ |
| `task render`   | Render `src/scad/flagpole_holder.scad` → `build/*.stl`       |
| `task render-py`| Render the solidpython2 model: Python → SCAD → STL          |
| `task views`    | Render PNG previews (iso, front, centerline section)          |
| `task check-stl`| Render then validate the STL with `admesh`                   |
| `task preview`  | Open the model in the OpenSCAD GUI                            |
| `task slice`    | Slice the STL if a CLI slicer is present (else prints a note) |
| `task fmt`      | Format `flake.nix` with alejandra                            |
| `task clean`    | Remove `build/`                                              |

## Project layout

```
flake.nix / flake.lock   # the dev environment
.envrc                    # `use flake` (direnv)
Taskfile.yml              # tasks
src/README.md             # print settings (Bambu Studio + PETG, strength-tuned)
src/scad/constants.scad   # shared print + project constants (SCAD)
src/scad/flagpole_holder.scad
src/scad/section_view.scad      # debug slice for `task views`
src/python/print_constants.py   # same constants, mirrored for Python
src/python/flagpole_holder.py   # solidpython2 model
tests/bosl2_smoke.scad    # proves BOSL2 resolves & renders
docs/mechanical-design.md # concise FDM design reference
build/                    # STL / slicer outputs (gitignored)
```

## Tooling decisions

- **solidpython2 packaging: nixpkgs-native.** `python3Packages.solidpython2`
  (2.1.3) is used directly. Its build-time test suite has one BOSL2
  example-diff test that fails on aarch64-darwin, so we disable the package's
  check phase (`doCheck = false`) in the flake — the library itself imports and
  runs fine. No imperative `pip install`; everything resolves inside
  `nix develop`.
- **admesh: built from source.** `admesh` is not in nixpkgs, so the flake builds
  it from the upstream GitHub release (v0.98.5, a small autotools C project)
  declaratively.
- **Slicer: OrcaSlicer omitted on macOS.** OrcaSlicer in nixpkgs is
  **Linux-only** (its `meta.platforms` has no darwin entry), so it is included in
  the dev shell **only on Linux** (`lib.optionals stdenv.isLinux`). It is never
  allowed to break the darwin dev shell. **On macOS, use
  [Bambu Studio](https://bambulab.com/en/download/studio)** (installed
  separately — not nix-packaged). `task slice` detects a CLI slicer if present
  and otherwise prints guidance.

## Known limitations

- **Headless OpenSCAD in the Nix build sandbox segfaults on aarch64-darwin**
  (a Qt/sandbox interaction; it renders fine in the interactive dev shell).
  Because of this, the reproducible STL-render packages and `nix flake check`
  render checks are wired in **only on Linux**. On macOS the render pipeline is
  exercised with `task render` inside `nix develop` (which works), and
  `nix flake check` still runs (it just has no render checks to build there).
- **`solid2` has no `__version__` attribute.** Use
  `importlib.metadata.version("solidpython2")` to read the version; `import
  solid2` itself succeeds.
- OpenSCAD in nixpkgs on darwin is the stable **2021.01** release, so the newer
  `--backend=Manifold` flag is unavailable — the default CGAL backend is used.
  A consequence: subtract bores **after** unioning solids (see the modeling note
  in `flagpole_holder.scad`), or CGAL can split the mesh into disconnected
  shells.

## The model: flag-pole holder

`src/scad/flagpole_holder.scad` is a cap for a sawed-off basketball post
(**85.7 mm** OD): a collar drops over the post, a 45° conical roof bears on the
post rim (and sheds rain), and a blind socket holds a **30 mm** flag pole at
`FLAG_ANGLE` (default 70° above horizontal) so the flag drapes. A full-height
gusset web fuses the socket to the collar for wind loading. All key dimensions
and printed fit clearances are parameterized in `src/scad/constants.scad`.

Print settings (Bambu Studio + PETG, strength-tuned) are documented in
[`src/README.md`](src/README.md).
