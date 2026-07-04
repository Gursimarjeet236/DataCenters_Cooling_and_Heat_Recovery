clc;
clear;
close all;

%rng(1);

%% Number of simulation hours

N = 8760;

%% Hour vector

hour = (1:N)';

mu_server = 0.85;

var_server = 0.48;

std_server = sqrt(var_server);

%% Generate hourly utilization

server_util = ...
    mu_server + ...
    std_server .* randn(N,1);
%server_util = ...
 %   0.85 + 0.48*randn(N,1);
%% Physical limits

server_util(server_util < 0) = 0;

server_util(server_util > 1) = 1;

mu_network = 28.74;

var_network = 21.23;

std_network = sqrt(var_network);

%% Generate hourly traffic

network_traffic = ...
    mu_network + ...
    std_network .* randn(N,1);
%network_traffic = ...
 %   28.74 + 21.23*randn(N,1);
%% Remove negative traffic values

network_traffic(network_traffic < 0) = 0;

%% =========================================================
% STATISTICS VALIDATION
% ==========================================================

fprintf('\n=========================================\n');
fprintf('SERVER UTILIZATION STATISTICS\n');
fprintf('=========================================\n');

fprintf('Target Mean       : %.4f\n', mu_server);
fprintf('Generated Mean    : %.4f\n', mean(server_util));

fprintf('Target Variance   : %.4f\n', var_server);
fprintf('Generated Variance: %.4f\n', var(server_util));

fprintf('\n=========================================\n');
fprintf('NETWORK TRAFFIC STATISTICS\n');
fprintf('=========================================\n');

fprintf('Target Mean       : %.4f Gbit/s\n', mu_network);
fprintf('Generated Mean    : %.4f Gbit/s\n', ...
    mean(network_traffic));

fprintf('Target Variance   : %.4f\n', var_network);
fprintf('Generated Variance: %.4f\n', ...
    var(network_traffic));

%% =========================================================
% PLOTS
% ==========================================================

figure('Color','w');

plot(hour,...
    server_util,...
    'LineWidth',0.8);

xlabel('Hour');

ylabel('Server Utilization');

title('Hourly Server Utilization');

grid on;

%% ----------------------------------------------------------

figure('Color','w');

plot(hour,...
    network_traffic,...
    'LineWidth',0.8);

xlabel('Hour');

ylabel('Network Traffic [Gbit/s]');

title('Hourly Network Traffic');

grid on;

%% =========================================================
% SAVE RESULTS
% ==========================================================

T = table( ...
    hour,...
    server_util,...
    network_traffic);

writetable(T,'hourly_loads.csv');

fprintf('\n=========================================\n');
fprintf('Monte Carlo loads generated successfully\n');
fprintf('=========================================\n');