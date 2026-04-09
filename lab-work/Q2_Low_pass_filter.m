% Load the data
S = load('Signal.mat');     % loads the file into structure S
data = struct2cell(S);      
data = data{1};             % extract the matrix from the structure

% Extract time and signal columns
time = data(:,1);
signal = data(:,2);

% Sampling frequency
dt = mean(diff(time));
fs = 1/dt;

% Design a 4th-order low-pass Butterworth filter (cutoff = 1 Hz)
cutoff = 1;  % Hz
[b, a] = butter(4, cutoff/(fs/2), 'low');

% Apply zero-phase filter
filtered_signal = filtfilt(b, a, signal);

% Compute peak-to-peak amplitude
peak_to_peak = max(filtered_signal) - min(filtered_signal);

% Display result
fprintf('Peak-to-peak amplitude after 1 Hz low-pass filter: %.2f V\n', peak_to_peak);

% Plot results
figure;
plot(time, signal, 'r--', 'DisplayName', 'Original Signal');
hold on;
plot(time, filtered_signal, 'b', 'LineWidth', 1.5, 'DisplayName', 'Filtered Signal');
xlabel('Time (seconds)');
ylabel('Voltage (volts)');
title('Signal Before and After 1 Hz Low-Pass Filter');
legend;
grid on;
