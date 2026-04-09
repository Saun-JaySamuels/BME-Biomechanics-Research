Tmove = Data.(filename).C07V(:,2);

Data.(filename).Tmove = Tmove;

time = (1:length(Tmove))/200; %convert frame to time in sec
plot(time,Tmove);
hold on
legend('Y position of C07 marker')
ylabel('Position in mm')
xlabel('Time in sec')