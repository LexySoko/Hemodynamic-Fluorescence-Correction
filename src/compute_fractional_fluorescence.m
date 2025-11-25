function [f0, frac] = compute_fractional_fluorescence(F)
% COMPUTE_FRACTIONAL_FLUORESCENCE  Compute ΔF/F for each pixel.
%
%   [F0, FRAC] = COMPUTE_FRACTIONAL_FLUORESCENCE(F) takes a T x N matrix
%   of raw fluorescence F and returns:
%       F0   : 1 x N baseline per pixel (median over time)
%       FRAC : T x N fractional fluorescence (F - F0) ./ F0

    f0 = median(F, 1);            % 1 x N
    frac = (F - f0) ./ f0;        % T x N
end