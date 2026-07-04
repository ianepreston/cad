// Smoke test: proves `include <BOSL2/std.scad>` resolves via OPENSCADPATH
// and that a BOSL2 primitive renders to a non-empty solid.
include <BOSL2/std.scad>

// A rounded cuboid is pure-BOSL2; if this renders, BOSL2 is wired up.
cuboid([20, 20, 20], rounding = 3, $fn = 32);
