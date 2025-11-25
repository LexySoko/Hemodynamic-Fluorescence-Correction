function hbt_est = estimate_hbt_from_violet(frac_violet, pathlength, molar_ext)
% ESTIMATE_HBT_FROM_VIOLET  Estimate Δ[HbT] from violet ΔF/F.
%
%   HBT_EST = ESTIMATE_HBT_FROM_VIOLET(FRAC_VIOLET, L, EPS) uses a simple
%   absorption model for each pixel:
%
%       F / F0 = 1 + ΔF/F
%       Δμ_a   = -1 / L * ln(F / F0)
%       Δ[HbT] = Δμ_a / EPS
%
%   where:
%       L    : effective pathlength (same units as in the WFOM paper)
%       EPS  : effective molar extinction coefficient
%
%   Inputs:
%       frac_violet : [T x N] violet fractional fluorescence ΔF/F
%       pathlength  : scalar L
%       molar_ext   : scalar EPS
%
%   Output:
%       hbt_est     : [T x N] estimated Δ[HbT](t)

    [T, N] = size(frac_violet); %#ok<ASGLU>

    % F/F0 = 1 + ΔF/F
    F_over_F0 = 1 + frac_violet;

    % Avoid log of non-positive values
    F_over_F0(F_over_F0 <= 0) = eps;

    % Δμ_a
    delta_mu_a = -1 / pathlength * log(F_over_F0);

    % Δ[HbT]
    hbt_est = delta_mu_a / molar_ext;
end