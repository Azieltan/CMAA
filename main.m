clc;
clear;
close all;

% Scenario A
resultA = hospitalSimulation(2);

% Scenario B
resultB = hospitalSimulation(3);

fprintf('\n================================\n');
fprintf('SCENARIO COMPARISON\n');
fprintf('================================\n');

fprintf('\n2 Doctors\n');
disp(resultA);

fprintf('\n3 Doctors\n');
disp(resultB);

% Comparison Graph
figure;

values = [resultA.avgWait resultB.avgWait];

bar(values);

title('Average Waiting Time');
xlabel('Scenario');
ylabel('Minutes');

set(gca,'xticklabel',{'2 Doctors','3 Doctors'});
grid on;
