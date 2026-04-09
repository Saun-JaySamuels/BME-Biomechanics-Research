function [COP_PL, SD_AP, SD_ML, COP_SA, TTS, t_ic, t_stab] = ...
    computeLandingStability(t, COPx, COPy, Fz, ...
                            forceThresh, fs, velThresh, winDur, minStableTime)
% COMPUTELANDINGSTABILITY
%   Computes:
%       COP_PL  - COP path length
%       SD_AP   - SD of COP in AP direction
%       SD_ML   - SD of COP in ML direction
%       COP_SA  - Sway area = pi * SD_AP * SD_ML
%       TTS     - Time to stabilization
%       t_ic    - Time of initial contact
%       t_stab  - Time of stabilization

    %% ---------- 1. Find initial contact ----------
    idx_ic = find(Fz > forceThresh, 1, 'first');
    if isempty(idx_ic)
        warning('No initial contact found (force never exceeded threshold).');
        COP_PL = NaN; SD_AP = NaN; SD_ML = NaN; COP_SA = NaN;
        TTS    = NaN; t_ic = NaN; t_stab = NaN;
        return;
    end
    
    t_ic = t(idx_ic);
    
    % Work only with data from initial contact onward
    COPx_ic = COPx(idx_ic:end);
    COPy_ic = COPy(idx_ic:end);
    Fz_ic   = Fz(idx_ic:end); %#ok<NASGU>  % not strictly needed below but kept for clarity
    t_icVec = t(idx_ic:end);
    
    %% ---------- 2. COP-based metrics over the post-IC window ----------
    % Path length
    dX      = diff(COPx_ic);
    dY      = diff(COPy_ic);
    COP_PL  = sum( sqrt(dX.^2 + dY.^2) );  % sum from i = 1 to n-1
    
    % Standard deviations (AP and ML)
    x_mean  = mean(COPx_ic);
    y_mean  = mean(COPy_ic);
    SD_AP   = sqrt( mean( (COPx_ic - x_mean).^2 ) );
    SD_ML   = sqrt( mean( (COPy_ic - y_mean).^2 ) );
    
    % Sway area (ellipse approximation)
    COP_SA  = pi * SD_AP * SD_ML;
    
    %% ---------- 3. Compute Time to Stabilization (TTS) ----------
    % Approach: Use COP velocity magnitude and find when it stays
    % below a threshold for at least minStableTime seconds.
    
    dt    = 1/fs;
    vCOP  = sqrt( diff(COPx_ic).^2 + diff(COPy_ic).^2 ) / dt;  % length n-1
    
    winSize       = round(winDur * fs);
    minStableSamp = round(minStableTime * fs);
    
    if winSize < 1, winSize = 1; end
    if minStableSamp < 1, minStableSamp = 1; end
    
    % Moving RMS velocity
    vRMS = sqrt(movmean(vCOP.^2, winSize));
    
    % Boolean vector where velocity is below threshold
    isSlow = vRMS < velThresh;
    
    % Find first sample where we have a continuous stretch of
    % isSlow == true for at least minStableSamp samples
    isSlowNumeric = double(isSlow);
    kernel        = ones(minStableSamp,1);
    slowRun       = conv(isSlowNumeric, kernel, 'same');
    
    idx_stab_rel = find(slowRun >= minStableSamp, 1, 'first');
    
    if isempty(idx_stab_rel)
        warning('No stabilization found within trial.');
        TTS    = NaN;
        t_stab = NaN;
        return;
    end
    
    % idx_stab_rel is in terms of vCOP (length n-1), which is offset by +1
    idx_stab = idx_ic + idx_stab_rel;       % index in original time vector
    t_stab   = t(idx_stab);
    
    % Time to stabilization
    TTS = t_stab - t_ic;    % TTS = t_stabilization - t_initial_contact
end
