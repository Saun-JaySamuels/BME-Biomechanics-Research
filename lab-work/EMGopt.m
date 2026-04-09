% Example Processing Code for EMG Data (optimized for correlation)
close all; clear; load('muscle.mat');   % uses variable b (time, EMG, Force)

% Re-Identify variables & zero-offset
time  = b(:,1);
EMG   = b(:,2) - b(1,2);
Force = b(:,3) - b(1,3);

% ----- Build EMG envelope (bandpass -> rectify -> low-pass) -----
fs = 1/median(diff(time));                          % sampling rate (Hz)

% (A) Bandpass to EMG band (kept conservative for “no major changes”)
[b_bp,a_bp] = butter(4, [20 450]/(fs/2), 'bandpass');
emg_bp = filtfilt(b_bp, a_bp, EMG);

% (B) Full-wave rectify
emg_rect = abs(emg_bp);

% (C) Low-pass to get envelope (adjust fc if needed, 2–6 Hz typical)
fc_env = 5;                                        % Hz
[b_lp,a_lp] = butter(4, fc_env/(fs/2), 'low');
emg_env = filtfilt(b_lp, a_lp, emg_rect);

% Optional tiny smoothing (keeps it “not major”)
win_sec = 0.05;                                    % 50 ms
win = max(3, round(win_sec*fs));
emg_env = movmean(emg_env, win);

% ----- Align envelope to measured Force via cross-correlation -----
% (Force sensors are often delayed vs EMG; find best lag automatically)
[xc, lags] = xcorr(emg_env, Force, 'coeff');
[~,imax]   = max(xc);
bestLag    = lags(imax);                           % in samples
bestLag_s  = bestLag/fs;

if bestLag > 0
    % emg_env leads -> shift emg forward to match Force
    emg_align = emg_env(1+bestLag:end);
    F_align   = Force(1:end-bestLag);
    t_align   = time(1:end-bestLag);
elseif bestLag < 0
    % Force leads -> shift Force forward
    emg_align = emg_env(1:end+bestLag);
    F_align   = Force(1-bestLag:end);
    t_align   = time(1-bestLag:end);
else
    emg_align = emg_env;
    F_align   = Force;
    t_align   = time;
end

% ----- Fit best scale (and small offset) to maximize correlation -----
% Pred = a*emg_align + b  (least-squares)
X      = [emg_align, ones(size(emg_align))];
beta   = X \ F_align;                 % [a; b]
Pred   = X * beta;                    % predicted force

% Correlation
[R,P] = corrcoef(F_align, Pred);
r = R(1,2); p = P(1,2);

% ----- Plots (similar to your originals) -----
figure('Name','Original Data Pre-Processed for Zero-Offset');
[AX,H1,H2] = plotyy(time, EMG, time, Force);
ylabel(AX(1),'Unprocessed EMG (mV)');
ylabel(AX(2),'Force (lbs)');
xlabel('Time (sec)');
title('Original Data Pre-Processed for Zero-Offset');

figure('Name','Predicted Force Correlations');
subplot(2,1,1);
plot(t_align, Pred); hold on; plot(t_align, F_align);
ylabel('Force (lbs)');
legend('Predicted Force','Measured Force');
title(sprintf('Time Series (best lag = %.3f s, fc_{env}=%g Hz)', bestLag_s, fc_env));

subplot(2,1,2);
plot(F_align, Pred, '.'); hold on; lsline; axis tight;
xlabel('Measured Force (lbs)'); ylabel('Predicted Force (lbs)');
title('Predicted vs Measured Force');

disp(['Correlation coefficient r = ', num2str(r,'%.4f'), ' (closer to 1 is better)']);
disp(['p-value = ', num2str(p,'%.3g'), ' (p<0.05 is generally significant)']);
disp(['Best lag applied: ', num2str(bestLag_s,'%.4f'), ' s']);
disp(['Fit: Pred = ', num2str(beta(1),'%.4g'), ' * Envelope + ', num2str(beta(2),'%.4g')]);
