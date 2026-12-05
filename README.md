# Curvature measurement of beams with digital image processing

MATLAB code and data of my MSc thesis in Applied Mechanics
(Budapest University of Technology and Economics, Department of Applied Mechanics, 2026).

I developed an algorithm that measures the **curvature distribution of a bent
beam or wire rope from a single photograph or scan**: it extracts the
centerline of the beam from the image, then estimates the curvature along it.

The method was validated
- **virtually** – with Monte Carlo simulations on test curves with known curvature,
- **on scanned curves** – generated 3-point bending curves with known curvature
  were printed, scanned and measured, and
- **with real measurements on photographed specimens** – here the curvature
  itself is not known, but the measured behaviour can be checked against the
  mechanics:
  - the **hysteresis of a wire rope** during loading and unloading, and
  - a **composite plate loaded with hanging masses**, from which the bending
    stiffness was determined – within 4.4 % of the value from a standard
    3-point bending test.

📄 **Want to read more? The full thesis (in Hungarian, with an English summary
on p. 69) is here: [docs/MSc_thesis_Barnabas_Pek.pdf](docs/MSc_thesis_Barnabas_Pek.pdf)**

> The figures below are taken from the thesis, so their labels are in Hungarian.

---

## 1. Image processing: from photo to centerline – `image_processing.m`

The photo is cleaned (supports and strings removed), converted to grayscale,
filtered with a Laplacian of Gaussian (LoG) edge detector and binarized.

<p align="center"><img src="docs/figures/01_photo_cleaning.png" width="700"></p>

The centerline is found by scanning the binary image with rays from a fixed
point: a first pass with 40 000 rays finds the angular range of the rope, a
second pass with 1001 rays gives the centerline points (the centroid of the
white pixels along each ray).

<p align="center"><img src="docs/figures/02_ray_scanning.png" width="700"></p>
<p align="center"><img src="docs/figures/03_centerline_overlay.png" width="600"></p>

## 2. Curvature estimation: from centerline to curvature – `main_curvature_estimation.m`

The curvature is the derivative of the tangent angle with respect to the arc
length, $\kappa = \mathrm{d}\theta / \mathrm{d}s$. It is estimated in four steps:

**1. Control points (CP).** Control points are placed along the measured points
with a fixed step size (50 points). Around each CP the measured segment is
shifted to the origin and rotated to horizontal, a cubic polynomial
$p(x) = ax^3 + bx^2 + cx + d$ is fitted to it, and the CP is taken as the point
of the polynomial in the middle of its arc length – this removes most of the
measurement noise.

**2. Tangent angles (θ).** The tangent angle at each CP is the slope of the
fitted polynomial plus the rotation angle of the segment:

