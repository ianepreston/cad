// Shared print + project constants.
// Import with:  include <constants.scad>   (from src/scad/)

// ---- Printer / process constants ---------------------------------------
NOZZLE_DIA      = 0.4;   // mm, standard brass nozzle
LAYER_HEIGHT    = 0.2;   // mm, typical quality layer
PERIMETERS      = 4;     // number of walls we design around
WALL_MIN        = NOZZLE_DIA * PERIMETERS;   // 1.6 mm minimum structural wall

// ---- Fit clearances (radial, added to nominal diameter) ----------------
// These are diametral allowances for FDM. Halve for radius math.
CLEARANCE_PRESS = 0.10;  // mm, interference/press fit (tight)
CLEARANCE_SLIP  = 0.40;  // mm, sliding / clearance fit (default)
CLEARANCE_LOOSE = 0.80;  // mm, loose / easy-assembly fit

// ---- Project: flag-pole holder -----------------------------------------
FLAG_POLE_DIA        = 30.0;   // mm, flag pole outside diameter
BBALL_POLE_DIA       = 85.7;   // mm, chopped basketball pole outside diameter

WALL                 = 3.2;    // mm, structural wall thickness (>= WALL_MIN)
FLAG_ANGLE           = 70;     // deg above horizontal for the flag pole
                               // (60-75 target; lower = more drape)

COLLAR_HEIGHT        = 60.0;   // mm, height of the basketball-pole collar
SOCKET_LENGTH        = 70.0;   // mm, length of the flag-pole socket tube
SOCKET_FLOOR         = 8.0;    // mm, closed floor at the base of the socket
                               // (along the socket axis; must be deep enough
                               // that the tilted floor disc stays above the
                               // flat-trimmed bottom face of the part)
SOCKET_STANDOFF      = 16.0;   // mm, socket axis base offset outside the
                               // collar OD, so the flag bore clears the post
                               // bore entirely (web material bridges the gap)
ROOF_TOP             = 5.0;    // mm, extra apex height of the exterior roof
                               // cone above the interior cone (roof thickness)
DRAIN_DIA            = 4.0;    // mm, rain drain hole through the socket floor

// Fit choices for this part
FLAG_FIT             = CLEARANCE_SLIP;   // flag pole slides into socket
BBALL_FIT            = CLEARANCE_LOOSE;  // collar drops over the mount pole

// Rendering quality
$fn = 96;
