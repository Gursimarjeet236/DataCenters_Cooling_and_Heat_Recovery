clc;
clear;
close all;

%% =========================================================
% PARAMETER RANGES
% ==========================================================
Ti_values = -10:1:7;

occ_values = 0.3:0.1:0.9;

%% =========================================================
% MATRIX SIZES
% ==========================================================

n_occ = length(occ_values);
Fig10_case1 = zeros(n_occ,5);

Fig10_case2 = zeros(n_occ,4);

n_Ti = length(Ti_values);

%% =========================================================
% PREALLOCATE
% ==========================================================

E_matrix = zeros(n_occ,n_Ti);

Qheat_matrix = zeros(n_occ,n_Ti);

Exergy_matrix = zeros(n_occ,n_Ti);

Cost_matrix = zeros(n_occ,n_Ti);

Exergy_case2 = zeros(n_occ,1);

Cost_case2 = zeros(n_occ,1);

%% =========================================================
% PARAMETRIC STUDY
% ==========================================================

for i = 1:n_occ

    occupancy = occ_values(i);

    fprintf('\n==================================================\n');

    fprintf('Occupancy = %.2f\n', occupancy);

    fprintf('==================================================\n');

    for j = 1:n_Ti

        Ti = Ti_values(j);

        fprintf('Running Ti = %.1f °C\n', Ti);

        %% -------------------------------------------------
        % RUN ANNUAL SIMULATION
        % --------------------------------------------------

        results = run_annual_simulation( ...
            Ti,...
            occupancy);

        %% -------------------------------------------------
        % STORE RESULTS
        % --------------------------------------------------
                
        E_matrix(i,j) = ...
            results.E_total;

        Qheat_matrix(i,j) = ...
            results.Q_heat_total;

        Exergy_matrix(i,j) = ...
            results.eta_ex * 100;

        Cost_matrix(i,j) = ...
            results.net_cost;

    end
    %% ======================================================
    % CASE 2 SIMULATION
    % =======================================================
    
    case2 = run_case2_simulation(occupancy,results.Q_heating_demand,Ti);
    
    Exergy_case2(i) = ...
        case2.eta_ex * 100;
    
    Cost_case2(i) = ...
        case2.net_cost;

    %% ======================================================
    % FIGURE 10 DATA
    % =======================================================
    
    if Ti == 7
    
        %% Case 1
    
        Fig10_case1(i,1) = ...
            results.cooling_energy;
    
        Fig10_case1(i,2) = ...
            results.heating_capacity;
    
        Fig10_case1(i,3) = ...
            results.recovered_heat;
    
        Fig10_case1(i,4) = ...
            results.E_total;
    
        Fig10_case1(i,5) = ...
            results.heat_power_ratio;
    
        %% Case 2
    
        Fig10_case2(i,1) = ...
            case2.cooling_energy;
    
        Fig10_case2(i,2) = ...
            case2.heating_capacity;
    
        Fig10_case2(i,3) = ...
            case2.E_total;
    
        Fig10_case2(i,4) = ...
            case2.heat_power_ratio;
    
    end

end

%% =========================================================
% SAVE RESULTS
% ==========================================================

save('parametric_results.mat',...
    'Ti_values',...
    'occ_values',...
    'E_matrix',...
    'Qheat_matrix',...
    'Exergy_matrix',...
    'Cost_matrix');

fprintf('\n==================================================\n');
fprintf('PARAMETRIC STUDY COMPLETE\n');
fprintf('==================================================\n');

%% =========================================================
% FIGURE 9
% ENERGY CHANGE WITH Ti
% ==========================================================

figure('Color','w');

hold on;

%% Total power consumed

plot(Ti_values,...
    E_matrix(end,:)/100,...
    '-v',...
    'Color',[0.4 0.8 0.4],...
    'LineWidth',2,...
    'MarkerSize',7,...
    'MarkerFaceColor',[0.4 0.8 0.4]);

%% Heating capacity

