MONTE CARLO SIMULATION
======================

PURPOSE
-------
The Monte Carlo runs were needed to decide which spline fitting method gives
the most accurate curvature. A test curve with known curvature is generated,
random noise is added to it many times, and the curvature estimated by each
method is compared with the known curvature.


HOW TO RUN
----------
Run RUN_monte_carlo.m (F5). It calls main_for_monte_carlo.m u times for every
step size and saves the results.


USING THE EXISTING RESULTS
--------------------------
Results of earlier runs are in evaluation_data/, so the simulation does not
have to be rerun:
  sine_01_amplitude/   test curve amplitude 0.1 (one file per step size)
  sine_02_amplitude/   test curve amplitude 0.2 (step sizes combined)
main_for_monte_carlo.m currently generates the amplitude 0.2 test curve.

1. Drag the .mat files of one folder into the MATLAB Command Window
   (e.g. kappa_CPs_tomb_24_50_74_combined.mat, or the three files of
   sine_01_amplitude).
2. Run MC_evaluation.m from its second section (the first one contains
   "clear all").

MC_evaluation.m is set up for step sizes 24, 50 and 74. The lines for step
sizes 100-200 are commented out.
