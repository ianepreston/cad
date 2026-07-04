// Flag-pole holder — FIRST-CUT validation model.
//
// Purpose: prove the toolchain end-to-end (raw SCAD + BOSL2 -> openscad -> STL).
//
// Geometry:
//   * A collar that drops over a chopped basketball pole (85.7 mm OD).
//   * A blind socket that receives a 30 mm flag pole, coming off the SIDE of
//     the collar at a downward drape angle so the flag hangs.
//
// Modeling note: we build SOLID blanks (collar + socket), union them, and only
// THEN subtract the two bores. Subtracting a bore from the socket *before*
// unioning severs the thin wall bridge in OpenSCAD 2021.01's CGAL kernel and
// produces two disconnected shells. Union-first keeps it a single solid part.
//
// All key dimensions come from the shared constants module.
include <BOSL2/std.scad>
include <constants.scad>

// ---- Derived dimensions -------------------------------------------------
bball_bore = BBALL_POLE_DIA + BBALL_FIT; // inner bore of collar
collar_od = bball_bore + 2 * WALL; // outer diameter of collar
collar_or = collar_od / 2; // collar outer radius

flag_bore = FLAG_POLE_DIA + FLAG_FIT; // inner bore of socket
socket_od = flag_bore + 2 * WALL; // outer diameter of socket

// Socket axis: start from +Z, rotate about Y by (90 + drape) so it points
// outward along +X and DOWN by DRAPE_ANGLE below horizontal.
socket_tilt = 90 + DRAPE_ANGLE;

// Seat the socket base in the middle of the collar wall: enough overlap to
// fuse solidly, while the basketball through-bore (subtracted last) trims any
// material that pokes into the central bore.
mount_x = collar_or - WALL / 2;

// Place a solid at the socket origin, aimed outward + downward.
module at_socket() {
    translate([mount_x, 0, COLLAR_HEIGHT / 2])
        rotate([0, socket_tilt, 0])
            children();
}

module flagpole_holder() {
    difference() {
        // Solid blanks unioned first.
        union() {
            cyl(h = COLLAR_HEIGHT, d = collar_od, anchor = BOTTOM);
            at_socket() cyl(h = SOCKET_LENGTH, d = socket_od, anchor = BOTTOM);
        }
        // Basketball-pole through-bore (also clears socket intrusion).
        down(1) cyl(h = COLLAR_HEIGHT + 2, d = bball_bore, anchor = BOTTOM);
        // Flag-pole blind bore: closed by SOCKET_FLOOR of solid at the base.
        at_socket() up(SOCKET_FLOOR)
            cyl(h = SOCKET_LENGTH, d = flag_bore, anchor = BOTTOM);
    }
}

flagpole_holder();

// Echo the driving figures so a render log documents the spec it was cut to.
echo(str("flag pole dia = ", FLAG_POLE_DIA, " mm (bore ", flag_bore, ")"));
echo(str("basketball pole dia = ", BBALL_POLE_DIA, " mm (bore ", bball_bore, ")"));
echo(str("drape angle = ", DRAPE_ANGLE, " deg below horizontal"));
