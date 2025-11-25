function run_example()
% RUN_EXAMPLE  Simulate WFOM data and demonstrate hemodynamic correction.
%
%   RUN_EXAMPLE simulates GCaMP-like fluorescence and a hemodynamic
%   (violet) channel for several pixels, estimates Δ[HbT] from the
%   violet channel, regresses hemodynamic contamination out of the
%   green ΔF/F, and plots the results for a single pixel.

    % Add src folder
    thisDir = fileparts(mfilename('fullpath'));
    addpath(fullfile(thisDir, 'src'));

    %---------------- Simulation config ----------------%
    cfg = struct();
    cfg.fs        = 30;        % Hz
    cfg.duration  = 300;       % seconds
    cfg.n_pixels  = 8;         % small number of pixels
    cfg.ca_rate   = 0.04;      % Poisson rate of calcium events (events/sec)
    cfg.ca_tau    = 1.0;       % calcium decay constant (sec)
    cfg.hrf_len   = 20;        % HRF length (sec)
    cfg.seed      = 1;         % random seed

    sim = simulate_wfom_data(cfg);

    %--------------- ΔF/F computation ------------------%
    [f0_green, frac_green]   = compute_fractional_fluorescence(sim.green_raw);
    [f0_violet, frac_violet] = compute_fractional_fluorescence(sim.violet_raw);

    %--------------- Δ[HbT] estimation -----------------%
    pathlength_violet   = 0.022;      % mm (toy value)
    molar_ext_violet    = 2.0e5;      % cm^-1 M^-1 (toy effective value)
    hbt_est = estimate_hbt_from_violet(frac_violet, pathlength_violet, molar_ext_violet);

    %--------------- Hemodynamic regression ------------%
    % Use the first pixel as an example
    pixel_idx = 1;
    green_pix = frac_green(:, pixel_idx);
    hbt_pix   = hbt_est(:, pixel_idx);

    [green_corrected, beta_hemo] = regress_hemodynamics_from_green(green_pix, hbt_pix);

    %--------------- Optional HRF estimation -----------%
    % Estimate HRF between ground-truth neural activity and true HbT
    hrf_est = estimate_hrf_ls(sim.neural, sim.hbt_true, sim.fs, cfg.hrf_len);

    %--------------- Plot results ----------------------%
    plot_simulation_results(sim, frac_green, frac_violet, hbt_est, ...
                            green_corrected, beta_hemo, hrf_est, pixel_idx);
end