%Extract Force plate vertical column from both plates
fz_1 = Data.(filename).FP1.Force(:,3);
fz_2 = Data.(filename).FP2.Force(:,3);

%Summation
fz_total = fz_1 + fz_2;
time = (1:length(fz_total))/200; %convert frame to time in sec

Data.(filename).TROM = max(fz_total) - min(fz_total);

%Plot
figure('name', filename)
plot(time,fz_total);
hold on
legend(filenames)
ylabel('Force in Newtons (N)')
xlabel('Time in sec')