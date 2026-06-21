clc;        % Clear command window
clear;      % Clear workspace variables
close all;  % Close all open figures

% --- Scenario A ---
resultA = hospitalSimulation(2); % Run simulation with 2 doctors

% --- Scenario B ---
resultB = hospitalSimulation(3); % Run simulation with 3 doctors

% --- Display Results ---
fprintf('\n================================\n');
fprintf('SCENARIO COMPARISON\n');
fprintf('================================\n');

fprintf('\n2 Doctors\n');
disp(resultA); % Output metrics for Scenario A

fprintf('\n3 Doctors\n');
disp(resultB); % Output metrics for Scenario B

% --- Generate Comparison Graph ---
figure; % Open a new figure window

% Extract average waiting times for both scenarios
values = [resultA.avgWait resultB.avgWait]; 

bar(values); % Create a bar chart

% Configure chart titles and labels
title('Average Waiting Time');
xlabel('Scenario');
ylabel('Minutes');

% Set custom labels for the x-axis
set(gca,'xticklabel',{'2 Doctors','3 Doctors'}); 
grid on; % Enable grid for better readability
