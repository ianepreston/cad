# Printing the flag-pole holder — Bambu Studio + PETG, tuned for strength

The part is an outdoor structural bracket: wind on the flag puts sustained
bending on the socket and web. These settings trade print time for strength.
Rationale for the numbers lives in [`../docs/mechanical-design.md`](../docs/mechanical-design.md)
— the short version is **perimeters carry the load, infill mostly resists
crush, and the layer (Z) direction is the weakest**, so we maximize solid
walls and inter-layer adhesion.

## Orientation and plate

- Print **as modeled, base down** (flat collar rim on the bed). Every overhang
  is ≤ 45°, so **no supports** — support scars would be weak points on the web.
- **Textured PEI plate** for PETG. Do not print PETG on smooth PEI without a
  release agent (glue stick) — it bonds so well it can tear the sheet.
- Add a **brim: outer only, 5 mm** — the part is ~108 mm tall with a flag
  lever-arm in service; cheap insurance against tipping mid-print.

## Filament

- **Dry the PETG first** (Bambu/Sunlu dryer or 65 °C oven, 4–6 h). Wet PETG is
  the #1 cause of weak, brittle layer bonds — drying matters more than any
  slicer setting below.
- Start from the **Generic PETG** (or Bambu PETG HF) filament profile.
  Nozzle **255 °C** (upper half of the range — hotter = better layer weld),
  bed **70–80 °C**.

## Process settings (start from *0.20mm Standard @BBL* for a 0.4 nozzle)

| Setting                          | Value              | Why |
| -------------------------------- | ------------------ | --- |
| Layer height                     | 0.20 mm            | Good weld area per pass; no strength win from going finer |
| **Wall loops**                   | **8**              | The 3.2 mm design walls become 100 % solid perimeters (8 × 0.42 mm ≈ 3.4 mm) — no sparse core anywhere in the collar or socket walls |
| Sparse infill density            | **40 %**           | Stiffens the web and roof cone against crush/shear |
| Sparse infill pattern            | **Gyroid**         | Near-isotropic — the wind load direction is unknown |
| Top shell layers                 | 5                  | Solid roof cone skin |
| Bottom shell layers              | 4                  | Solid bearing face on the post rim side |
| **Seam position**                | **Random**         | An aligned seam is a vertical weak line — exactly what wind bending would find on the socket. (Scarf joint seam is fine too on newer Bambu Studio) |
| Outer wall speed                 | ≤ 60 mm/s          | PETG welds better slow; outer walls are the most stressed fibers |
| Inner wall / infill speed        | ≤ 120 mm/s         | Same reason, slightly relaxed |
| **Part cooling fan**             | **max 40 %**       | Less cooling = stronger layer bonds. The cone's 45° overhang tolerates low fan in PETG |
| Aux (side) fan                   | **Off**            | PETG doesn't want it; it quenches the weld |
| Supports                         | Off                | Not needed by design |

## After printing

- Test-fit both poles before install: the post bore is cut **+0.8 mm** loose
  (painted steel), the flag socket **+0.4 mm** slip. If your flag pole binds,
  holes print slightly undersized — a light sand or drill-brush pass fixes it;
  re-cut clearances in `scad/constants.scad` only if it's way off.
- PETG handles sun and rain well; expect some color fade, not embrittlement.
- Water drains from the blind socket through the 4 mm hole in its floor —
  check it's clear of stringing before mounting.