plot(Ti_values,...
    Qheat_matrix(end,:)/100,...
    '-^',...
    'Color',[0.75 0.6 0.9],...
    'LineWidth',2,...
    'MarkerSize',7,...
    'MarkerFaceColor',[0.75 0.6 0.9]);

xlabel('Initial operating temperature T_i (°C)',...
    'FontSize',14,...
    'FontWeight','bold');

ylabel('Annual power (10^3 MWh)',...
    'FontSize',14,...
    'FontWeight','bold');

title('Energy change with T_i in case 1',...
    'FontSize',16,...
    'FontWeight','bold');

legend({'Total power consumed',...
        'Heating capacity'},...
        'Location','southwest',...
        'FontSize',12);

grid on;

box on;

set(gca,...
    'FontSize',12,...
    'LineWidth',1.2);
saveas(gcf,'Figure9.svg');

%% =========================================================
% FIGURE 11
% PAPER-STYLE 3D EXERGY SURFACE
% ==========================================================

figure('Color','w');
[X, Y] = meshgrid(Ti_values, occ_values);

%% Surface plot

surf(X, Y, Exergy_matrix, 'EdgeColor', 'none');

%% Colormap

colormap('jet');

colorbar;

%% Labels

xlabel('Initial operating temperature (°C)', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Average occupancy', 'FontSize', 12, 'FontWeight', 'bold');
zlabel('Annual exergy efficiency (%)', 'FontSize', 12, 'FontWeight', 'bold');

title('Change of annual exergy efficiency',...
    'FontSize',16,...
    'FontWeight','bold');

%% View angle

view(-65,25);

%% Axes styling
set(gca, 'YDir', 'reverse');
%% Make box shape similar to paper
pbaspect([1 1 0.9]);

%% Perspective camera
camproj('perspective');

%% Slight zoom
%camva(8)

grid on;
box on;
saveas(gcf,'Figure11.svg');

%% =========================================================
% FIGURE 12
% CASE 1 vs CASE 2 EXERGY
% ==========================================================

max_exergy_case1 = ...
    max(Exergy_matrix,[],2);

figure('Color','w');

hold on;

%% Case 1

plot(occ_values,...
     max_exergy_case1,...
     '-*',...
     'Color',[1 0.5 0],...
     'LineWidth',2,...
     'MarkerSize',8);

%% Case 2

plot(occ_values,...
     Exergy_case2,...
     '-s',...
     'Color',[0.3 0.7 0.9],...
     'LineWidth',2,...
     'MarkerSize',6,...
     'MarkerFaceColor',[0.3 0.7 0.9]);

xlabel('Average occupancy',...
    'FontSize',14,...
    'FontWeight','bold');
xlim([0.2 1.0]);

ylabel('Maximum annual exergy efficiency (%)',...
    'FontSize',14,...
    'FontWeight','bold');

ylim([0 40]);

title('Maximum annual exergy efficiency',...
    'FontSize',16,...
    'FontWeight','bold');

legend({'Case 1',...
        'Case 2'},...
        'Location','northwest');

grid on;

box on;

set(gca,...
    'FontSize',12,...
    'LineWidth',1.2);
saveas(gcf,'Figure12.svg');

%% =========================================================
% FIGURE 14
% CASE 1 vs CASE 2 cost
% ==========================================================

max_cost_case1 = ...
    max(Cost_matrix,[],2);

figure('Color','w');

bar_data = [ ...
    max_cost_case1/10000,...
    Cost_case2/10000];

b = bar(occ_values,...
        bar_data,...
        'grouped');

%% Paper-like colors

b(1).FaceColor = [0.6 0.8 1];

b(2).FaceColor = [1 0.7 0.4];

xlabel('Average occupancy',...
    'FontSize',14,...
    'FontWeight','bold');

ylabel('Maximum annual net cost (×10^4 $)',...
    'FontSize',14,...
    'FontWeight','bold');

title('Maximum annual net costs',...
    'FontSize',16,...
    'FontWeight','bold');

legend({'Case 1',...
        'Case 2'},...
        'Location','northwest');

grid on;

box on;

set(gca,...
    'FontSize',12,...
    'LineWidth',1.2);

saveas(gcf,'Figure14.svg');
%% =========================================================
% FIGURE 10(a)
% CASE 1 ENERGY CONSUMPTION
% ==========================================================
figure('Color','w');
yyaxis left
ylim([0 20]);
hold on;

%% STACKED BARS
% Combine the data into a single matrix: [Bottom Bar, Top Bar]
% Column 4 = Total Power (Bottom), Column 3 = Heat Recovered (Top)
stacked_data = [Fig10_case1(:,4)/1000, Fig10_case1(:,3)/1000];

% Plot as a stacked bar chart
b = bar(occ_values, stacked_data, 0.55, 'stacked');

% Colors for Total power consumption (Bottom Bar -> b(1))
b(1).FaceColor = [0.8 0.8 0.8]; % Gray (approximates paper's black/white hatch)
b(1).EdgeColor = 'k';
b(1).LineWidth = 1.0;

% Colors for Heat recovered (Top Bar -> b(2))
b(2).FaceColor = [0.85 1.0 0.85]; % Light Green
b(2).EdgeColor = [0 0.6 0];
b(2).LineWidth = 1.0;

%% Cooling load (Assign handle 'p1')
p1 = plot(occ_values,...
     Fig10_case1(:,1)/1000,...
     '-^',...
     'Color',[1 0 0],...    
     'LineWidth',2,...
     'MarkerSize',5,...
     'MarkerFaceColor',[1 0 0]);

%% Heating capacity (Assign handle 'p2')
p2 = plot(occ_values,...
     Fig10_case1(:,2)/1000,...
     '-o',...
     'Color',[0.3 0.7 1],...
     'LineWidth',2,...
     'MarkerFaceColor',[0.3 0.7 1],...
     'MarkerSize',5);
     
ylabel('Energy (10^3 MWh)',...
    'FontSize',12,...
    'FontWeight','bold');

yyaxis right
ylim([0 10]);

%% Heat-power ratio (Assign handle 'p3')
p3 = plot(occ_values,...
     Fig10_case1(:,5),...
     '--s',...
     'Color',[0 0.7 0],...
     'LineWidth',2,...
     'MarkerFaceColor',[0 0.7 0],...
     'MarkerSize',5);
     
ylabel('Heat-power ratio',...
    'FontSize',12,...
    'FontWeight','bold');
    
xlabel('Average occupancy',...
    'FontSize',12,...
    'FontWeight','bold');
    
title('Case 1 Energy Consumption',...
    'FontSize',14,...
    'FontWeight','bold');

%% EXPLICIT LEGEND
% Using the handles ensures the legend items are ordered exactly 
% like the paper, avoiding MATLAB's default yyaxis confusion.
legend([b(2), b(1), p1, p2, p3], { ...
    'Heat recovered from data center',...
    'Total power consumption',...
    'Annual cooling load of data center',...
    'System heating capacity',...
    'Heat-power ratio'},...
    'Location','northwest');
    
grid on;

saveas(gcf,'Figure10(a).svg');

%% =========================================================
% FIGURE 10(b)
% PAPER-STYLE CASE 2 ENERGY PLOT
% ==========================================================

figure('Color','w');

hold on;

%% ======================================================
% LEFT AXIS
% =======================================================

yyaxis left

%% ------------------------------------------------------
% OVERLAID BAR
% -------------------------------------------------------

b1 = bar( ...
    occ_values,...
    Fig10_case2(:,3)/1000,...
    0.38);

b1.FaceColor = [0.94 0.94 0.94];

b1.EdgeColor = 'k';

b1.LineWidth = 1.0;

%% ------------------------------------------------------
% COOLING LOAD
% -------------------------------------------------------

p1 = plot( ...
    occ_values,...
    Fig10_case2(:,1)/1000,...
    '-o',...
    'Color',[0.3 0.7 1],...
    'LineWidth',1.5,...
    'MarkerFaceColor',[0.3 0.7 1],...
    'MarkerSize',5);

%% ------------------------------------------------------
% HEATING CAPACITY
% -------------------------------------------------------

p2 = plot( ...
    occ_values,...
    Fig10_case2(:,2)/1000,...
    '-^',...
    'Color',[1 0 0],...
    'LineWidth',1.5,...
    'MarkerFaceColor',[1 0 0],...
    'MarkerSize',5);

%% ------------------------------------------------------
% LEFT AXIS FORMAT
% -------------------------------------------------------

ylabel('Energy (10^3 MWh)',...
    'FontSize',12,...
    'FontWeight','bold');

ylim([0 20]);

%% ======================================================
% RIGHT AXIS
% =======================================================

yyaxis right

p3 = plot( ...
    occ_values,...
    Fig10_case2(:,4),...
    '--s',...
    'Color',[0 0.7 0],...
    'LineWidth',1.5,...
    'MarkerFaceColor',[0 0.7 0],...
    'MarkerSize',5);

ylabel('Heat-power ratio',...
    'FontSize',12,...
    'FontWeight','bold');

ylim([0 10]);

%% ======================================================
% LABELS
% =======================================================

xlabel('Average occupancy',...
    'FontSize',12,...
    'FontWeight','bold');

title('Case 2 Energy Consumption',...
    'FontSize',14,...
    'FontWeight','bold');

%% ======================================================
% LEGEND
% =======================================================

legend([p1,p2,b1,p3],...
    {'Annual cooling load of data center',...
     'System heating capacity',...
     'Total power consumption of the system',...
     'Heat-power ratio'},...
     'Location','northwest');

%% ======================================================
% STYLE
% =======================================================

grid off;

box on;

set(gca,...
    'FontSize',11,...
    'LineWidth',1.2);


%% =========================================================
% FIGURE 13
% PAPER-LIKE 3D COST RIBBON PLOT
% ==========================================================

figure('Color','w');

hold on;

%% Colormap

cmap = turbo(length(occ_values));
shading flat;

%% Loop over occupancies

for i = length(occ_values):-1:1

    %% Current occupancy

    occ = occ_values(i);

    %% Cost curve

    Z = Cost_matrix(i,:)/10000;

    %% Create vertical ribbon

    X = occ * ones(size(Ti_values));

    Y = Ti_values;

    %% Upper surface

    fill3( ...
        [X fliplr(X)], ...
        [Y fliplr(Y)], ...
        [Z zeros(size(Z))], ...
        mean(Z), ...
        'EdgeColor','k', ...
        'LineWidth',0.2);

    %% Top curve

    plot3(X,Y,Z,...
        'k',...
        'LineWidth',1.2);

end

%% =========================================================
% AXES SETTINGS
% ==========================================================

xlabel('Average occupancy',...
    'FontSize',12,...
    'FontWeight','bold');

ylabel('Initial operating temperature (°C)',...
    'FontSize',12,...
    'FontWeight','bold');

zlabel('Annual Electricity Cost (10^4 $)',...
    'FontSize',12,...
    'FontWeight','bold');

title('Annual Electricity Cost surface',...
    'FontSize',14,...
    'FontWeight','bold');

%% Limits

ylim([min(Ti_values) max(Ti_values)]);

xlim([min(occ_values) max(occ_values)]);

zlim([0 max(Cost_matrix(:))/10000*1.1]);

%% View angle

view(-35,25);
set(gca, 'YDir', 'reverse');

%% Grid

grid on;

box on;

%% Colorbar

colormap(cmap);

cb = colorbar;

%% Match color scale to actual cost values

caxis([ ...
    min(Cost_matrix(:))/10000,...
    max(Cost_matrix(:))/10000]);

%% Colorbar label

cb.Label.String = ...
    'Annual electricity cost (10^4 $)';

cb.Label.FontSize = 12;

cb.Label.FontWeight = 'bold';

%% Lighting

camlight headlight;

lighting gouraud;
saveas(gcf,'Figure13.svg');