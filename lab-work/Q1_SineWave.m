% figure of sine wave
A = 3.5;         % amplitude in volts
f = 1.6;         % frequency in hertz
t = 0:0.1:3;     % time vector (periods of 0.1 or less)

% sine wave
Y = A * sin(2*pi*f*t);

% Plot
figure;
plot(t, Y);
xlabel('Time (seconds)');
ylabel('Voltage (volts)');
title('figure of a Sine Wave Voltage vs Time');
grid on;

