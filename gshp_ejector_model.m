function results = gshp_ejector_model()

%% =========================================================
% GSHP FUNCTION
% ==========================================================

fluid = 'CO2';
P1_base = 4e6;
P2 = 10e6;
%T1 = Tsat + 5;
T1 = 5 +273.15;
%P1_base = double(py.CoolProp.CoolProp.PropsSI( ...
 %   'P','T',T1,'Q',1,fluid));
T3 = 40 + 273.15;
[P1,rp] = ejector_block( ...
            P2,...
            T3,...
            P1_base);
Tsat = double(py.CoolProp.CoolProp.PropsSI( ...
    'T','P',P1,'Q',1,fluid));
eta_is = 0.80;

%% STATE 1

h1 = double(py.CoolProp.CoolProp.PropsSI( ...
    'H','P',P1,'Q',1,fluid));

s1 = double(py.CoolProp.CoolProp.PropsSI( ...
    'S','P',P1,'Q',1,fluid));

%% STATE 2s

h2s = double(py.CoolProp.CoolProp.PropsSI( ...
    'H','P',P2,'S',s1,fluid));

%% STATE 2

h2 = h1 + (h2s-h1)/eta_is;

%% STATE 3

h3 = double(py.CoolProp.CoolProp.PropsSI( ...
    'H','P',P2,'T',T3,fluid));

h12 = double(py.CoolProp.CoolProp.PropsSI( ...
    'H','P',P1,'Q',0,fluid));
h14 = double(py.CoolProp.CoolProp.PropsSI( ...
    'H','P',P1_base,'Q',1,fluid));

%% STATE 4

%h4 = h3;

%% PERFORMANCE

q_evap = h14 - h12;

q_heating = h2 - h3;

w_comp = h2 - h1;

COP_heating = q_heating / w_comp;

%% STORE RESULTS

results.h1 = h1;
results.h2 = h2;
results.h3 = h3;
%results.h4 = h4;

results.q_evap = q_evap;
results.q_heating = q_heating;

results.w_comp = w_comp;
results.T_sat = Tsat;
results.COP = COP_heating;

end