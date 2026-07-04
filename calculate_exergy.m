function results = calculate_exergy(Q_cooling, Q_heating, W_total, T_air)
%% =========================================================
% EXERGY ANALYSIS
%% =========================================================
% Reference temperatures (in Kelvin)
T_c = 12 + 273.15; 
T_h = 30 + 273.15;
T0 = T_air + 273.15;

N = length(T_air);
eta_ex_hourly = zeros(N,1);

for i = 1:N
    % 1. Exergy of useful products (Ex_out)
    % Cooling Exergy: Q * |1 - T0/Tc|
    Ex_cooling = Q_cooling(i) * abs(1 - (T0(i)/T_c));
    
    % Heating Exergy: Q * |1 - T0/Th|
    Ex_heating = Q_heating(i) * abs(1 - (T0(i)/T_h));
    
    Ex_output = Ex_cooling + Ex_heating;

    if W_total(i) > 0
        eta = Ex_output / W_total(i);
        eta_ex_hourly(i) = eta;
    else
        eta_ex_hourly(i) = 0;
    end
end

% 3. Calculate mean annual efficiency
% The paper reports the mean efficiency over the 8760 hours
results.eta_ex = mean(eta_ex_hourly); 

% Store vectors for diagnostics if needed
results.Ex_cooling = Q_cooling .* abs(1 - (T0/T_c));
results.Ex_heating = Q_heating .* abs(1 - (T0/T_h));
results.Ex_total = sum(results.Ex_cooling + results.Ex_heating);
end