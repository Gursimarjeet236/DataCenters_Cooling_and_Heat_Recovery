function F = separator_residual(mu,Pgc,Tgc,P14)

fluid='CO2';

eta_n=0.80;
eta_m=0.95;
eta_d=0.80;

h3 = double(py.CoolProp.CoolProp.PropsSI( ...
    'H','P',Pgc,'T',Tgc,fluid));

s3 = double(py.CoolProp.CoolProp.PropsSI( ...
    'S','P',Pgc,'T',Tgc,fluid));

h9s = double(py.CoolProp.CoolProp.PropsSI( ...
    'H','P',P14,'S',s3,fluid));

h9 = h3 - eta_n*(h3-h9s);

u9 = sqrt(2*(h3-h9));

u10 = u9/(1+mu)*sqrt(eta_m);

h14 = double(py.CoolProp.CoolProp.PropsSI( ...
    'H','P',P14,'Q',1,fluid));

x=1/(1+mu);

h10 = double(py.CoolProp.CoolProp.PropsSI( ...
    'H','P',P14,'Q',x,fluid));

s10 = double(py.CoolProp.CoolProp.PropsSI( ...
    'S','P',P14,'H',h10,fluid));

h11 = h10 + 0.5*u10^2;

h11s = h10 + eta_d*(h11-h10);


P11 = double(py.CoolProp.CoolProp.PropsSI( ...
    'P','H',h11s,'S',s10,fluid));

x11 = double(py.CoolProp.CoolProp.PropsSI('Q','P',P11,'H',h11,fluid));
if isnan(x11)
    F = 1e6;
    return;
end
F = x11 - 1/(1+mu);

end