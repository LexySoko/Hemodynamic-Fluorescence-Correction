function plot_simulation_results(sim, frac_green, frac_violet, hbt_est, ...
                                 green_corrected, beta_hemo, hrf_est, pixel_idx)
% PLOT_SIMULATION_RESULTS  Visualize simulated WFOM hemodynamic correction.
%
%   Plots:
%     - Ground-truth neural activity vs green ΔF/F (uncorrected & corrected)
%     - Violet ΔF/F and estimated Δ[HbT]
%     - True vs estimated HRF (both normalized for comparison)

    t        = sim.t;
    fs       = sim.fs; %#ok<NASGU>
    neu      = sim.neural;
    hbt_true = sim.hbt_true;

    green_pix   = frac_green(:, pixel_idx);
    violet_pix  = frac_violet(:, pixel_idx);
    hbt_pix_est = hbt_est(:, pixel_idx);

    % Normalize neural for plotting
    neu_plot = neu;
    if max(neu_plot) > 0
        neu_plot = neu_plot / max(neu_plot);
    end

    % Scale green traces so they are visually comparable to neural
    max_green = max(abs(green_pix));
    max_corr  = max(abs(green_corrected));
    max_all   = max([max_green, max_corr, eps]);
    scale     = 0.8 / max_all;  % put them roughly in 0–0.8 range

    green_scaled  = green_pix * scale;
    corr_scaled   = green_corrected * scale;

    f = figure('Color', 'w', 'Position', [100 100 1000 800]);

    % 1) Neural vs green (uncorrected and corrected)
    subplot(3,1,1);
    hold on;
    plot(t, neu_plot, 'k', 'LineWidth', 1.2);              % normalized neural
    plot(t, green_scaled, 'Color', [0 0.6 0], 'LineWidth', 1);
    plot(t, corr_scaled,  'Color', [0 0.6 1], 'LineWidth', 1);
    xlabel('Time (s)');
    ylabel('\DeltaF/F (scaled)');
    title(sprintf('Pixel %d: Neural vs green (uncorrected & corrected)', pixel_idx));
    legend({'Neural (norm)', 'Green \DeltaF/F (scaled)', ...
            'Green corrected (scaled)'}, 'Location', 'best');
    box off;

    % 2) Violet and HbT estimate
    subplot(3,1,2);
    yyaxis left;
    plot(t, violet_pix, 'm', 'LineWidth', 1);
    ylabel('Violet \DeltaF/F');
    yyaxis right;
    plot(t, hbt_pix_est, 'k', 'LineWidth', 1);
    ylabel('\Delta[HbT]_{est}');
    xlabel('Time (s)');
    title('Violet \DeltaF/F and estimated \Delta[HbT]');
    box off;

    % 3) True vs estimated HRF (both normalized)
    subplot(3,1,3);
    L_true = numel(sim.hrf_true);
    t_hrf_true = (0:L_true-1) / fs;

    L_est  = numel(hrf_est);
    t_hrf_est = (0:L_est-1) / fs;

    % Normalize true HRF for fair comparison
    h_true = sim.hrf_true;
    h_true = h_true - min(h_true);
    if max(h_true) > 0
        h_true = h_true / max(h_true);
    end

    hold on;
    plot(t_hrf_true, h_true, 'k', 'LineWidth', 1.4);
    plot(t_hrf_est, hrf_est, 'r--', 'LineWidth', 1.2);
    xlabel('Time (s)');
    ylabel('HRF amplitude (norm.)');
    title(sprintf('True vs estimated HRF (beta_{hemo} = %.3f)', beta_hemo));
    legend({'True HRF', 'Estimated HRF'}, 'Location', 'best');
    box off;
end