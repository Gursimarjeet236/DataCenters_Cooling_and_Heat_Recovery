clc;
clear;
close all;
%% =========================================================
% IMPORT DATA
% ==========================================================

building_data = ...
    readtable('building_load_results.csv');

server_data = ...
    readtable('server_load_results.csv');

network_data = ...
    readtable('network_load_results.csv');

distribution_data = ...
    readtable('distribution_load_results.csv');

temperature_data = ...
    readtable('Tianjin_Hourly_Temp_data.xlsx');

%% =========================================================
% EXTRACT VARIABLES
% ==========================================================

hour = building_data.hour;

T_air = temperature_data.Temperature;

%% ---------------------------------------------------------
% Building loads
% ---------------------------------------------------------

P_building_case1 = ...
    building_data.P_building_case1;

P_building_case2 = ...
    building_data.P_building_case2;

%% ---------------------------------------------------------
% IT equipment loads
% ---------------------------------------------------------

P_server = ...
    server_data.P_server;

P_network = ...
    network_data.P_network;

P_dis = ...
    distribution_data.P_dis;

%% =========================================================
% CONVERT TO kW
% ==========================================================

P_server = P_server ./ 1000;

P_network = P_network ./ 1000;

P_dis = P_dis ./ 1000;

P_building_case1 = P_building_case1 ./ 1000;

P_building_case2 = P_building_case2 ./ 1000;

%% ---------------------------------------------------------
% Server cabinet cooling load
% ---------------------------------------------------------

P_case1_server = P_server;

%% ---------------------------------------------------------
% Room cooling load
% ---------------------------------------------------------

P_case1_room = ...
    P_network + ...
    P_dis + ...
    P_building_case1;

%% ---------------------------------------------------------
% Total cooling load
% ---------------------------------------------------------

P_case1_total = ...
    P_case1_server + ...
    P_case1_room;

P_case2_total = ...
    P_server + ...
    P_network + ...
    P_dis + ...
    P_building_case2;

%% =========================================================
% VALIDATION STATISTICS
% ==========================================================

fprintf('\n==================================================\n');
fprintf('CASE 1 : PROSUMER DC SYSTEM\n');
fprintf('==================================================\n');

fprintf('Average Cooling Load : %.2f kW\n', ...
    mean(P_case1_total));

fprintf('Maximum Cooling Load : %.2f kW\n', ...
    max(P_case1_total));

fprintf('Minimum Cooling Load : %.2f kW\n', ...
    min(P_case1_total));

%% ---------------------------------------------------------

fprintf('\n==================================================\n');
fprintf('CASE 2 : CONVENTIONAL SYSTEM\n');
fprintf('==================================================\n');

fprintf('Average Cooling Load : %.2f kW\n', ...
    mean(P_case2_total));

fprintf('Maximum Cooling Load : %.2f kW\n', ...
    max(P_case2_total));

fprintf('Minimum Cooling Load : %.2f kW\n', ...
    min(P_case2_total));

%% =========================================================
% PAPER REFERENCE VALUES
% ==========================================================

fprintf('\n==================================================\n');
fprintf('PAPER REFERENCE VALUES\n');
fprintf('==================================================\n');

fprintf('Paper Mean Cooling Load : ~1346.79 kW\n');
fprintf('Paper Max Cooling Load  : ~2882.35 kW\n');

%% =========================================================
% FIGURE 8 REPLICATION
% ==========================================================

figure('Color','w');

%% =========================================================
% TOP PANEL : OUTDOOR TEMPERATURE
% ==========================================================

ax1 = subplot(3,1,1);

plot(hour,...
    T_air,...
    'b',...
    'LineWidth',0.7);

ylabel('$t_a$ [$^\circ$C]',...
    'Interpreter','latex',...
    'FontSize',18,...
    'FontWeight','bold');

title('Outdoor Temperature');

xlim([0 8760]);

ylim([-15 40]);

set(gca,...
    'FontSize',14,...
    'FontWeight','bold',...
    'LineWidth',1.5,...
    'Box','on');

grid off;

legend('Temperature',...
    'Location','northeast',...
    'FontSize',12,...
    'Box','off');

%% =========================================================
% MIDDLE PANEL : CASE 2 TOTAL LOAD
% ==========================================================

ax2 = subplot(3,1,2);

area(hour,...
    P_case2_total,...
    'FaceColor',[0.95 0.55 0.05],...
    'EdgeColor',[0.95 0.55 0.05]);

ylabel('$Q_{load}$ [kW]',...
    'Interpreter','latex',...
    'FontSize',18,...
    'FontWeight','bold');

title('Case 2 Total Cooling Load');

xlim([0 10000]);
xticks(0:2000:10000);

ylim([0 3500]);

set(gca,...
    'FontSize',14,...
    'FontWeight','bold',...
    'LineWidth',1.5,...
    'Box','on');

grid off;

legend('Case 2 total cooling load',...
    'Location','northeast',...
    'FontSize',12,...
    'Box','on');

%% =========================================================
% BOTTOM PANEL : CASE 1 LOAD COMPONENTS
% ==========================================================

ax3 = subplot(3,1,3);

hold on;

%% ---------------------------------------------------------
% Room load
% ---------------------------------------------------------

area(hour,...
    P_case1_room,...
    'FaceColor',[0.95 0.55 0.05],...
    'EdgeColor',[0.95 0.55 0.05]);

%% ---------------------------------------------------------
% Server load
% ---------------------------------------------------------

area(hour,...
    P_case1_server,...
    'FaceColor',[0.55 0.55 0.55],...
    'EdgeColor',[0.55 0.55 0.55]);

ylabel('$Q_{load}$ [kW]',...
    'Interpreter','latex',...
    'FontSize',18,...
    'FontWeight','bold');

xlabel('Time [h]',...
    'FontSize',18,...
    'FontWeight','bold');

title('Case 1 Cooling Load Components');

xlim([0 10000]);

ylim([0 3500]);

set(gca,...
    'FontSize',14,...
    'FontWeight','bold',...
    'LineWidth',1.5,...
    'Box','on');

grid off;

legend(...
    'Case 1 room cooling load',...
    'Case 1 server cooling load',...
    'Location','northwest',...
    'FontSize',12,...
    'Box','on');

%% =========================================================
% ALIGN AXES
% ==========================================================

linkaxes([ax1 ax2 ax3],'x');

%% =========================================================
% FIGURE SIZE
% ==========================================================

set(gcf,...
    'Position',[100 50 950 700]);

%% =========================================================
% SAVE RESULTS
% ==========================================================

results_table = table( ...
    hour,...
    T_air,...
    P_case1_server,...
    P_case1_room,...
    P_case1_total,...
    P_case2_total);

writetable( ...
    results_table,...
    'cooling_load_case_results.csv');

fprintf('\n==================================================\n');
fprintf('RESULTS SAVED SUCCESSFULLY\n');
fprintf('==================================================\n');

fprintf('\nSaved file:\n');
fprintf('cooling_load_case_results.csv\n');