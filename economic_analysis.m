function results = economic_analysis( ...
    W_total,...
    Q_heating, Ti)

%% =========================================================
% ECONOMIC ANALYSIS
%
% Based on paper Eq. (12)
% ==========================================================

%% =========================================================
% ELECTRICITY PRICES ($/kWh)
% ==========================================================

price_normal = 0.1035;

price_peak = 0.1596;

price_valley = 0.0516;

%% =========================================================
% HEATING SALE PRICE
% ==========================================================

% Assumed building heating revenue

heating_price = 0.08;

%% =========================================================
% PREALLOCATE
% ==========================================================

N = length(W_total);

electricity_cost = zeros(N,1);

%% =========================================================
% HOURLY ELECTRICITY COST
% ==========================================================

for i = 1:N

    %% -----------------------------------------------------
    % Hour of day
    % ------------------------------------------------------

    hour_day = mod(i,24);

    %% -----------------------------------------------------
    % Valley period
    % 23:00 -> 7:00
    % ------------------------------------------------------

    if hour_day >= 23 || hour_day < 7

        price = price_valley;

    %% -----------------------------------------------------
    % Peak period
    % 8:00 -> 11:00
    % 18:00 -> 23:00
    % ------------------------------------------------------

    elseif (hour_day >= 8 && hour_day < 11) || ...
           (hour_day >= 18 && hour_day < 23)

        price = price_peak;

    %% -----------------------------------------------------
    % Normal period
    % ------------------------------------------------------

    else

        price = price_normal;

    end

    %% -----------------------------------------------------
    % Electricity cost
    % ------------------------------------------------------

    electricity_cost(i) = ...
        (W_total(i)/1000) * price;

end

%% =========================================================
% ANNUAL ELECTRICITY COST
% ==========================================================
annual_electricity_cost = ...
    sum(electricity_cost);

%% =========================================================
% HEATING REVENUE
% ==========================================================

annual_heating_revenue = ...
    sum(Q_heating/1000) * heating_price;

%% =========================================================
% NET PROFIT
% ==========================================================

annual_net_profit = annual_heating_revenue - annual_electricity_cost;

%% =========================================================
% STORE RESULTS
% ==========================================================

results.electricity_cost = ...
    electricity_cost;

results.annual_electricity_cost = ...
    annual_electricity_cost;

results.annual_heating_revenue = ...
    annual_heating_revenue;

results.annual_net_profit = ...
    annual_net_profit;

end