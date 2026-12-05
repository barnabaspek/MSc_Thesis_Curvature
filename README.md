# Curvature measurement of beams with digital image processing

MATLAB code and data of my MSc thesis in Applied Mechanics
(Budapest University of Technology and Economics, Department of Applied Mechanics, 2026).

I developed an algorithm that measures the **curvature distribution of a bent
beam or wire rope from a single photograph or scan**: it extracts the
centerline of the beam from the image, then estimates the curvature along it.
The method was tested on virtual experiments (Monte Carlo simulation), validated
on curves with known curvature, and applied to a real measurement in which it
showed the hysteresis of a bent wire rope.

📄 **Want to read more? The full thesis (in Hungarian, with an English summary
on p. 69) is here: [docs/MSc_thesis_Barnabas_Pek.pdf](docs/MSc_thesis_Barnabas_Pek.pdf)**

> The figures below are taken from the thesis, so their labels are in Hungarian.

---

## 1. From photo to centerline – `image_processing.m`

The photo is cleaned (supports and strings removed), converted to grayscale and
filtered with a Laplacian of Gaussian (LoG) edge detector, then binarized.

<p align="center"><img src="docs/figures/01_photo_cleaning.png" width="700"></p>

The centerline is found by scanning the binary image with rays from a fixed
point: a first pass with 40 000 rays finds the angular range of the rope, a
second pass with 1001 rays gives the centerline points (the centroid of the
white pixels along each ray).

<p align="center"><img src="docs/figures/02_ray_scanning.png" width="700"></p>
<p align="center"><img src="docs/figures/03_centerline_overlay.png" width="600"></p>

## 2. From centerline to curvature – `main_curvature_estimation.m`

Control points are placed along the measured points. At each control point the
tangent angle θ is determined by a local polynomial fit, and the arc length
between the control points is computed. A spline is fitted in the arc length –
tangent angle (s – θ) coordinate system, and its derivative gives the curvature
**κ = dθ/ds**. The maximum curvature is refined by intersecting two lines fitted
to the two branches of the curvature distribution.

## 3. Which spline is the most accurate? – Monte Carlo simulation (`monte_carlo/`)

A test curve with known (sinusoidal) curvature was disturbed with random noise
15 000 times, and the curvature estimated by second- and third-degree splines
(raw and smoothed) was compared with the known one. The **cubic spline without
smoothing** gave the most accurate expected values, and a step size of 50
between the control points proved to be a good compromise between resolution
and scatter.

<p align="center"><img src="docs/figures/04_mc_step_sizes.png" width="750"></p>
<p align="center"><i>Expected curvature ± scatter at the control points for step sizes 24, 50 and 74, compared with the known curvature.</i></p>

## 4. Validation on curves with known curvature (`generated_3P_bending/`)

Deflection curves of 3-point bending with known curvature were generated in 8
bending positions, printed with 3 line widths (2, 5 and 8 mm) and scanned. The
curvature measured from the scans was compared with the known one.

<p align="center"><img src="docs/figures/05_generated_curves_scanned.png" width="650"></p>
<p align="center"><img src="docs/figures/06_3P_kappa_and_errors.png" width="750"></p>
<p align="center"><i>Curvature at the control points with κ<sub>max</sub> from the line fit (left), absolute and relative error (middle, right).</i></p>
<p align="center"><img src="docs/figures/07_3P_abs_error.png" width="750"></p>
<p align="center"><i>Absolute error along the control points for all 8 positions and 3 line widths.</i></p>

For smoothly varying curvature the method is accurate; sharp changes in the
curvature (the peak of the 3-point bending) are slightly smoothed out, which is
compensated by the line fit.

## 5. Application: hysteresis of a wire rope (`wire_rope_measurement/`)

A wire rope was bent step by step on an Instron 3345 testing machine and
photographed in 55 loading and unloading states (maximum force 1.16 N). From
every photo the maximum curvature was measured with the algorithm, and the
maximum bending moment was calculated from the measured force and the rope
geometry.

<p align="center">
  <img src="docs/figures/08_wire_rope_max_load.png" width="380">
  <img src="docs/figures/09_wire_rope_series.png" width="380">
</p>

Because of the friction between the wires, the curvature – bending moment curve
is different during loading and unloading: the two branches form a **hysteresis
loop**, as expected from the literature (Papailiou).

<p align="center">
  <img src="docs/figures/10_hysteresis.png" width="400">
  <img src="docs/figures/11_hysteresis_zoom.png" width="400">
</p>

---

## How to run

Open MATLAB in this folder and press F5 in one of the RUN_ scripts:

| Script | What it does |
|---|---|
| `RUN_analysis_wire_rope.m` | image processing + curvature estimation on one wire rope photo (set the image number at the top) |
| `RUN_analysis_3P_bending.m` | the same on one scanned 3-point bending curve (set the line width and position at the top), compared with the known curvature |
| `RUN_hysteresis_wire_rope.m` | hysteresis curve of the wire rope from the saved results |
| `generated_3P_bending/RUN_3P_bending_errors.m` | error plots of all positions and line widths |
| `monte_carlo/RUN_monte_carlo.m` | Monte Carlo simulation (evaluation: `monte_carlo/MC_evaluation.m`) |

Every folder has its own short description (`README_*.txt`).

## Folder structure

```
RUN_analysis_wire_rope.m       curvature estimation on a wire rope photo
RUN_analysis_3P_bending.m      curvature estimation on a 3-point bending scan
RUN_hysteresis_wire_rope.m     hysteresis curve of the wire rope
image_processing.m             photo -> centerline
main_curvature_estimation.m    centerline -> curvature
src/                           helper functions (fitting, utils, plotting)
monte_carlo/                   Monte Carlo simulation and its results
generated_3P_bending/          validation: scans, centerlines, error data
wire_rope_measurement/         wire rope measurement: photos, forces, results
docs/                          thesis (PDF) and the figures of this page
```

## Requirements

- MATLAB R2021a or newer
- Image Processing Toolbox
- Curve Fitting Toolbox
