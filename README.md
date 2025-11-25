# Simulated WFOM Hemodynamic Correction (MATLAB)

This repository provides a small, self-contained MATLAB demo that
illustrates how hemodynamic absorption contaminates widefield GCaMP
fluorescence and how a secondary (violet) channel can be used to
estimate and remove that contamination.

The code uses **simulated WFOM-like data** for a single "region"
represented by several pixels. It is meant to showcase the analysis
steps from my hemodynamic correction work, without relying on any
lab-specific data, DataJoint schemas, or proprietary code.

## Pipeline overview

The example follows these steps:

1. **Simulate WFOM data**
   - Generate a ground-truth neural calcium activity trace.
   - Convolve it with a hemodynamic response function (HRF) to obtain a
     ground-truth total hemoglobin timecourse Δ[HbT](t).
   - Simulate:
     - a **green channel** (GCaMP) whose fluorescence is modulated by
       neural calcium and attenuated by Δ[HbT](t),
     - a **violet channel** that is primarily sensitive to hemoglobin
       absorption but not calcium.
   - Add realistic noise and slow drift.

2. **Compute fractional fluorescence (ΔF/F)**
   - Compute F0 as the temporal median for each pixel and wavelength.
   - Convert raw green and violet fluorescence to fractional
     fluorescence: ΔF/F = (F - F0) / F0.

3. **Estimate Δ[HbT] from the violet channel**
   - Use a simple absorption model:
     - Δμ_a(t) = -1 / L * ln(F(t) / F0)
     - Δ[HbT](t) = Δμ_a(t) / ε
   - Here L is an effective pathlength and ε is an effective molar
     extinction coefficient (toy values in this demo).
   - This gives an estimated Δ[HbT] timecourse per pixel that is
     approximately the inverse of the violet fluorescence.

4. **Hemodynamic regression from green ΔF/F**
   - Model the green ΔF/F as:
     - ΔF/F_green(t) ≈ α * neural(t) + β * Δ[HbT](t) + noise
   - Fit a linear regression of ΔF/F_green onto the estimated Δ[HbT]
     and remove the hemodynamic component:
     - ΔF/F_corrected(t) = ΔF/F_green(t) - β̂ * Δ[HbT]_est(t)
   - Compare the corrected trace to the ground-truth neural activity.

5. **Optional: HRF estimation**
   - As an illustration of neurovascular coupling, the code also
     estimates an HRF by least-squares deconvolution between the
     ground-truth neural activity and Δ[HbT](t).

All data are synthetic and self-contained.