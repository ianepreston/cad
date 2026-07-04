// Debug view: thin slab slice through the part centerline (y ~ 0), showing
// the post bore, roof cone, flag socket bore, floor, and drain in profile.
// Render with:  task views   (or open in the GUI for interactive inspection)
use <flagpole_holder.scad>

intersection() {
    flagpole_holder();
    translate([-300, -1.5, -50]) cube([600, 3, 400]);
}
