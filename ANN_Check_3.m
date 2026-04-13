%% --- BMS Terminal: Raw Inputs to SoC Estimation ---

% 1. User Interface for Inputs
prompt = {'Voltage (V):', 'Current (A):', 'Temperature (°C):'};
dlgtitle = 'Sensor Measurements';
answer = inputdlg(prompt, dlgtitle, [1 50], {'3.7', '-1', '25'});

if isempty(answer), return; end

% Store the values you put in
User_V = str2double(answer{1});
User_I = str2double(answer{2});
User_T = str2double(answer{3});

% 2. Extraction Logic
% Find the closest match in the FinalTable database to find R and C
[~, idx] = min(abs(FinalTable.Voltage - User_V) + abs(FinalTable.Temp - User_T));

% Pull out the 2nd Order ECM parameters
R0_val = FinalTable.R0(idx);
R1_val = FinalTable.R1(idx);
R2_val = FinalTable.R2(idx);
C1_val = FinalTable.C1(idx);
C2_val = FinalTable.C2(idx);

% 3. ANN Execution
% Prepare vector: [V; I; T; R0; R1; R2; C1; C2]
bms_vector = [User_V; User_I; User_T; R0_val; R1_val; R2_val; C1_val; C2_val];
myNet = trainedSoCModel.Network;
final_SoC = myNet(bms_vector);

% 4. DISPLAY THE DATA
clc;
fprintf('========================================\n');
fprintf('       BMS INPUT MEASUREMENTS           \n');
fprintf('========================================\n');
fprintf('Voltage Input:     %.3f V\n', User_V);
fprintf('Current Input:     %.3f A\n', User_I);
fprintf('Temperature Input: %.1f °C\n', User_T);
fprintf('----------------------------------------\n');
fprintf('    DERIVED ECM PARAMETERS (PHYSICS)    \n');
fprintf('----------------------------------------\n');
fprintf('R0 (Ohmic):        %.6f Ω\n', R0_val);
fprintf('R1 (Polarization): %.6f Ω\n', R1_val);
fprintf('R2 (Diffusion):    %.6f Ω\n', R2_val);
fprintf('C1 (Capacitance):  %.2f F\n', C1_val);
fprintf('C2 (Capacitance):  %.2f F\n', C2_val);
fprintf('========================================\n');
fprintf('      FINAL AI ESTIMATION RESULT        \n');
fprintf('========================================\n');
fprintf('ESTIMATED SoC:     %.2f %%\n', final_SoC * 100);
fprintf('========================================\n');