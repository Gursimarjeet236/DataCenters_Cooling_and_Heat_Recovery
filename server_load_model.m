clc;
clear;
close all;

rng(1);

%% Load Monte Carlo utilization data

loads = readtable('hourly_loads.csv');

%% Extract server utilization

u_server = loads.server_util;

%% Number of simulation hours

N = length(u_server);

%% Parameters from Table 6

N_server = 14000;

N_CPU = 56000;

P_server_rat = 352;

S_CPU = 2500;

%% Coefficients from Table 3

a0 = -5.607;

a1 = 0.2101;

a2 = 0.002499;

a3 = -5.679;

a4 = 0.1123;

a5 = -0.0001593;

%% Sum of rated server powers

sum_P_server_rat = ...
    N_server * P_server_rat;

%% Equation (3): Maximum server power

P_server_max = ...
    a0 * N_server + ...
    a1 * sum_P_server_rat + ...
    a2 * N_CPU * S_CPU;

%% Equation (4): Idle server power

P_server_idle = ...
    a3 * N_server + ...
    a4 * sum_P_server_rat + ...
    a5 * N_CPU * S_CPU;

%% Equation (2): Hourly server power

P_server = ...
    P_server_idle + ...
    (P_server_max - P_server_idle) .* u_server;

%% Hour vector

hour = (1:N)';

%% Plot server load

figure;

plot(hour,P_server/1e6,'LineWidth',1);

xlabel('Hour');

ylabel('Server Power Load (MW)');

title('Hourly Server Power Load');

grid on;

%% Display results

disp('Maximum Server Power (MW):');
disp(P_server_max/1e6);

disp('Idle Server Power (MW):');
disp(P_server_idle/1e6);

disp('Average Hourly Server Load (MW):');
disp(mean(P_server)/1e6);

disp('Maximum Hourly Server Load (MW):');
disp(max(P_server)/1e6);

%% Save results

results = table(hour,u_server,P_server);

writetable(results,'server_load_results.csv');

disp('Exact server load calculation completed successfully');