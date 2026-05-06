clc;
clear;
close all;

%% ===============================
% GREEN HYDROGEN PLANT SIMULATION
% Advanced 24-Hour MATLAB Model
%% ===============================

% Time vector
t = 0:23;                 % hours
dt = 1;                   % timestep (hour)

%% System Parameters
eta = 0.70;               % electrolyzer efficiency
LHV = 33.3;               % kWh/kg hydrogen
Pmax = 250;               % max solar plant power (kW)

% Water consumption
water_ratio = 9;          % kg water per kg H2

% Hydrogen demand
H2_demand = 2.0;          % kg/h constant demand

% Storage tank
tank_max = 80;            % kg max capacity
tank(1) = 20;             % initial tank level

%% ===============================
% SOLAR POWER PROFILE
%% ===============================
Psolar = zeros(size(t));

for i = 1:length(t)
    if t(i) >= 6 && t(i) <= 18
        Psolar(i) = Pmax * sin(pi*(t(i)-6)/12);
    else
        Psolar(i) = 0;
    end
end

%% ===============================
% HYDROGEN PRODUCTION
%% ===============================
mH2 = (eta .* Psolar) ./ LHV;     % kg/h

%% ===============================
% WATER CONSUMPTION
%% ===============================
water_used = mH2 * water_ratio;   % kg/h ~ liters/h

%% ===============================
% STORAGE TANK BALANCE
%% ===============================
for i = 1:length(t)-1
    
    tank(i+1) = tank(i) + mH2(i) - H2_demand;
    
    % Limit tank capacity
    if tank(i+1) > tank_max
        tank(i+1) = tank_max;
    end
    
    if tank(i+1) < 0
        tank(i+1) = 0;
    end
end

%% ===============================
% DAILY TOTALS
%% ===============================
H2_daily = sum(mH2);
water_daily = sum(water_used);
unused_solar = sum(Psolar(mH2==0));

%% ===============================
% ECONOMICS
%% ===============================
electricity_cost = 0.05;      % €/kWh solar O&M estimate
water_cost = 0.002;           % €/kg water

energy_used = sum(Psolar);    % kWh/day
cost_energy = energy_used * electricity_cost;
cost_water = water_daily * water_cost;

total_cost = cost_energy + cost_water;

cost_per_kg = total_cost / H2_daily;

%% ===============================
% DISPLAY RESULTS
%% ===============================
fprintf('\n===== DAILY RESULTS =====\n');
fprintf('Total Hydrogen Produced   = %.2f kg/day\n', H2_daily);
fprintf('Total Water Used          = %.2f kg/day\n', water_daily);
fprintf('Energy Input              = %.2f kWh/day\n', energy_used);
fprintf('Final Tank Level          = %.2f kg\n', tank(end));
fprintf('Estimated Cost/kg H2      = %.2f Euro/kg\n', cost_per_kg);

%% ===============================
% PLOTS
%% ===============================

figure('Position',[100 100 900 700]);

subplot(4,1,1)
plot(t,Psolar,'LineWidth',2)
grid on
ylabel('kW')
title('Solar Power Input')

subplot(4,1,2)
bar(t,mH2)
grid on
ylabel('kg/h')
title('Hydrogen Production')

subplot(4,1,3)
stairs(t,tank,'LineWidth',2)
grid on
ylabel('kg')
title('Hydrogen Storage Tank')

subplot(4,1,4)
bar(t,water_used)
grid on
xlabel('Hour')
ylabel('kg/h')
title('Water Consumption')