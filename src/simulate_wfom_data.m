function sim = simulate_wfom_data(cfg)
% SIMULATE_WFOM_DATA  Simulate WFOM-like green and violet fluorescence.
%
%   SIM = SIMULATE_WFOM_DATA(CFG) creates a synthetic dataset with:
%       - A ground-truth neural calcium activity trace
%       - A hemodynamic response function (HRF)
%       - Total hemoglobin timecourse Δ[HbT](t) = neural * HRF
%       - Green (GCaMP) fluorescence contaminated by absorption
%       - Violet fluorescence primarily reflecting hemodynamics
%
%   Required fields in CFG:
%       fs        : sampling rate (Hz)
%       duration  : total duration (s)
%       n_pixels  : number of pixels
%       ca_rate   : Poisson rate of calcium events (events/sec)
%       ca_tau    : calcium decay constant (sec)
%       hrf_len   : HRF length (sec)
%       seed      : random seed
%
%   Output SIM struct:
%       sim.t           : [T x 1] time vector
%       sim.fs          : sampling rate
%       sim.neural      : [T x 1] ground-truth neural activity (0–1)
%       sim.hrf_true    : [L x 1] true HRF used (0–1)
%       sim.hbt_true    : [T x 1] ground-truth Δ[HbT](t) (0–1)
%       sim.green_raw   : [T x Npix] green fluorescence
%       sim.violet_raw  : [T x Npix] violet fluorescence

    rng(cfg.seed);

    fs       = cfg.fs;
    duration = cfg.duration;
    t        = (0:1/fs:duration-1/fs)';
    T        = numel(t);
    nPix     = cfg.n_pixels;

    %------------- Neural calcium activity ------------%
    % Poisson events convolved with an exponential decay
    lam    = cfg.ca_rate;       % events per second
    p_spk  = lam / fs;          % per-sample event probability
    spikes = rand(T, 1) < p_spk;

    tau_ca = cfg.ca_tau;        % seconds
    t_kern = (0:1/fs:5*tau_ca)';
    ca_kern = exp(-t_kern / tau_ca);
    ca_kern = ca_kern / max(ca_kern);

    neural = conv(double(spikes), ca_kern, 'full');
    neural = neural(1:T);

    % Normalize neural into [0, 1] so amplitudes are controlled
    if max(neural) > 0
        neural = neural / max(neural);
    end

    %------------- Hemodynamic response function ------%
    L_hrf = round(cfg.hrf_len * fs);
    t_hrf = (0:L_hrf-1)' / fs;

    % Simple gamma-like HRF (peaks around 5–6 s)
    h = gampdf(t_hrf, 6, 1) - 0.5*gampdf(t_hrf, 12, 1);
    h = h - min(h);
    if max(h) > 0
        h = h / max(h);
    end

    %------------- Total HbT timecourse ---------------%
    hbt_true = conv(neural, h, 'full');
    hbt_true = hbt_true(1:T);

    % Normalize HbT into [0, 1] as well
    if max(hbt_true) > 0
        hbt_true = hbt_true / max(hbt_true);
    end

    %------------- Generate fluorescence --------------%
    % Keep ΔF/F in a realistic regime (~ ±0.1–0.2)
    %
    %   ΔF/F_green  ≈ alpha_ca * neural - alpha_hemo * hbt_true + noise
    %   ΔF/F_violet ≈ - gamma_hemo * hbt_true + noise
    %
    % Choose small gains so that 1 + ΔF/F stays > 0.

    alpha_ca   = 0.20;   % neural effect on green
    alpha_hemo = 0.08;   % hemo contamination on green
    gamma_hemo = 0.15;   % hemo effect on violet

    green_raw  = zeros(T, nPix);
    violet_raw = zeros(T, nPix);

    for p = 1:nPix
        % Baseline intensities
        F0g = 1000 + 50*randn;   % baseline green
        F0v =  800 + 40*randn;   % baseline violet

        % Pixel-specific gain variations (±20–30%)
        a_ca   = alpha_ca   * (0.8 + 0.4*rand);
        a_hemo = alpha_hemo * (0.8 + 0.4*rand);
        g_hemo = gamma_hemo * (0.8 + 0.4*rand);

        % Green ΔF/F with hemodynamic contamination
        df_green = a_ca * neural - a_hemo * hbt_true + 0.02*randn(T,1);

        % Violet ΔF/F mostly hemodynamic
        df_violet = - g_hemo * hbt_true + 0.02*randn(T,1);

        % Clamp ΔF/F to avoid unphysical F < 0 (e.g., < -0.5)
        df_green(df_green < -0.5)   = -0.5;
        df_violet(df_violet < -0.5) = -0.5;

        % Convert to raw fluorescence
        green_raw(:, p)  = F0g * (1 + df_green);
        violet_raw(:, p) = F0v * (1 + df_violet);
    end

    sim.t          = t;
    sim.fs         = fs;
    sim.neural     = neural;
    sim.hrf_true   = h;
    sim.hbt_true   = hbt_true;
    sim.green_raw  = green_raw;
    sim.violet_raw = violet_raw;
end
