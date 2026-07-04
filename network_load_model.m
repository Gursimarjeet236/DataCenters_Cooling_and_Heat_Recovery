clc;
clear;
close all;

rng(1);

%% Load Monte Carlo traffic data

loads = readtable('hourly_loads.csv');

%% Extract hourly network traffic

C_network = loads.network_traffic;

%% Number of simulation hours

N = length(C_network);

%% Parameters from Table 6

N_router = 795;

N_link = 1136;

C_network_rat = 100;

%% Equation term 1

term1 = ...
    2 + ...
    4 * sqrt( ...
    (N_router-2) / ...
    ((2 * N_link / N_router) - 1) ...
    );

%% Equation term 2

term2 = ...
    10 + ...
    7 * (C_network_rat ^ (-0.2653)) + ...
    6.4196 * (C_network_rat ^ (-0.1449));

%% Equation (5): Hourly network power

P_network = ...
    C_network .* ...
    term1 .* ...
    term2;

%% Hour vector

hour = (1:N)';

%% Plot network load

figure;

plot(hour,P_network/1e6,'LineWidth',1);

xlabel('Hour');

ylabel('Network Power Load (MW)');

title('Hourly Network Power Load');

grid on;

%% Display statistics

disp('Average Network Load (MW):');
disp(mean(P_network)/1e6);

disp('Maximum Network Load (MW):');
disp(max(P_network)/1e6);

%% Save results

results = table(hour,C_network,P_network);

writetable(results,'network_load_results.csv');

disp('Exact network load calculation completed successfully');