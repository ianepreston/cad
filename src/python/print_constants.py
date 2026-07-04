"""Shared print + project constants (Python mirror of src/scad/constants.scad).

Keep these in sync with constants.scad so the SCAD and solidpython2 pipelines
describe the same part.
"""

# ---- Printer / process constants ----------------------------------------
NOZZLE_DIA = 0.4  # mm, standard brass nozzle
LAYER_HEIGHT = 0.2  # mm, typical quality layer
PERIMETERS = 4  # number of walls we design around
WALL_MIN = NOZZLE_DIA * PERIMETERS  # 1.6 mm minimum structural wall

# ---- Fit clearances (diametral, added to nominal diameter) --------------
CLEARANCE_PRESS = 0.10  # mm, interference/press fit (tight)
CLEARANCE_SLIP = 0.40  # mm, sliding / clearance fit (default)
CLEARANCE_LOOSE = 0.80  # mm, loose / easy-assembly fit

# ---- Project: flag-pole holder ------------------------------------------
FLAG_POLE_DIA = 30.0  # mm, flag pole outside diameter
BBALL_POLE_DIA = 85.7  # mm, chopped basketball pole outside diameter

WALL = 3.2  # mm, structural wall thickness (>= WALL_MIN)
FLAG_ANGLE = 70  # deg above horizontal for the flag pole (60-75; lower = more drape)

COLLAR_HEIGHT = 60.0  # mm, height of the basketball-pole collar
SOCKET_LENGTH = 70.0  # mm, length of the flag-pole socket tube
SOCKET_FLOOR = 8.0  # mm, closed floor at the base of the socket (along its axis)
SOCKET_STANDOFF = 16.0  # mm, socket axis base offset outside the collar OD
ROOF_TOP = 5.0  # mm, exterior roof cone apex height above the interior cone
DRAIN_DIA = 4.0  # mm, rain drain hole through the socket floor

FLAG_FIT = CLEARANCE_SLIP  # flag pole slides into socket
BBALL_FIT = CLEARANCE_LOOSE  # collar drops over the mount pole

FN = 96  # rendering facet count
