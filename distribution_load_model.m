clc;
clear;
close all;

%% Load server power results

server_data = readtable('server_load_results.csv');

%% Load network power results

network_data = readtable('network_load_results.csv');

%% Extract loads

P_server = server_data.P_server;

P_network = network_data.P_network;

%% Number of simulation hours

N = length(P_server);

%% Parameters from Table 6

P_UPS_rat = 6054055;

eta_PDU = 0.97;

%% Coefficients from Table 3

a6 = -0.3610;

a7 = 0.4969;

a8 = 0.8161;

%% Equation (8): UPS load factor

LF_UPS = ...
    (P_server + P_network) ./ ...
    P_UPS_rat;

%% Equation (7): UPS efficiency

eta_UPS = ...
    a6 .* (LF_UPS.^2) + ...
    a7 .* LF_UPS + ...
    a8;

%% Equation (6): Distribution power

P_dis = ...
    (P_server + P_network) .* ...
    eta_UPS .* ...
    eta_PDU;
%% Hour vector

hour = (1:N)';

%% Plot distribution load

figure;

plot(hour,P_dis/1e6,'LineWidth',1);

xlabel('Hour');

ylabel('Distribution Power Load (MW)');

title('Hourly Distribution Power Load');

grid on;

%% Display statistics

disp('Average Distribution Load (MW):');
disp(mean(P_dis)/1e6);

disp('Maximum Distribution Load (MW):');
disp(max(P_dis)/1e6);

disp('Average UPS Efficiency:');
disp(mean(eta_UPS));

%% Save results

results = table( ...
    hour,...
    P_server,...
    P_network,...
    LF_UPS,...
    eta_UPS,...
    P_dis);

writetable(results,'distribution_load_results.csv');

disp('Exact distribution load calculation completed successfully');