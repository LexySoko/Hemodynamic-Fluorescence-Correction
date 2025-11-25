function hrf_est = estimate_hrf_ls(neural, hbt_true, fs, hrf_len_sec)
% ESTIMATE_HRF_LS  Estimate HRF by least-squares deconvolution.
%
%   HRF_EST = ESTIMATE_HRF_LS(NEURAL, HBT_TRUE, FS, HRF_LEN_SEC)
%   builds a Toeplitz-like convolution matrix from the neural activity
%   and solves for the HRF that best predicts the total HbT timecourse
%   in a least-squares sense:
%
%       hbt_true ≈ X * h
%
%   Inputs:
%       neural      : [T x 1] ground-truth neural activity
%       hbt_true    : [T x 1] ground-truth Δ[HbT](t)
%       fs          : sampling rate (Hz)
%       hrf_len_sec : HRF length (seconds)
%
%   Output:
%       hrf_est     : [L x 1] estimated HRF (normalized for plotting)

    if numel(neural) ~= numel(hbt_true)
        error('neural and hbt_true must have same length.');
    end

    T = numel(neural);
    L = round(hrf_len_sec * fs);

    % Construct convolution/design matrix X
    X = zeros(T, L);
    for t = 1:T
        maxLag = min(t, L);
        X(t, 1:maxLag) = flipud(neural(t-maxLag+1:t));
    end

    % Small Tikhonov regularization
    lambda = 1e-3;
    hrf_est = (X' * X + lambda * eye(L)) \ (X' * hbt_true);

    % For visualization, normalize shape to [0, 1]
    hrf_est = hrf_est - min(hrf_est);
    if max(hrf_est) > 0
        hrf_est = hrf_est / max(hrf_est);
    end
end