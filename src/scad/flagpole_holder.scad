// Flag-pole holder — a cap for a sawed-off basketball post.
//
// Geometry (printed base-down, no supports; all overhangs <= 45 deg):
//   * COLLAR — tube that drops over the steel post (85.7 mm OD, loose fit).
//   * ROOF   — 45-degree cone closing the top. It bears on the post rim so
//     the cap cannot slide down, prints support-free (a flat cap would need
//     support across the 86 mm bore), and sheds rain outdoors.
//   * SOCKET — blind tube for the 30 mm flag pole, tilted FLAG_ANGLE above
//     horizontal so the flag drapes. A drain hole through the floor keeps
//     the blind bore from collecting rainwater.
//   * WEB    — convex hull between the socket and a full-height boss
//     embedded in the collar wall. Wind load on the flag transfers into the
//     collar over its whole height instead of shearing the socket off.
//
// The socket axis is stood off SOCKET_STANDOFF outside the collar OD so the
// flag bore stays clear of the post bore — the pole cannot poke through into
// the space the steel post occupies.
//
// Modeling note: we build SOLID blanks (collar + roof + web), union them, and
// only THEN subtract the bores. Subtracting a bore from the socket *before*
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

// Socket axis: rotate about Y from +Z by (90 - FLAG_ANGLE), so the socket
// leans outward along +X but still points up at FLAG_ANGLE above horizontal.
socket_tilt = 90 - FLAG_ANGLE;

// Roof: interior cone rises at 45 deg from the bore rim (support-free
// ceiling); exterior cone apexes ROOF_TOP higher for material thickness.
roof_h = bball_bore / 2;
roof_apex = roof_h + ROOF_TOP;

// Web anchors: a vertical boss buried half a wall into the collar, and the
// socket base stood off outside the collar OD.
spine_x = collar_or - WALL / 2;
socket_x = collar_or + SOCKET_STANDOFF;

// Place a solid at the socket base, aimed outward + upward.
module at_socket() {
    translate([socket_x, 0, 0])
        rotate([0, socket_tilt, 0])
            children();
}

module flagpole_holder() {
    difference() {
        // Solid blanks unioned first.
        union() {
            // Collar + conical roof.
            cyl(h = COLLAR_HEIGHT, d = collar_od, anchor = BOTTOM);
            up(COLLAR_HEIGHT)
                cyl(h = roof_apex, d1 = collar_od, d2 = 0.2, anchor = BOTTOM);
            // Socket fused to a full-height collar boss by a gusset web.
            hull() {
                translate([spine_x, 0, 0])
                    cyl(h = COLLAR_HEIGHT, d = socket_od, anchor = BOTTOM);
                at_socket()
                    cyl(h = SOCKET_LENGTH, d = socket_od, anchor = BOTTOM);
            }
        }
        // Basketball-post bore, ceilinged by the interior roof cone.
        down(1) cyl(h = COLLAR_HEIGHT + 1.01, d = bball_bore, anchor = BOTTOM);
        up(COLLAR_HEIGHT)
            cyl(h = roof_h, d1 = bball_bore, d2 = 0.2, anchor = BOTTOM);
        // Entry flare at the bottom rim: eases dropping the cap on the post.
        down(0.01) cyl(h = 2, d1 = bball_bore + 3, d2 = bball_bore,
                       anchor = BOTTOM);
        // Flag-pole blind bore: closed by SOCKET_FLOOR of solid at the base.
        at_socket() up(SOCKET_FLOOR)
            cyl(h = SOCKET_LENGTH, d = flag_bore, anchor = BOTTOM);
        // Drain: continues the socket axis through the floor and out the
        // bottom face so rain in the blind bore escapes.
        at_socket() down(30)
            cyl(h = 30 + SOCKET_FLOOR + 2, d = DRAIN_DIA, anchor = BOTTOM);
        // Trim flat below the bed plane: the tilted socket base and the web
        // hull both dip under z=0.
        down(100) cuboid([600, 600, 100], anchor = BOTTOM);
    }
}

flagpole_holder();

// Echo the driving figures so a render log documents the spec it was cut to.
echo(str("flag pole dia = ", FLAG_POLE_DIA, " mm (bore ", flag_bore, ")"));
echo(str("basketball post dia = ", BBALL_POLE_DIA, " mm (bore ", bball_bore, ")"));
echo(str("flag angle = ", FLAG_ANGLE, " deg above horizontal"));
echo(str("flag insertion depth = ", SOCKET_LENGTH - SOCKET_FLOOR, " mm"));
echo(str("overall height = ", COLLAR_HEIGHT + roof_apex, " mm"));
