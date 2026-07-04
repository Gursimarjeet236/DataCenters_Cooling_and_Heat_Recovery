function results = run_annual_simulation( ...
    Ti,...
    occupancy_mean)

clc;
if nargin < 2
        Ti = 7; occupancy_mean = 0.9;
end
%% =========================================================
% LOAD DATA
% ==========================================================
cooling_load = readtable('distribution_load_results.csv');
mode_data = readtable( ...
    'mode_selection_results.csv');

cooling_data = readtable( ...
    'cooling_load_case_results.csv');

heating_data = readtable( ...
    'building_heating_results.csv');

weather = readtable( ...
    'Tianjin_Hourly_Temp_data.xlsx');

%% =========================================================
% EXTRACT VARIABLES
% ==========================================================

T_air = weather.Temperature;

N = length(T_air);

hour = (1:N)';

%% =========================================================
% MONTE CARLO SERVER UTILIZATION
% ==========================================================
%
% Paper:
% N[0.85,0.48]
%
% occupancy_mean becomes parameter
% ==========================================================

rng(1);

server_util = ...
    occupancy_mean + ...
    0.1*randn(N,1);

%% Physical limits

server_util(server_util < 0.05) = 0.05;

server_util(server_util > 1.0) = 1.0;

%% =========================================================
% MODE SELECTION
% ==========================================================

mode = zeros(N,1);

heating_season = false(N,1);
IT_load_kW = (cooling_load.P_server + cooling_load.P_network + cooling_load.P_dis) / 1000;
for i = 1:N

    current_day = ceil(i/24);

    %% -----------------------------------------------------
    % Heating season
    % ------------------------------------------------------

    if current_day <= 74 || current_day >= 319

        heating_season(i) = true;

    else

        heating_season(i) = false;

    end

    if heating_season(i) == true

        mode(i) = 3;

    elseif T_air(i) < Ti
    
        mode(i) = 1;
    
    else
    
        mode(i) = 2;
    
    end

end

%% =========================================================
% COOLING LOADS
% ==========================================================
Q_building_case1 = 249e3;
Q_IT = cooling_load.P_server + cooling_load.P_network + cooling_load.P_dis;
Q_cooling = Q_building_case1 + (occupancy_mean * Q_IT);

%% =========================================================
% THERMODYNAMIC MODELS
% ==========================================================
%% FOR RUNNING EJECTOR ENHANCED MODEL
mode2 = mode2_cycle_ejector_coolprop();

mode3 = mode3_cycle_ejector_coolprop();

gshp  = gshp_ejector_model();

%% FOR RUNNING BASELINE MODEL

%mode2 = mode2_cycle_coolprop();

%mode3 = mode3_cycle_coolprop();

%gshp  = gshp_model();

%% Apply occupancy scaling
%% FOR RUNNING EJECTOR ENHANCED MODEL

Q_building_mode3 = ...
    (Q_cooling .* ...
    (mode3.q_heating/mode3.q_cooling))/0.84;

%% FOR RUNNING BASELINE MODEL

%Q_building_mode3 = ...
 %   (Q_cooling .* ...
  %  (mode3.q_heating/mode3.q_cooling));

%% FOR RUNNING EJECTOR ENHANCED MODEL

Q_soil_mode2 = ...
    (Q_cooling .* ...
    (mode2.q_heating/mode2.q_cooling))/0.84;

%% FOR RUNNING BASELINE MODEL

%Q_soil_mode2 = ...
 %   (Q_cooling .* ...
  %  (mode2.q_heating/mode2.q_cooling));

Q_soil_stored = sum(Q_soil_mode2(mode == 2));
Q_direct_recovery = sum(Q_building_mode3(mode == 3));
Annual_DC_Heat_Available = Q_soil_stored + Q_direct_recovery;
toatal_BuildingHeatingNeeded_sum = sum(heating_data.Q_heating);

%% =========================================================
% BUILDING HEATING DEMAND
% ==========================================================
Q_heating_demand = heating_data.Q_heating * (Annual_DC_Heat_Available / toatal_BuildingHeatingNeeded_sum);

%% =========================================================
% MODE PARAMETERS
% ==========================================================
COP_gshp = gshp.COP;

%% =========================================================
% MODE 1 AUXILIARY POWER
% ==========================================================

W_mode1 = ...
    1000*(30 + 31.2);

%% =========================================================
% PREALLOCATE
% ==========================================================

W_total = zeros(N,1);

Q_heat_recovered = zeros(N,1);
Q_heat_recovered_before_compressor = zeros(N,1);
Q_gshp = zeros(N,1);

%% =========================================================
% HOURLY SIMULATION
% ==========================================================
soil_energy_bank = 0;

