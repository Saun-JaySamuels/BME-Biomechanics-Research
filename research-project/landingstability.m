% Script to calculate landing stability after vicon motion capture 
% jump trials using force plate data
% Saun-Jay Samuels, Bioengineering, Florida Gulf Coast University

% Preallocate storage arrays
filenames = fieldnames(Data);
numTrials = length(filenames);

TTS_all    = nan(numTrials,1);
COP_PL_all = nan(numTrials,1);
COP_SA_all = nan(numTrials,1);

for trialIdx = 1:numTrials
    
    filename = filenames{trialIdx};
    fprintf('Processing trial %d/%d: %s\n', trialIdx, numTrials, filename);
    
    try
        % Extract force plate and marker data
        fz_1 = -Data.(filename).FP1.Force(:,3);
        fz_2 = -Data.(filename).FP2.Force(:,3);
        
        COP_ML1 = Data.(filename).FP1.CoP(:,2); % y-direction (ML)
        COP_AP1 = Data.(filename).FP1.CoP(:,1); % x-direction (AP)
        COP_ML2 = Data.(filename).FP2.CoP(:,2); % y-direction (ML)
        COP_AP2 = Data.(filename).FP2.CoP(:,1); % x-direction (AP)
        
        % Find total force plate data
        fz_total = fz_1 + fz_2;
        
        COPML_total = (COP_ML1 .* fz_1 + COP_ML2 .* fz_2) ./ fz_total;
        COPAP_total = (COP_AP1 .* fz_1 + COP_AP2 .* fz_2) ./ fz_total;
        
        % Convert frame to time in sec
        Fs   = 200; % Sampling frequency (Hz)
        dt   = 1/Fs; % Time step (s)
        time = (0:length(fz_total)-1) * dt; % Time vector starting at 0
        
        % Define initial ground contact threshold
        forceThreshold = 20; % N, threshold for "off plate" vs "on plate"
        
        isAir = fz_total < forceThreshold;
        
        % Add bounds checking
        if any(isAir)
            lastAirIdx = find(isAir, 1, 'last');
            icontactidx = lastAirIdx + 1;
            
            % Check if contact index is valid
            if icontactidx > length(time)
                warning('Trial %s: Contact detected at end of recording. Skipping.', filename);
                continue; % Skip this trial
            end
        else
            % Use first time above threshold
            icontactidx = find(fz_total > forceThreshold, 1, 'first');
            
            % Handle case where no contact found
            if isempty(icontactidx)
                warning('Trial %s: No contact detected. Skipping.', filename);
                continue;
            end
        end
        
        time_icontact = time(icontactidx);
        
        % Estimate a steady-state force at trial end
        stable_sec = 1.0;
        stable_samples = round(stable_sec * Fs);
        
        if length(fz_total) < stable_samples
            stable_start = 1;
        else
            stable_start = length(fz_total) - stable_samples + 1;
        end
        
        fz_stable  = fz_total(stable_start:end);
        F_target   = mean(fz_stable);
        
        % Use steady state mean force to define a stability band
        tolPercent    = 0.1; % +/- 10%
        stableBandLow  = (1 - tolPercent) * F_target;
        stableBandHigh = (1 + tolPercent) * F_target;
        
        % Define stabilization window and scan for stabilization
        window = 0.5; % Must be stable for 0.5 second
        window_samples = round(window * Fs);
        stabilization_idx = NaN;
        
        % Bounds checking
        if icontactidx + window_samples - 1 <= length(fz_total)
            for k = icontactidx : (length(fz_total) - window_samples + 1)
                windowFz = fz_total(k : k + window_samples - 1);
                if all(windowFz >= stableBandLow & windowFz <= stableBandHigh)
                    stabilization_idx = k;
                    break;
                end
            end
        else
            warning('Trial %s: Not enough data after contact for stabilization window.', filename);
        end
        
        % Calculate TTS
        if isnan(stabilization_idx)
            TTS = NaN;
            fprintf('  Warning: No stabilization found for %s\n', filename);
        else
            time_stabilization = time(stabilization_idx);
            TTS = time_stabilization - time_icontact;
        end
        
        % Calculate COP Path Length and Sway Area
        if isnan(stabilization_idx)
            COP_PL  = NaN;
            SD_AP   = NaN;
            SD_ML   = NaN;
            COP_SA  = NaN;
        else
            idx_start = icontactidx;
            idx_end   = stabilization_idx;
            
            COPML_seg = COPML_total(idx_start:idx_end);
            COPAP_seg = COPAP_total(idx_start:idx_end);
            
            % Compute COP path length
            dML = diff(COPML_seg);
            dAP = diff(COPAP_seg);
            stepDistances = sqrt(dML.^2 + dAP.^2);
            COP_PL = sum(stepDistances,'omitnan');
            
            % Compute Standard Deviation
            mean_AP = mean(COPAP_seg,'omitnan');
            mean_ML = mean(COPML_seg,'omitnan');
            
            SD_AP = sqrt( mean( (COPAP_seg - mean_AP).^2 , 'omitnan') );
            SD_ML = sqrt( mean( (COPML_seg - mean_ML).^2 , 'omitnan') );
            
            % Sway area
            COP_SA = pi * SD_AP * SD_ML;
        end
        
        TTS_all(trialIdx)    = TTS;
        COP_PL_all(trialIdx) = COP_PL;
        COP_SA_all(trialIdx) = COP_SA;
        
    catch ME
        warning('Error processing trial %s: %s', filename, ME.message);
        continue;
    end
end

% Create results table
resultsTable = table( ...
    filenames, ...
    TTS_all, ...
    COP_PL_all, ...
    COP_SA_all, ...
    'VariableNames', {'Trial','TTS','COP_PL','COP_SA'} );

disp(resultsTable);
writetable(resultsTable, 'LandingStabilityResults.xlsx');

% Visualization
trials = 1:numTrials;

figure;
tiledlayout(3,1);

nexttile;
bar(trials, COP_PL_all);
title('COP Path Length per Trial');
xlabel('Trial'); ylabel('COP PL (mm)');
grid on;

nexttile;
bar(trials, COP_SA_all);
title('COP Sway Area per Trial');
xlabel('Trial'); ylabel('COP SA (mm²)');
grid on;

nexttile;
bar(trials, TTS_all);
title('Time to Stabilization per Trial');
xlabel('Trial'); ylabel('TTS (s)');
grid on;

fprintf('\nAnalysis complete. Valid trials: %d/%d\n', sum(~isnan(TTS_all)), numTrials);