$$\theta_{CP} = \arctan\big(p'(x_{CP})\big) + \theta_{rot}$$

**3. Arc length (L).** The arc length between two neighbouring CPs is computed
from a polynomial fitted between them, evaluated in $n = 5001$ points:

$$L = \sum_{j=1}^{n-1} \sqrt{(x_{j+1}-x_j)^2 + (y_{j+1}-y_j)^2}$$

**4. Spline in the s – θ plane.** The CPs give points $(s_i, \theta_i)$, where
$s_i$ is the cumulative arc length. A cubic spline $\theta(s)$ is fitted to
these points, and its derivative gives the curvature distribution
$\kappa(s) = \theta'(s)$.

<p align="center">
  <img src="docs/figures/12_cp_polynomial.png" width="400">
  <img src="docs/figures/13_theta_spline.png" width="380">
</p>
<p align="center"><i>Left: a rotated segment around one CP with the fitted cubic polynomial. Right: cubic spline fitted to the tangent angles in the s – θ plane.</i></p>

The maximum curvature is refined by intersecting two lines fitted to the two
branches of the curvature distribution.

## 3. Virtual validation – Monte Carlo simulation (`monte_carlo/`)

A test curve with known (sinusoidal) curvature was disturbed with random noise
**15 000 times**. In every run the curvature was estimated with second- and
third-degree splines (raw and smoothed), and the results were **compared with
the known values at the control points**: the expected value and the scatter
of the curvature at every CP. The **cubic spline without smoothing** gave the
most accurate expected values, and a step size of 50 between the control
points proved to be a good compromise between resolution and scatter.
The estimated curvatures at the CPs follow a normal distribution, so the
method does not distort normally distributed measurement noise.

<p align="center"><img src="docs/figures/04_mc_step_sizes.png" width="750"></p>
<p align="center"><i>Expected curvature ± scatter at the control points for step sizes 24, 50 and 74, compared with the known curvature.</i></p>

## 4. Real validation – scanned curves with known curvature (`generated_3P_bending/`)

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
every photo the maximum curvature was measured with the algorithm.

<p align="center">
  <img src="docs/figures/08_wire_rope_max_load.png" width="380">
  <img src="docs/figures/09_wire_rope_series.png" width="380">
</p>

**Bending moment.** The rope is loaded by the force $F$ of the machine and by
its own weight $p_0 = mg/l$. The bending moment in every measured point $j$ is
computed from the left and from the right side of the maximum curvature
($j_{max}$):

```math
M_j =
\begin{cases}
\displaystyle\sum_{i=2}^{j} p_0 (s_i - s_{i-1})\left(x_j - \frac{x_i + x_{i-1}}{2}\right) + x_j F_1, & j \le j_{max} \\[3ex]
\displaystyle\sum_{i=j}^{n-1} p_0 (s_{i+1} - s_i)\left(\frac{x_i + x_{i+1}}{2} - x_j\right) + (x_n - x_j) F_2, & j > j_{max}
\end{cases}
```

The two support forces $F_1$ and $F_2$ are not equal, because the point of
maximum curvature is not exactly in the middle. They were calculated from the
**force and moment equilibrium** at the point of maximum curvature
($x_{mid}$):

$$F_1 + F_2 = F, \qquad F_1\,x_{mid} + M_{p,left} = F_2\,(x_{end} - x_{mid}) + M_{p,right}$$

where $M_{p,left}$ and $M_{p,right}$ are the moments of the own weight from the
left and from the right. This is implemented in
`wire_rope_measurement/bending_moment_calculation.m`.

**Result.** Because of the friction between the wires, the curvature – bending
moment curve is different during loading and unloading: the two branches form
a **hysteresis loop**, as expected from the literature (Papailiou).

<p align="center">
  <img src="docs/figures/10_hysteresis.png" width="400">
  <img src="docs/figures/11_hysteresis_zoom.png" width="400">
</p>

## 6. Application: bending stiffness of a composite plate with hanging masses

*(Data of this experiment are not uploaded yet – see the thesis, section 5.3.2.)*

A 250 mm long composite plate was clamped horizontally as a cantilever (free
length 232 mm), weights of 2.7 – 30 g each were hung on its free end, and it was
photographed in 47 loading states.

<p align="center"><img src="docs/figures/14_composite_setup.png" width="650"></p>

For every state the curvature at the control points was measured with the
algorithm and the bending moment was computed from the hanging masses. At every
control point the curvature – moment relation is linear, and its slope gives
the **bending stiffness** $IE$:

<p align="center"><img src="docs/figures/15_composite_kappa_M_at_CPs.png" width="700"></p>
<p align="center"><img src="docs/figures/16_composite_stiffness_fit.png" width="400"></p>

$$IE_{image} = 52\,377\ \mathrm{Nmm^2}$$

For comparison, the same plate was tested in a standard **3-point bending
test** on an Instron 3345 machine (10 repetitions, span $L = 149$ mm). From the
mean slope of the force – displacement curves, $\bar{k} = 0.7966$ N/mm:

<p align="center"><img src="docs/figures/17_composite_3P_test.png" width="350"></p>

$$IE_{3P} = \frac{\bar{k}\,L^3}{48} = 54\,662\ \mathrm{Nmm^2}$$

The bending stiffness from the image-based curvature measurement differs from
the 3-point bending test by only **4.4 %**.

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

## Authorship

The algorithm, the measurements and the original MATLAB code were developed by me for my MSc thesis. Code cleanup, English translation and this README were prepared with the help of an AI assistant (Claude).
