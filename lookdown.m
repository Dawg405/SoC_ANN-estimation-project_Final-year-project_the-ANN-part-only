%% Battery Parameter Lookup & Validation Tool
clear; clc;

% --- 1. CONFIGURATION ---
% Define the filenames and the temperatures they represent
file_names = {'temp_n10.xlsx', 'temp_0.xlsx', 'temp_25.xlsx'};
temps = [-10, 0, 25];
param_names = {'R0', 'R1', 'R2', 'C1', 'C2'};

% --- 2. DATA LOADING & STANDARDIZATION ---
% We create a standard SoC grid (0 to 1) to ensure all tables match dimensions
soc_std = (0:0.01:1)'; 
num_params = length(param_names);
full_data = zeros(length(soc_std), length(temps), num_params);

fprintf('Loading and processing files...\n');

for t = 1:length(file_names)
    try
        % Read matrix (Assumes Col 1 = SoC, Col 2-6 = R0, R1, R2, C1, C2)
        raw_data = readmatrix(file_names{t});
        f_soc = raw_data(:, 1);
        
        for p = 1:num_params
            % Interpolate each parameter onto the standard 0-1 SoC grid
            % This prevents the "Dimensions inconsistent" error
            full_data(:, t, p) = interp1(f_soc, raw_data(:, p+1), soc_std, 'linear', 'extrap');
        end
    catch ME
        error('Error loading %s: %s', file_names{t}, ME.message);
    end
end

% --- 3. INTERACTIVE USER INPUT ---
prompt = {'Enter Temperature (°C):', 'Enter SoC (0 to 1):'};
dlgtitle = 'Battery Parameter Lookup';
dims = [1 45];
definput = {'17', '0.25'}; % Your previous test values
answer = inputdlg(prompt, dlgtitle, dims, definput);

if isempty(answer), return; end % Exit if user cancels

input_temp = str2double(answer{1});
input_soc  = str2double(answer{2});

% --- 4. 2D INTERPOLATION ---
results = struct();
fprintf('\n==========================================\n');
fprintf('RESULTS FOR: Temp = %.1f°C, SoC = %.2f\n', input_temp, input_soc);
fprintf('==========================================\n');

for i = 1:num_params
    % interp2(X, Y, V, queryX, queryY)
    val = interp2(temps, soc_std, full_data(:,:,i), input_temp, input_soc, 'linear');
    results.(param_names{i}) = val;
    fprintf('%-3s : %12.6f\n', param_names{i}, val);
end

% --- 5. AUTOMATIC SANITY CHECK ---
fprintf('\n--- Physical Reasonability Check ---\n');
warnings_found = false;

% Check if R2 is too high (usually R < 1 Ohm for cells)
if results.R2 > 1.0
    fprintf('(!) ALERT: R2 is very high (%.2f Ohms). Check if Excel units are mOhms.\n', results.R2);
    warnings_found = true;
end

% Check if C1 is too low (usually C > 10 Farads for batteries)
if results.C1 < 1.0
    fprintf('(!) ALERT: C1 is very low (%.4f F). Check if Excel units are kF or if Col 4/5 are swapped.\n', results.C1);
    warnings_found = true;
end

if ~warnings_found
    fprintf('Data looks within typical Lithium-ion ranges.\n');
end
fprintf('==========================================\n');

% --- 6. VISUALIZATION (Optional) ---
% Shows where your point sits on the R0 surface
figure('Color', 'w');
[T_grid, S_grid] = meshgrid(temps, soc_std);
surf(T_grid, S_grid, full_data(:,:,1), 'EdgeColor', 'none', 'FaceAlpha', 0.7);
hold on;
plot3(input_temp, input_soc, results.R0, 'ro', 'MarkerSize', 10, 'LineWidth', 3);
xlabel('Temperature (°C)'); ylabel('SoC'); zlabel('R0 (Ohms)');
title('R0 Parameter Map (Red Dot = Your Input)');
colorbar; view(45, 30);