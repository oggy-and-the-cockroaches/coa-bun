% Experiment 2: Design and Implementation of a Common Bus System using MATLAB Simulink
% Builds exp02_common_bus_system.slx and verifies all (S1, S0) combinations.

outDir = fileparts(mfilename('fullpath'));
modelName = 'exp02_common_bus_system';
modelPath = fullfile(outDir, [modelName '.slx']);

if bdIsLoaded(modelName), close_system(modelName, 0); end
if exist(modelPath, 'file'), delete(modelPath); end

load_system('simulink');
new_system(modelName);
open_system(modelName);

set_param(modelName, 'SolverType', 'Fixed-step', ...
                     'Solver', 'FixedStepDiscrete', ...
                     'FixedStep', '0.1', ...
                     'StopTime', '1', ...
                     'SignalLogging', 'on', ...
                     'SignalLoggingName', 'logsout');

% Selection lines S1, S0 and constant 2
add_block('simulink/Sources/Constant', [modelName '/S1'], ...
    'Value', '1', 'Position', [40, 40, 80, 70]);
add_block('simulink/Sources/Constant', [modelName '/Const2'], ...
    'Value', '2', 'Position', [40, 95, 80, 125]);
add_block('simulink/Math Operations/Product', [modelName '/PRODUCT'], ...
    'Position', [130, 55, 170, 95]);
add_block('simulink/Sources/Constant', [modelName '/S0'], ...
    'Value', '0', 'Position', [130, 140, 170, 170]);
add_block('simulink/Math Operations/Add', [modelName '/ADD'], ...
    'Position', [220, 75, 260, 115]);

% Four 4-bit registers A, B, C, D
add_block('simulink/Sources/Constant', [modelName '/A'], ...
    'Value', '[1 0 1 1]', 'Position', [130, 210, 210, 240]);
add_block('simulink/Sources/Constant', [modelName '/B'], ...
    'Value', '[1 0 0 1]', 'Position', [130, 265, 210, 295]);
add_block('simulink/Sources/Constant', [modelName '/C'], ...
    'Value', '[1 0 0 0]', 'Position', [130, 320, 210, 350]);
add_block('simulink/Sources/Constant', [modelName '/D'], ...
    'Value', '[0 0 1 1]', 'Position', [130, 375, 210, 405]);

% Multiport Switch (Zero-based contiguous, 4 data ports)
add_block(sprintf('simulink/Signal\nRouting/Multiport\nSwitch'), [modelName '/MULTIPORT_SWITCH'], ...
    'DataPortOrder', 'Zero-based contiguous', ...
    'Inputs', '4', ...
    'Position', [320, 180, 380, 400]);

% Display
add_block('simulink/Sinks/Display', [modelName '/DISPLAY'], ...
    'Position', [450, 240, 540, 340]);

% Wiring
add_line(modelName, 'S1/1', 'PRODUCT/1', 'autorouting', 'on');
add_line(modelName, 'Const2/1', 'PRODUCT/2', 'autorouting', 'on');
add_line(modelName, 'PRODUCT/1', 'ADD/1', 'autorouting', 'on');
add_line(modelName, 'S0/1', 'ADD/2', 'autorouting', 'on');
add_line(modelName, 'ADD/1', 'MULTIPORT_SWITCH/1', 'autorouting', 'on');
add_line(modelName, 'A/1', 'MULTIPORT_SWITCH/2', 'autorouting', 'on');
add_line(modelName, 'B/1', 'MULTIPORT_SWITCH/3', 'autorouting', 'on');
add_line(modelName, 'C/1', 'MULTIPORT_SWITCH/4', 'autorouting', 'on');
add_line(modelName, 'D/1', 'MULTIPORT_SWITCH/5', 'autorouting', 'on');
add_line(modelName, 'MULTIPORT_SWITCH/1', 'DISPLAY/1', 'autorouting', 'on');

% Log Multiport Switch output
mpPorts = get_param([modelName '/MULTIPORT_SWITCH'], 'PortHandles');
set_param(mpPorts.Outport(1), 'DataLogging', 'on', ...
    'DataLoggingNameMode', 'Custom', 'DataLoggingName', 'Bus_Out');

save_system(modelName, modelPath);

% Verify all 4 combinations
cases = [0 0; 0 1; 1 0; 1 1];
expectedBus = [1 0 1 1; 1 0 0 1; 1 0 0 0; 0 0 1 1];
regNames = {'A', 'B', 'C', 'D'};
fprintf('\n=== Experiment 2: Common Bus System ===\n');
fprintf('%-4s | %-3s | %-3s | %-7s | %-8s | %-15s\n', ...
    'S.No', 'S1', 'S0', 'Address', 'Register', 'Common Bus Out');
fprintf('-----+-----+-----+---------+----------+----------------\n');

for k = 1:4
    set_param([modelName '/S1'], 'Value', num2str(cases(k,1)));
    set_param([modelName '/S0'], 'Value', num2str(cases(k,2)));
    simOut = sim(modelName);
    y = double(simOut.logsout.getElement('Bus_Out').Values.Data(end, :));
    assert(isequal(y, expectedBus(k, :)), 'Exp 2 bus mismatch for case %d', k);
    addr = 2*cases(k,1) + cases(k,2);
    fprintf('%-4d | %-3d | %-3d | %-7d | %-8s | [%d %d %d %d]\n', ...
        k, cases(k,1), cases(k,2), addr, regNames{k}, y(1), y(2), y(3), y(4));
end

% Restore handout example S1=1, S0=0 and save
set_param([modelName '/S1'], 'Value', '1');
set_param([modelName '/S0'], 'Value', '0');
save_system(modelName, modelPath);
close_system(modelName, 0);
fprintf('Saved: %s\n', modelPath);
