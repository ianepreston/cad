# FDM 3D-Print Design Reference

Practical rules of thumb for designing parts to be printed on a fused-deposition
(FDM) printer. Numbers assume a 0.4 mm nozzle and PLA/PETG unless noted; tune for
your material and printer.

## Wall thickness vs. perimeters

- Walls should be an **integer multiple of the extrusion width** so the slicer
  fills them with whole perimeters and leaves no thin gap fill. With a 0.4 mm
  nozzle, extrusion width ≈ 0.4–0.45 mm.
- **Minimum structural wall = 3–4 perimeters** ≈ **1.2–1.6 mm**. Below that a
  wall is basically two skins with no core and splits easily.
- Load-bearing walls: **4+ perimeters (≥ 1.6 mm)**. Perimeters carry far more
  load per gram than infill — add walls before adding infill for strength.
- The shared constants use `WALL = 3.2 mm` (≈ 8 perimeters) for the flag-pole
  holder because it is a structural clamp.

## Clearances / tolerances for fits

FDM prints come out slightly oversized (elephant's foot, over-extrusion, hole
shrinkage). Design nominal, then add a **diametral** allowance:

| Fit type            | Diametral allowance | Use for                                    |
| ------------------- | ------------------- | ------------------------------------------ |
| Press / interference| 0.0–0.15 mm         | Parts meant to be forced together, stay put|
| Clearance / slip    | 0.3–0.5 mm          | Slides together by hand, minimal slop      |
| Loose / drop-on     | 0.6–0.9 mm          | Easy assembly, over painted/rough poles    |
| Threaded (printed)  | 0.4–0.6 mm on major | Printed threads need extra room to engage  |

- Holes print **undersized** — a 30 mm hole often measures ~29.6 mm. Always test
  a coupon before committing to a press fit.
- Prefer a slip/loose fit + a fastener or clamp slot over a printed press fit for
  anything that must hold a real load. The flag-pole holder uses a **slip fit**
  for the flag pole and a **loose fit** for the (possibly painted) mount pole.

## Infill density vs. load

- Infill mostly resists **crushing and shear between the walls**, and stiffens
  large flat faces. It is a poor substitute for perimeters in tension/bending.
- Rough guide: **15–20 %** general parts, **30–50 %** functional/moderate load,
  **60–100 %** high load or small solid features. Gyroid/cubic infill is
  near-isotropic; rectilinear is directional.
- Doubling infill rarely doubles strength; adding perimeters usually wins for the
  same added mass.

## Layer-orientation anisotropy (weakest in Z)

- FDM parts are **weakest along the layer lines** — i.e. in the **Z (build)
  direction**, where load must be carried by inter-layer adhesion rather than
  continuous extruded filament. Expect **~30–50 % of the in-plane strength**
  across layers.
- **Orient the part so tensile/bending loads run within a layer (X-Y), not across
  layers.** A bracket loaded in bending should have its long axis lying in the
  bed plane so the stressed fibers are continuous.
- Bolt bosses, hooks, and cantilevers snap at the layer line where they meet the
  body — add fillets there and orient so the peel/tension is in-plane.

## Where to put material for bending / clamping loads

- **Bending:** stiffness scales with thickness cubed. Add depth in the bending
  direction (ribs, a taller cross-section) rather than bulk. A thin deep rib beats
  a thick flat plate of the same mass.
- **Fillets at every load-bearing junction** to spread stress and avoid a sharp
  inside corner that starts a crack (and a layer-line notch).
- **Clamping:** put material where the clamp squeezes — a full collar or a wide
  saddle (≥ 120° wrap) distributes grip; a thin C-clip concentrates stress at the
  opening. Reinforce bolt lugs and keep the split away from peak stress.
- Avoid long unsupported spans and steep overhangs (> 45–50° from vertical) on
  structural features — support scars are weak points.

## Quick checklist

- Walls a whole number of perimeters, ≥ 1.6 mm if structural.
- Pick a fit from the table; verify holes with a printed coupon.
- Orient so the main load is in-plane (X-Y), never peeling layers apart.
- Fillet load-bearing junctions; add ribs before bulk for bending.
- Validate the mesh is manifold (`admesh` / `task check-stl`) before slicing.
