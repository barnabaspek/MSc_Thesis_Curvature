# Wire rope curvature from images (test)

MATLAB code from my MSc thesis: estimating the curvature distribution of a bent
wire rope / beam from photographs, and the curvature–moment hysteresis of a wire
rope under loading and unloading.

> Work in progress – this is a test repository.

## Pipeline

1. `image_processing.m` – extracts the centerline (`centers`) from an image
   (LoG filter → binarization → ray-based centroid search).
2. `main_curvature_estimation.m` – estimates the tangent angle θ(s) and the
   curvature κ(s) along the centerline, and κ_max from two fitted lines.

## Functions

| File | Purpose |
|---|---|
| `theta_continuous.m` | removes 2π jumps from θ |
| `theta_smoothing.m` | smooths θ(s) (`spaps`) and computes arc length |
| `fit_theta_spline_3rd.m` | cubic spline fit on θ(s), κ = dθ/ds |
| `fit_theta_spline_spapi.m` | same with `spapi` |
| `fit_theta_spline_2nd.m` | piecewise quadratic curvature estimate |
| `plot_hysteresis.m` | κ_max – M_max hysteresis plot |
| `plot_curvature_distribution.m` | curvature distribution with κ_max |
| `plot_centerline_overlay.m` | centerline drawn on the photo |
| `apply_plot_style.m`, `plot_colors.m`, `save_figure.m` | figure helpers |

## Requirements

- MATLAB (R2021a or newer)
- Image Processing Toolbox
- Curve Fitting Toolbox
