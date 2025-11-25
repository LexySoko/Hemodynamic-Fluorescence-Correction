function [green_corrected, beta_hemo] = regress_hemodynamics_from_green(green_frac, hbt_est)
% REGRESS_HEMODYNAMICS_FROM_GREEN  Remove hemodynamic component from ΔF/F.
%
%   [GREEN_CORRECTED, BETA_HEMO] = REGRESS_HEMODYNAMICS_FROM_GREEN(
%       GREEN_FRAC, HBT_EST)
%
%   models:
%       GREEN_FRAC(t) ≈ b0 + b1 * HBT_EST(t) + residual(t)
%
%   and returns:
%       GREEN_CORRECTED(t) = GREEN_FRAC(t) - b1 * HBT_EST(t)
%
%   Inputs (single pixel):
%       green_frac : [T x 1] green ΔF/F
%       hbt_est    : [T x 1] estimated Δ[HbT]
%
%   Outputs:
%       green_corrected : [T x 1] ΔF/F with hemodynamic component regressed out
%       beta_hemo       : scalar regression coefficient b1

    if size(green_frac, 2) ~= 1 || size(hbt_est, 2) ~= 1
        error('Inputs should be column vectors [T x 1].');
    end

    T = numel(green_frac);

    X = [hbt_est, ones(T, 1)];
    beta = X \ green_frac;

    beta_hemo = beta(1);
    green_corrected = green_frac - beta_hemo * hbt_est;
end