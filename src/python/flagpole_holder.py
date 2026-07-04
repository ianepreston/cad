"""Flag-pole holder — solidpython2 pipeline validation.

Mirrors src/scad/flagpole_holder.scad using solidpython2 (imports as `solid2`)
to prove the Python -> SCAD -> STL path works.

Modeling note (matches the SCAD version): build SOLID blanks, union them, and
only THEN subtract the bores. Subtracting the socket bore before the union
severs the thin wall bridge in OpenSCAD 2021.01's CGAL kernel.

Usage:
    python src/python/flagpole_holder.py build/flagpole_holder_py.scad
"""

import sys

from solid2 import cylinder, rotate, translate

import print_constants as k

# ---- Derived dimensions -------------------------------------------------
BBALL_BORE = k.BBALL_POLE_DIA + k.BBALL_FIT
COLLAR_OD = BBALL_BORE + 2 * k.WALL
COLLAR_OR = COLLAR_OD / 2

FLAG_BORE = k.FLAG_POLE_DIA + k.FLAG_FIT
SOCKET_OD = FLAG_BORE + 2 * k.WALL

SOCKET_TILT = 90 + k.DRAPE_ANGLE
MOUNT_X = COLLAR_OR - k.WALL / 2


def at_socket(obj):
    """Aim a solid outward + downward from the collar wall."""
    return translate([MOUNT_X, 0, k.COLLAR_HEIGHT / 2])(
        rotate([0, SOCKET_TILT, 0])(obj)
    )


def flagpole_holder():
    collar_blank = cylinder(h=k.COLLAR_HEIGHT, d=COLLAR_OD, _fn=k.FN)
    socket_blank = at_socket(cylinder(h=k.SOCKET_LENGTH, d=SOCKET_OD, _fn=k.FN))

    bball_bore = translate([0, 0, -1])(
        cylinder(h=k.COLLAR_HEIGHT + 2, d=BBALL_BORE, _fn=k.FN)
    )
    flag_bore = at_socket(
        translate([0, 0, k.SOCKET_FLOOR])(
            cylinder(h=k.SOCKET_LENGTH, d=FLAG_BORE, _fn=k.FN)
        )
    )

    return (collar_blank + socket_blank) - bball_bore - flag_bore


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else "flagpole_holder_py.scad"
    flagpole_holder().save_as_scad(out)
    print(f"wrote {out}")


if __name__ == "__main__":
    main()
