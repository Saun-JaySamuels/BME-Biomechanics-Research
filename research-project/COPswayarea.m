% Simple scipt to determine CoP Sway Area
% Extract forceplate data for CoP Calculations
% Saun-Jay Samuels, Bioengineering, Florida Gulf Coast University

% Preallocate storage arrays
filenames = fieldnames(Data);
numTrials = length(filenames);

COP_SA_all = nan(numTrials,1);

for trialIdx = 1:numTrials
    
    filename = filenames{trialIdx};
    fprintf('Processing trial %d/%d: %s\n', trialIdx, numTrials, filename);
    
    try
        % Extract force plate data
        fz_1 = -Data.(filename).FP1.Force(:,3);
        fz_2 = -Data.(filename).FP2.Force(:,3);
        
        COP_ML1 = Data.(filename).FP1.CoP(:,2); % y-direction (ML)
        COP_AP1 = Data.(filename).FP1.CoP(:,1); % x-direction (AP)
        COP_ML2 = Data.(filename).FP2.CoP(:,2); % y-direction (ML)
        COP_AP2 = Data.(filename).FP2.CoP(:,1); % x-direction (AP)
        
        % Calculate total force
        fz_total = fz_1 + fz_2;
        
        % Calculate combined COP position
        COPML_total = (COP_ML1 .* fz_1 + COP_ML2 .* fz_2) ./ fz_total;
        COPAP_total = (COP_AP1 .* fz_1 + COP_AP2 .* fz_2) ./ fz_total;
        
        % Calculate standard deviations in AP and ML directions
        SD_AP = std(COPAP_total, 'omitnan');
        SD_ML = std(COPML_total, 'omitnan');
        
        % Calculate sway area (ellipse area)
        COP_SA = pi * SD_AP * SD_ML;
        
        % Store result
        COP_SA_all(trialIdx) = COP_SA;
        
    catch ME
        warning('Error processing trial %s: %s', filename, ME.message);
        COP_SA_all(trialIdx) = NaN;
    end
end

% Create results table
resultsTable = table( ...
    filenames, ...
    COP_SA_all, ...
    'VariableNames', {'Trial', 'COP_SA'} );
disp(resultsTable);

% Save to Excel
writetable(resultsTable, 'COP_SwayArea_Results.xlsx');

% Visualization
trials = 1:numTrials;

figure;
bar(trials, COP_SA_all);
title('COP Sway Area per Trial');
xlabel('Trial Number'); 
ylabel('COP Sway Area (mm²)');
grid on;

fprintf('\nAnalysis complete. Valid trials: %d/%d\n', sum(~isnan(COP_SA_all)), numTrials);