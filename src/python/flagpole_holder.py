"""Flag-pole holder — solidpython2 pipeline.

Mirrors src/scad/flagpole_holder.scad using solidpython2 (imports as `solid2`)
to prove the Python -> SCAD -> STL path works. See the SCAD file for the full
design rationale (conical roof, gusset web, socket standoff, drain).

Modeling note (matches the SCAD version): build SOLID blanks, union them, and
only THEN subtract the bores. Subtracting the socket bore before the union
severs the thin wall bridge in OpenSCAD 2021.01's CGAL kernel.

Usage:
    python src/python/flagpole_holder.py build/flagpole_holder_py.scad
"""

import sys

from solid2 import cube, cylinder, hull, rotate, translate

import print_constants as k

# ---- Derived dimensions -------------------------------------------------
BBALL_BORE = k.BBALL_POLE_DIA + k.BBALL_FIT
COLLAR_OD = BBALL_BORE + 2 * k.WALL
COLLAR_OR = COLLAR_OD / 2

FLAG_BORE = k.FLAG_POLE_DIA + k.FLAG_FIT
SOCKET_OD = FLAG_BORE + 2 * k.WALL

SOCKET_TILT = 90 - k.FLAG_ANGLE  # lean from vertical, still points upward

ROOF_H = BBALL_BORE / 2  # interior 45-degree cone height
ROOF_APEX = ROOF_H + k.ROOF_TOP

SPINE_X = COLLAR_OR - k.WALL / 2
SOCKET_X = COLLAR_OR + k.SOCKET_STANDOFF


def at_socket(obj):
    """Aim a solid outward + upward from the socket base point."""
    return translate([SOCKET_X, 0, 0])(rotate([0, SOCKET_TILT, 0])(obj))


def flagpole_holder():
    collar = cylinder(h=k.COLLAR_HEIGHT, d=COLLAR_OD, _fn=k.FN)
    roof = translate([0, 0, k.COLLAR_HEIGHT])(
        cylinder(h=ROOF_APEX, d1=COLLAR_OD, d2=0.2, _fn=k.FN)
    )
    # Socket fused to a full-height collar boss by a gusset web.
    web = hull()(
        translate([SPINE_X, 0, 0])(
            cylinder(h=k.COLLAR_HEIGHT, d=SOCKET_OD, _fn=k.FN)
        ),
        at_socket(cylinder(h=k.SOCKET_LENGTH, d=SOCKET_OD, _fn=k.FN)),
    )

    bball_bore = translate([0, 0, -1])(
        cylinder(h=k.COLLAR_HEIGHT + 1.01, d=BBALL_BORE, _fn=k.FN)
    )
    roof_void = translate([0, 0, k.COLLAR_HEIGHT])(
        cylinder(h=ROOF_H, d1=BBALL_BORE, d2=0.2, _fn=k.FN)
    )
    entry_flare = translate([0, 0, -0.01])(
        cylinder(h=2, d1=BBALL_BORE + 3, d2=BBALL_BORE, _fn=k.FN)
    )
    flag_bore = at_socket(
        translate([0, 0, k.SOCKET_FLOOR])(
            cylinder(h=k.SOCKET_LENGTH, d=FLAG_BORE, _fn=k.FN)
        )
    )
    drain = at_socket(
        translate([0, 0, -30])(
            cylinder(h=30 + k.SOCKET_FLOOR + 2, d=k.DRAIN_DIA, _fn=k.FN)
        )
    )
    # The tilted socket base and web hull dip under z=0; trim the bottom flat.
    bed_trim = translate([-300, -300, -100])(cube([600, 600, 100]))

    blank = collar + roof + web
    return blank - bball_bore - roof_void - entry_flare - flag_bore - drain - bed_trim


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else "flagpole_holder_py.scad"
    flagpole_holder().save_as_scad(out)
    print(f"wrote {out}")


if __name__ == "__main__":
    main()
