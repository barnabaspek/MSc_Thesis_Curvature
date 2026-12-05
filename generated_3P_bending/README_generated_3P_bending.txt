GENERATED 3-POINT BENDING (VALIDATION)
======================================

PURPOSE
-------
Validation of the curvature estimation on curves with known curvature.
Deflection curves of 3-point bending with known curvature were generated in
8 bending positions, printed with 3 line widths (2, 5 and 8 mm) and scanned
at 400 dpi. The curvature estimated from the scans is compared with the known
curvature at the control points (CPs).


HOW TO RUN
----------
RUN_3P_bending_errors.m     plots the relative and absolute error at the CPs
                            for all 8 positions and 3 line widths (from the
                            saved results in error_data/)

../RUN_analysis_3P_bending.m  curvature estimation on one scan (set the line
                            width and position at the top) and comparison
                            with the known curvature

generated_3P_bending.m      called by RUN_analysis_3P_bending.m: selects the
                            reference curvature of the position and plots
                            the errors of this case


FILES AND FOLDERS
-----------------
scans/                      the scanned curves, one image per position
                            (scan_<line width>mm_pos<position>.png)
scans/full_sheets/          the full scanned sheets (all 8 positions)
centers/                    centerline of each scan from image processing
error_data/                 relative and absolute errors at the CPs and of
                            kappa_max, for every line width and position
