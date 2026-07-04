function results = mode3_cycle_ejector_coolprop()

%% =========================================================
% MODE 3 : HEAT RECOVERY FUNCTION
% ==========================================================

fluid = 'CO2';

P1_base = 4.7e6;
P2 = 10e6;

T1 = 12 + 273.15;
T3 = 40 + 273.15;
[P1,rp] = ejector_block( ...
            P2,...
            T3,...
            P1_base);

eta_is = 0.80;

%% STATE 1

%h1 = double(py.CoolProp.CoolProp.PropsSI( ...
    %'H','P',P1,'T',T1,fluid));

%s1 = double(py.CoolProp.CoolProp.PropsSI( ...
    %'S','P',P1,'T',T1,fluid));

h1 = double(py.CoolProp.CoolProp.PropsSI( ...
    'H','P',P1,'Q',1,fluid));

s1 = double(py.CoolProp.CoolProp.PropsSI( ...
    'S','P',P1,'Q',1,fluid));
%% STATE 2s

h2s = double(py.CoolProp.CoolProp.PropsSI( ...
    'H','P',P2,'S',s1,fluid));

%% STATE 2

h2 = h1 + (h2s-h1)/eta_is;
T2 = double(py.CoolProp.CoolProp.PropsSI( ...
    'T','P',P2,'H',h2,fluid));

%% STATE 3

h3 = double(py.CoolProp.CoolProp.PropsSI( ...
    'H','P',P2,'T',T3,fluid));

%% STATE 4

%h4 = h3;
h12 = double(py.CoolProp.CoolProp.PropsSI( ...
    'H','P',P1,'Q',0,fluid));
h14 = double(py.CoolProp.CoolProp.PropsSI( ...
    'H','P',P1_base,'T',T1,fluid));
%% PERFORMANCE

q_cooling = h14 - h12;

q_heating = h2 - h3;

w_comp = h2-h1;

COP_cooling = q_cooling / w_comp;

COP_heating = q_heating / w_comp;

%% STORE RESULTS
fprintf('\n===== MODE 3 EJECTOR DEBUG =====\n');

fprintf('P1 = %.3f MPa\n',P1/1e6);
fprintf('P2 = %.3f MPa\n',P2/1e6);

fprintf('h1 = %.2f kJ/kg\n',h1/1000);
fprintf('h2 = %.2f kJ/kg\n',h2/1000);
fprintf('h3 = %.2f kJ/kg\n',h3/1000);
fprintf('h4 = %.2f kJ/kg\n',h12/1000);

fprintf('q_cooling = %.2f kJ/kg\n',q_cooling/1000);
fprintf('q_heating = %.2f kJ/kg\n',q_heating/1000);

fprintf('w_comp = %.2f kJ/kg\n',w_comp/1000);

fprintf('COP cooling = %.2f\n',COP_cooling);
fprintf('COP heating = %.2f\n',COP_heating);

fprintf('rp = %.3f\n',rp);
results.h1 = h1;
results.h2 = h2;
results.h3 = h3;
results.h4 = h12;

results.q_cooling = q_cooling;
results.q_heating = q_heating;

results.w_comp = w_comp;
results.T2 = T2;
results.COP_cooling = COP_cooling;
results.COP_heating = COP_heating;
results.rp = rp;
results.P1_new = P1;

fprintf('\nMODE 3 DEBUG\n');

fprintf('q_cooling = %.2f kJ/kg\n', ...
    q_cooling/1000);

fprintf('q_heating = %.2f kJ/kg\n', ...
    q_heating/1000);

fprintf('w_comp = %.2f kJ/kg\n', ...
    w_comp/1000);

fprintf('COP heating = %.2f\n', ...
    COP_heating);