%% 1. Process 25°C Data
% Calculate continuous SoC from Ah (Coulomb Counting)
min_ah25 = -1 * min(meas25.Ah);
soc25 = (meas25.Ah + min_ah25) / min_ah25;

% FIX: Changed .SOC to .SoC to match your table variable names
r0_25 = interp1(temp25.SoC, temp25.R0, soc25, 'linear', 'extrap');
r1_25 = interp1(temp25.SoC, temp25.R1, soc25, 'linear', 'extrap');
r2_25 = interp1(temp25.SoC, temp25.R2, soc25, 'linear', 'extrap');
c1_25 = interp1(temp25.SoC, temp25.C1, soc25, 'linear', 'extrap');
c2_25 = interp1(temp25.SoC, temp25.C2, soc25, 'linear', 'extrap');

% Combine into a block [Voltage, Current, Temp, R0, R1, R2, C1, C2, TargetSoC]
data25 = [meas25.Voltage, meas25.Current, ones(size(soc25))*25, r0_25, r1_25, r2_25, c1_25, c2_25, soc25];

%% 2. Process 0°C Data
min_ah0 = -1 * min(meas0.Ah);
soc0 = (meas0.Ah + min_ah0) / min_ah0;

r0_0 = interp1(temp0.SoC, temp0.R0, soc0, 'linear', 'extrap');
r1_0 = interp1(temp0.SoC, temp0.R1, soc0, 'linear', 'extrap');
r2_0 = interp1(temp0.SoC, temp0.R2, soc0, 'linear', 'extrap');
c1_0 = interp1(temp0.SoC, temp0.C1, soc0, 'linear', 'extrap');
c2_0 = interp1(temp0.SoC, temp0.C2, soc0, 'linear', 'extrap');

data0 = [meas0.Voltage, meas0.Current, ones(size(soc0))*0, r0_0, r1_0, r2_0, c1_0, c2_0, soc0];

%% 3. Process -10°C Data
min_ahn10 = -1 * min(measn10.Ah);
socn10 = (measn10.Ah + min_ahn10) / min_ahn10;

r0_n10 = interp1(tempn10.SoC, tempn10.R0, socn10, 'linear', 'extrap');
r1_n10 = interp1(tempn10.SoC, tempn10.R1, socn10, 'linear', 'extrap');
r2_n10 = interp1(tempn10.SoC, tempn10.R2, socn10, 'linear', 'extrap');
c1_n10 = interp1(tempn10.SoC, tempn10.C1, socn10, 'linear', 'extrap');
c2_n10 = interp1(tempn10.SoC, tempn10.C2, socn10, 'linear', 'extrap');

datan10 = [measn10.Voltage, measn10.Current, ones(size(socn10))*-10, r0_n10, r1_n10, r2_n10, c1_n10, c2_n10, socn10];

%% 4. Create Master Table for the ANN
MasterData = [data25; data0; datan10];
FinalTable = array2table(MasterData, 'VariableNames', ...
    {'Voltage', 'Current', 'Temp', 'R0', 'R1', 'R2', 'C1', 'C2', 'SoC'});

disp('Master Table Created successfully!');