for i = 1:N

    %% -----------------------------------------------------
    % MODE 1 : FREE COOLING
    % ------------------------------------------------------
    if mode(i) == 1

        W_total(i) = W_mode1;
        if Q_heating_demand(i) > 0
            Q_available_from_soil_mode1 = ...
                min(Q_heating_demand(i), ...
                    soil_energy_bank);
            soil_energy_bank = ...
                soil_energy_bank - ...
                Q_available_from_soil_mode1;
            Q_gshp(i) = Q_available_from_soil_mode1;
            W_gshp = Q_gshp(i) / COP_gshp;
            W_total(i) = W_total(i) + W_gshp;
        end

    %% -----------------------------------------------------
    % MODE 2 : DX COOLING
    % ------------------------------------------------------

    elseif mode(i) == 2

        m_dot = ...
            Q_cooling(i) / ...
            mode2.q_cooling;
        %% FOR RUNNING EJECTOR ENHANCED MODEL

        Q_soil_added = ...
            (m_dot/0.84) * mode2.q_heating;
        
        %% FOR RUNNING BASELINE MODEL

        %Q_soil_added = ...
         %   (m_dot) * mode2.q_heating;
        
        soil_energy_bank = ...
            soil_energy_bank + Q_soil_added;
        
        %% FOR RUNNING EJECTOR ENHANCED MODEL

        W_total(i) = ...
            (m_dot/0.84) * mode2.w_comp;
        
        %% FOR RUNNING BASELINE MODEL

        %W_total(i) = ...
         %   (m_dot) * mode2.w_comp;

    %% -----------------------------------------------------
    % MODE 3 : HEAT RECOVERY
    % ------------------------------------------------------

    elseif mode(i) == 3

        %% Recoverable heating

        m_dot_mode3 = Q_cooling(i) / mode3.q_cooling;

        %% FOR RUNNING EJECTOR ENHANCED MODEL

        W_mode3 = (m_dot_mode3/0.84) * mode3.w_comp;

        %% FOR RUNNING BASELINE MODEL

        %W_mode3 = (m_dot_mode3) * mode3.w_comp;

        W_total(i) = W_mode3;

        %% FOR RUNNING EJECTOR ENHANCED MODEL

        Q_heat_recovered(i) = (m_dot_mode3/0.84) * mode3.q_heating;

        %% FOR RUNNING BASELINE MODEL

        %Q_heat_recovered(i) = (m_dot_mode3) * mode3.q_heating;

        Q_heat_recovered_before_compressor(i) = ...
            (m_dot_mode3) * mode3.q_cooling;
        %% Remaining heating

        remaining_heat = max( ...
            Q_heating_demand(i) - ...
            Q_heat_recovered(i),0);


        %% Supplemental GSHP

        if remaining_heat > 0
            Q_available_from_soil = ...
                min(remaining_heat, ...
                    soil_energy_bank);
            soil_energy_bank = ...
                soil_energy_bank - ...
                Q_available_from_soil;

            Q_gshp(i) = ...
                Q_available_from_soil;

            W_gshp = ...
                Q_gshp(i) / ...
                COP_gshp;

            W_total(i) = ...
                W_total(i) + W_gshp;

        end

    end
    W_total(i) = W_total(i) + IT_load_kW(i);

end

%% =========================================================
% ANNUAL ENERGY RESULTS
% ==========================================================
Q_total_heating_provided = Q_heat_recovered + Q_gshp;
E_total = ...
    sum(W_total)/(1000*1000);

Q_heat_total = ...
    sum(Q_total_heating_provided)/(1000*1000);

%% =========================================================
% EXERGY ANALYSIS
% ==========================================================

exergy = calculate_exergy( ...
    Q_cooling,...
    Q_total_heating_provided,...
    W_total,...
    T_air);

%% =========================================================
% ECONOMIC ANALYSIS
% ==========================================================

economics = economic_analysis( ...
    W_total,...
    Q_heating_demand, Ti);

economics.annual_electricity_cost = ...
    economics.annual_electricity_cost;

final_net_cost = economics.annual_electricity_cost;

%% =========================================================
% STORE RESULTS
% ========================================================== 
base_exergy = exergy.eta_ex;
final_eta_ex = base_exergy;
results.E_total = E_total;

results.Q_heat_total = Q_heat_total;
results.eta_ex = ...
    final_eta_ex;
results.Q_heating_demand = Q_heating_demand;
results.electricity_cost = ...
    economics.annual_electricity_cost;

results.heating_revenue = ...
    economics.annual_heating_revenue;

results.net_cost = ...
    final_net_cost;

results.mode1_hours = ...
    sum(mode == 1);

results.mode2_hours = ...
    sum(mode == 2);

results.mode3_hours = ...
    sum(mode == 3);

results.cooling_energy = ...
    sum(Q_cooling)/(1000*1000);

results.heating_capacity = ...
    sum(Q_total_heating_provided)/(1000*1000);

results.recovered_heat = ...
    sum(Q_heat_recovered_before_compressor)/(1000*1000);

results.heat_power_ratio = (results.cooling_energy + results.heating_capacity) / results.E_total;
m_dot_2= Q_cooling/mode2.q_heating;
m_dot_3 = Q_cooling/mode3.q_cooling;
results.m_dot_2 = m_dot_2;
results.m_dot_3 = m_dot_3;
end