function results = run_case2_simulation( ...
    occupancy_mean,Q_heating_case1,Ti)

clc;

%% =========================================================
% LOAD DATA
% ==========================================================
cooling_load = readtable('distribution_load_results.csv');
cooling_data = readtable( ...
    'cooling_load_case_results.csv');

heating_data = readtable( ...
    'building_heating_results.csv');

weather = readtable( ...
    'Tianjin_Hourly_Temp_data.xlsx');

%% =========================================================
% VARIABLES
% ==========================================================

T_air = weather.Temperature;

N = length(T_air);

%% =========================================================
% MONTE CARLO OCCUPANCY
% ==========================================================

rng(1);

server_util = ...
    occupancy_mean + ...
    0.1*randn(N,1);

server_util(server_util < 0.05) = 0.05;

server_util(server_util > 1.0) = 1.0;

%% =========================================================
% CASE 2 COOLING LOAD
% ==========================================================
%
% Case 2 includes:
% server + network + distribution + building
% ==========================================================

%% Occupancy scaling

%Q_cooling = ...
 %   Q_cooling .* ...
  %  server_util;


%Q_cooling = ...
 %   Q_cooling * occupancy_mean;

Q_base = ...
    cooling_data.P_case2_total * 1000;
IT_load_kW = (cooling_load.P_server + cooling_load.P_network + cooling_load.P_dis) / 1000;
%% Separate building-related baseline

Q_building = ...
    200e3;

%% Remaining IT-related cooling

Q_IT = ...
    cooling_load.P_server + cooling_load.P_network + cooling_load.P_dis;

%% Occupancy affects ONLY IT loads

Q_cooling = ...
    Q_building + ...
    occupancy_mean * Q_IT;

%% =========================================================
% BUILDING HEATING DEMAND
% ==========================================================
 annual_cooling_sum = sum(Q_cooling);
 baseline_heating_sum = sum(heating_data.Q_heating);
 %Q_heating = heating_data.Q_heating * (annual_cooling_sum * 0.97 / baseline_heating_sum);
 Q_heating = Q_heating_case1;

%% =========================================================
% SYSTEM COPs
% ==========================================================

COP_cooling = 3.0;
COP_ASHP = 3.0;

%% =========================================================
% PREALLOCATE
% ==========================================================

W_cooling = zeros(N,1);

W_heating = zeros(N,1);

W_total = zeros(N,1);

%% =========================================================
% HOURLY SIMULATION
% ==========================================================
for i = 1:N

    %% -----------------------------------------------------
    % Conventional cooling electricity
    % ------------------------------------------------------

    W_cooling(i) = ...
        Q_cooling(i) / COP_cooling;

    %% -----------------------------------------------------
    % ASHP building heating
    % ------------------------------------------------------

    W_heating(i) = ...
        Q_heating(i) / COP_ASHP;

    %% -----------------------------------------------------
    % Total electricity
    % ------------------------------------------------------

    W_total(i) = W_cooling(i) + W_heating(i) + IT_load_kW(i);

end

%% =========================================================
% ANNUAL ENERGY
% ==========================================================

E_total = ...
    sum(W_total)/(1000*1000);

%% =========================================================
% EXERGY ANALYSIS
% ==========================================================

exergy = calculate_exergy( ...
    Q_cooling,...
    Q_heating,...
    W_total,...
    T_air);

%% =========================================================
% ECONOMIC ANALYSIS
% ==========================================================

economics = economic_analysis( ...
    W_total,...
    Q_heating, Ti);

fprintf('\n==================================================\n');

fprintf('CASE 2 RESULTS\n');

fprintf('==================================================\n');

fprintf('Annual electricity = %.2f MWh\n', ...
    E_total);

fprintf('Annual heating demand = %.2f MWh\n', ...
    sum(Q_heating)/(1000*1000));

fprintf('Annual net profit = %.2f $\n', ...
    economics.annual_electricity_cost);

%% =========================================================
% STORE RESULTS
% ==========================================================

results.E_total = E_total;

results.eta_ex = ...
    exergy.eta_ex;

results.net_cost = ...
    economics.annual_electricity_cost;

results.cooling_energy = ...
    sum(Q_cooling)/(1000*1000);

results.heating_capacity = ...
    sum(Q_heating)/(1000*1000);

 results.heat_power_ratio = ...
    (results.heating_capacity + results.cooling_energy) / ...
    results.E_total;

end