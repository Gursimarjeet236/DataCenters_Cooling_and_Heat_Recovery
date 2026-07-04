clc;
clear;
close all;

rng(1);
%% =========================================================
% LOAD TIANJIN WEATHER DATA
% ==========================================================

weather = readtable( ...
    'Tianjin_Hourly_Temp_data.xlsx');

%% Outdoor temperature

T_outdoor = weather.Temperature;

%% Number of hours

N = length(T_outdoor);

%% Hour vector

hour = (1:N)';

%% =========================================================
% INDOOR TEMPERATURES
% ==========================================================
% Case 1 : Cabinet-level cooling
% Case 2 : Room-level cooling
% ==========================================================

T_in_case1 = 26;

T_in_case2 = 18;

%% =========================================================
% BUILDING ENVELOPE PARAMETERS
% Table 2
% ==========================================================

K_wall = 0.55;

K_roof = 0.269;

K_ground = 0.47;

scale_factor = 2000 / 144;

%% Wall areas

A_east  = 36 * scale_factor;
A_west  = 36 * scale_factor;
A_north = 36 * scale_factor;
A_south = 36 * scale_factor;

%% Roof and floor

A_roof   = 144 * scale_factor;
A_ground = 144 * scale_factor;

%% =========================================================
% CASE 1 BUILDING LOAD
% ==========================================================

Q_east_1 = ...
    K_wall .* A_east .* ...
    (T_in_case1 - T_outdoor);

Q_west_1 = ...
    K_wall .* A_west .* ...
    (T_in_case1 - T_outdoor);

Q_north_1 = ...
    K_wall .* A_north .* ...
    (T_in_case1 - T_outdoor);

Q_south_1 = ...
    K_wall .* A_south .* ...
    (T_in_case1 - T_outdoor);

Q_roof_1 = ...
    K_roof .* A_roof .* ...
    (T_in_case1 - T_outdoor);

Q_ground_1 = ...
    K_ground .* A_ground .* ...
    (T_in_case1 - T_outdoor);

%% Total Case 1 building load

P_building_case1 = ...
    Q_east_1 + ...
    Q_west_1 + ...
    Q_north_1 + ...
    Q_south_1 + ...
    Q_roof_1 + ...
    Q_ground_1;

%% =========================================================
% CASE 2 BUILDING LOAD
% ==========================================================

Q_east_2 = ...
    K_wall .* A_east .* ...
    (T_in_case2 - T_outdoor);

Q_west_2 = ...
    K_wall .* A_west .* ...
    (T_in_case2 - T_outdoor);

Q_north_2 = ...
    K_wall .* A_north .* ...
    (T_in_case2 - T_outdoor);

Q_south_2 = ...
    K_wall .* A_south .* ...
    (T_in_case2 - T_outdoor);

Q_roof_2 = ...
    K_roof .* A_roof .* ...
    (T_in_case2 - T_outdoor);

Q_ground_2 = ...
    K_ground .* A_ground .* ...
    (T_in_case2 - T_outdoor);

%% Total Case 2 building load

P_building_case2 = ...
    Q_east_2 + ...
    Q_west_2 + ...
    Q_north_2 + ...
    Q_south_2 + ...
    Q_roof_2 + ...
    Q_ground_2;

%% =========================================================
% CONVERT TO kW
% ==========================================================

%P_building_case1 = ...
 %   P_building_case1 ./ 1000;

%P_building_case2 = ...
 %   P_building_case2 ./ 1000;

%% =========================================================
% VALIDATION STATISTICS
% ==========================================================

fprintf('\n=========================================\n');
fprintf('CASE 1 BUILDING LOAD\n');
fprintf('=========================================\n');

fprintf('Average : %.2f W\n', ...
    mean(P_building_case1));

fprintf('Maximum : %.2f W\n', ...
    max(P_building_case1));

fprintf('Minimum : %.2f W\n', ...
    min(P_building_case1));

%% ---------------------------------------------------------

fprintf('\n=========================================\n');
fprintf('CASE 2 BUILDING LOAD\n');
fprintf('=========================================\n');

fprintf('Average : %.2f W\n', ...
    mean(P_building_case2));

fprintf('Maximum : %.2f W\n', ...
    max(P_building_case2));

fprintf('Minimum : %.2f W\n', ...
    min(P_building_case2));

%% =========================================================
% PLOTS
% ==========================================================

figure('Color','w');

plot(hour,...
    P_building_case1,...
    'LineWidth',1);

hold on;

plot(hour,...
    P_building_case2,...
    'LineWidth',1);

xlabel('Hour');

ylabel('Building Load [W]');

title('Building Cooling Load');

legend( ...
    'Case 1 (26°C)', ...
    'Case 2 (18°C)', ...
    'Location','best');

grid on;

%% =========================================================
% SAVE RESULTS
% ==========================================================

results = table( ...
    hour,...
    T_outdoor,...
    P_building_case1,...
    P_building_case2);

writetable(results, ...
    'building_load_results.csv');

fprintf('\n=========================================\n');
fprintf('Building load calculation completed\n');
fprintf('=========================================\n');