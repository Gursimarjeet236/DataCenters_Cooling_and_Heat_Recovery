function [P11,rp] = ejector_block(Pgc,Tgc,P14)

fluid = 'CO2';

mu = 0.84;
%mu_fun = @(mu) separator_residual( ...
                  %mu,...
                  %Pgc,...
                  %Tgc,...
                  %P14);

%mu = fzero(mu_fun,[0.1 2.0]);
eta_n = 0.80;
eta_m = 0.95;
eta_d = 0.80;

% ---------------------------------------------------
% STATE 3 (gas cooler outlet)
% ---------------------------------------------------

h3 = double(py.CoolProp.CoolProp.PropsSI( ...
    'H','P',Pgc,'T',Tgc,fluid));

s3 = double(py.CoolProp.CoolProp.PropsSI( ...
    'S','P',Pgc,'T',Tgc,fluid));

% ---------------------------------------------------
% NOZZLE
% Eq. (3)-(4)
% ---------------------------------------------------

h9s = double(py.CoolProp.CoolProp.PropsSI( ...
    'H','P',P14,'S',s3,fluid));

h9 = h3 - eta_n*(h3-h9s);

u9 = sqrt(max(0,2*(h3-h9)));

% ---------------------------------------------------
% SECONDARY FLOW
% ---------------------------------------------------

h14 = double(py.CoolProp.CoolProp.PropsSI( ...
    'H','P',P14,'Q',1,fluid));

% ---------------------------------------------------
% MIXING
% Eq. (6)-(9)
% ---------------------------------------------------

u10 = (u9/(1+mu))*sqrt(eta_m);

%h10 = (h9 + mu*h14)/(1+mu) ...
      %- 0.5*u10^2;
x=1/(1+mu);
h10 = double(py.CoolProp.CoolProp.PropsSI( ...
    'H','P',P14,'Q',x,fluid));

s10 = double(py.CoolProp.CoolProp.PropsSI( ...
    'S','P',P14,'H',h10,fluid));

% ---------------------------------------------------
% DIFFUSER
% Eq. (10)-(11)
% ---------------------------------------------------

h11 = h10 + 0.5*u10^2;

h11s = h10 + eta_d*(h11-h10);

P11 = double(py.CoolProp.CoolProp.PropsSI( ...
    'P','H',h11s,'S',s10,fluid));

if P11 < P14
    P11 = 1.02*P14;
end

%if P11 > 0.90*Pgc
 %   P11 = 0.90*Pgc;
%end

% ---------------------------------------------------
% PRESSURE LIFT RATIO
% Eq. (2)
% ---------------------------------------------------

rp = P11/P14;

% stability limits

%rp = max(rp,1.02);
%rp = min(rp,1.20);

%P11 = rp*P14;

end