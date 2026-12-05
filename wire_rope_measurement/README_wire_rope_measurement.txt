WIRE ROPE MEASUREMENT
=====================

This was one test out of several (currently only this one is uploaded).
A wire rope was bent step by step with a bending machine, and the bent rope
was photographed in 55 states (loading and unloading). The curvature of the rope is estimated from these photos.

GOAL: to show the hysteresis of the wire rope. Because of the friction
between the wires, the curvature - bending moment (kappa - M) curve is
different during loading and unloading: the two branches do not overlap
but form a hysteresis loop.

The forces shown by the bending machine are in the
moment_calculation/data/force folder.

The hysteresis curve is plotted by RUN_hysteresis_wire_rope.m in the main
folder.


FILES AND FOLDERS
-----------------
bending_moment_calculation.m bending moment calculation for the 55 states
images/                      the 55 photos (IMG_001 ... IMG_055)
centers/                     centerline of the rope from image processing
                             (centers_001 ... centers_055, one per photo)
results/                     maximum curvature and maximum bending moment
                             for every state (used for the hysteresis curve)
moment_calculation/          input data of the bending moment calculation
    data/force/              forces from the bending machine (F_55.mat)
    data/rope_geometry/      rope geometry for every state
                             (coordinates and arc lengths)
