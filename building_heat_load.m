clc;
clear;
close all;


%% =========================================================
% LOAD WEATHER DATA
% ==========================================================

weather = readtable( ...
    'Tianjin_Hourly_Temp_data.xlsx');

T_out = weather.Temperature;

N = length(T_out);

hour = (1:N)';

%% =========================================================
% INDOOR HEATING TEMPERATURE
% ==========================================================
%
% Standard HVAC indoor heating setpoint
% ==========================================================

T_in = 20;

%% =========================================================
% PAPER PEAK HEATING LOAD
% ==========================================================

Q_peak_paper = 190e3;   % W

%% =========================================================
% DERIVE BUILDING UA VALUE
% ==========================================================
%
% Using coldest outdoor temperature
%
% Q = UA * deltaT
% ==========================================================

T_out_min = min(T_out);

UA = ...
    Q_peak_paper / ...
    (T_in - T_out_min);

%% =========================================================
% DISPLAY DERIVED UA
% ==========================================================

fprintf('\n==================================================\n');
fprintf('DERIVED BUILDING UA VALUE\n');
fprintf('==================================================\n');

fprintf('Minimum outdoor temperature = %.2f °C\n', ...
    T_out_min);

fprintf('Derived UA = %.2f W/K\n', ...
    UA);

%% =========================================================
% PREALLOCATE
% ==========================================================

Q_heating = zeros(N,1);

heating_season = false(N,1);

%% =========================================================
% HOURLY HEATING LOAD CALCULATION
% ==========================================================

for i = 1:N

    current_day = ceil(i/24);

    %% -----------------------------------------------------
    % HEATING SEASON
    % Nov 15 -> Mar 15
    % ------------------------------------------------------

    if current_day <= 74 || current_day >= 319

        heating_season(i) = true;

        deltaT = ...
            T_in - T_out(i);

        %% Positive heating demand only

        if deltaT > 0

            Q_heating(i) = ...
                UA * deltaT;

        end

    end

end

%% =========================================================
% RESULTS
% ==========================================================

fprintf('\n==================================================\n');
fprintf('HEATING LOAD RESULTS\n');
fprintf('==================================================\n');

fprintf('Peak heating load = %.2f kW\n', ...
    max(Q_heating)/1000);

fprintf('Average heating load = %.2f kW\n', ...
    mean(Q_heating)/1000);

fprintf('Annual heating demand = %.2f MWh\n', ...
    sum(Q_heating)/(1000*1000));

%% =========================================================
% PLOT
% ==========================================================

figure('Color','w');

subplot(2,1,1);

plot(hour,...
    T_out,...
    'LineWidth',0.8);

ylabel('Outdoor Temp [°C]');

title('Tianjin Outdoor Temperature');

grid on;

subplot(2,1,2);

plot(hour,...
    Q_heating/1000,...
    'r',...
    'LineWidth',0.8);

xlabel('Hour');

ylabel('Heating Load [kW]');

title('Hourly Building Heating Demand');

grid on;

%% =========================================================
% SAVE RESULTS
% ==========================================================

results = table( ...
    hour,...
    T_out,...
    heating_season,...
    Q_heating);

writetable(results,...
    'building_heating_results.csv');

fprintf('\n==================================================\n');
fprintf('Results saved successfully.\n');
fprintf('==================================================\n');