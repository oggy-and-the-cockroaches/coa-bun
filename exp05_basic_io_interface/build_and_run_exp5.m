% Experiment 5: Design and Implementation of Basic I/O Interface using MATLAB Simulink
% Builds exp05_basic_io_interface.slx and verifies address decoding, data bus, and control enable.

outDir = fileparts(mfilename('fullpath'));
modelName = 'exp05_basic_io_interface';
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

% Address Bus: A1, A0 -> 2*A1 + A0
add_block('simulink/Sources/Constant', [modelName '/A1'], ...
    'Value', '0', 'Position', [40, 40, 80, 70]);
add_block('simulink/Sources/Constant', [modelName '/Const2'], ...
    'Value', '2', 'Position', [40, 90, 80, 120]);
add_block('simulink/Math Operations/Product', [modelName '/Product'], ...
    'Position', [130, 50, 170, 90]);
add_block('simulink/Sources/Constant', [modelName '/A0'], ...
    'Value', '1', 'Position', [130, 130, 170, 160]);
add_block('simulink/Math Operations/Add', [modelName '/ADD'], ...
    'Position', [220, 65, 260, 105]);

% Control input
add_block('simulink/Sources/Constant', [modelName '/Control_input'], ...
    'Value', '1', 'OutDataTypeStr', 'boolean', 'Position', [40, 200, 100, 230]);

% 4 I/O Data Constants
add_block('simulink/Sources/Constant', [modelName '/IO_1'], ...
    'Value', '[1 1 0 0]', 'Position', [130, 280, 210, 310]);
add_block('simulink/Sources/Constant', [modelName '/IO_2'], ...
    'Value', '[0 0 1 1]', 'Position', [130, 330, 210, 360]);
add_block('simulink/Sources/Constant', [modelName '/IO_3'], ...
    'Value', '[1 0 1 0]', 'Position', [130, 380, 210, 410]);
add_block('simulink/Sources/Constant', [modelName '/IO_4'], ...
    'Value', '[0 1 0 1]', 'Position', [130, 430, 210, 460]);

% Multiport Switch 1 (Data Bus)
add_block(sprintf('simulink/Signal\nRouting/Multiport\nSwitch'), [modelName '/Multiport_Switch_1'], ...
    'DataPortOrder', 'Zero-based contiguous', 'Inputs', '4', ...
    'Position', [270, 270, 330, 460]);

% 4 Compare To Constant blocks (Address Decoder)
yCmp = [110, 165, 220, 275];
for i = 1:4
    cmpBlk = sprintf('%s/IO_%d_Select', modelName, i);
    add_block(sprintf('simulink/Logic and Bit\nOperations/Compare\nTo Constant'), cmpBlk, ...
        'relop', '==', 'const', num2str(i-1), ...
        'Position', [390, yCmp(i), 450, yCmp(i)+30]);
end

% Multiport Switch 2 (Device Select)
add_block(sprintf('simulink/Signal\nRouting/Multiport\nSwitch'), [modelName '/Multiport_Switch_2'], ...
    'DataPortOrder', 'Zero-based contiguous', 'Inputs', '4', ...
    'Position', [510, 80, 570, 290]);

% AND Gate
add_block(sprintf('simulink/Logic and Bit\nOperations/Logical\nOperator'), [modelName '/AND_Gate'], ...
    'Operator', 'AND', 'Inputs', '2', ...
    'Position', [620, 175, 660, 215]);

% Enabled Subsystem
add_block(sprintf('simulink/Ports &\nSubsystems/Enabled\nSubsystem'), [modelName '/Enabled_Subsystem'], ...
    'Position', [710, 290, 800, 360]);
set_param([modelName '/Enabled_Subsystem/Out1'], 'OutputWhenDisabled', 'reset', ...
    'InitialOutput', '[0 0 0 0]');

% Display
add_block('simulink/Sinks/Display', [modelName '/Display'], ...
    'Position', [850, 280, 940, 370]);

% Wiring
add_line(modelName, 'A1/1', 'Product/1', 'autorouting', 'on');
add_line(modelName, 'Const2/1', 'Product/2', 'autorouting', 'on');
add_line(modelName, 'Product/1', 'ADD/1', 'autorouting', 'on');
add_line(modelName, 'A0/1', 'ADD/2', 'autorouting', 'on');

add_line(modelName, 'ADD/1', 'Multiport_Switch_1/1', 'autorouting', 'on');
add_line(modelName, 'IO_1/1', 'Multiport_Switch_1/2', 'autorouting', 'on');
add_line(modelName, 'IO_2/1', 'Multiport_Switch_1/3', 'autorouting', 'on');
add_line(modelName, 'IO_3/1', 'Multiport_Switch_1/4', 'autorouting', 'on');
add_line(modelName, 'IO_4/1', 'Multiport_Switch_1/5', 'autorouting', 'on');

add_line(modelName, 'ADD/1', 'Multiport_Switch_2/1', 'autorouting', 'on');
for i = 1:4
    add_line(modelName, 'ADD/1', sprintf('IO_%d_Select/1', i), 'autorouting', 'on');
    add_line(modelName, sprintf('IO_%d_Select/1', i), sprintf('Multiport_Switch_2/%d', i+1), 'autorouting', 'on');
end

add_line(modelName, 'Multiport_Switch_2/1', 'AND_Gate/1', 'autorouting', 'on');
add_line(modelName, 'Control_input/1', 'AND_Gate/2', 'autorouting', 'on');
add_line(modelName, 'AND_Gate/1', 'Enabled_Subsystem/Enable', 'autorouting', 'on');
add_line(modelName, 'Multiport_Switch_1/1', 'Enabled_Subsystem/1', 'autorouting', 'on');
add_line(modelName, 'Enabled_Subsystem/1', 'Display/1', 'autorouting', 'on');

esPorts = get_param([modelName '/Enabled_Subsystem'], 'PortHandles');
set_param(esPorts.Outport(1), 'DataLogging', 'on', ...
    'DataLoggingNameMode', 'Custom', 'DataLoggingName', 'IO_Out');

save_system(modelName, modelPath);

% Test cases
tests = {
    0, 0, '[1 1 0 0]', 1;
    0, 1, '[0 0 1 1]', 1;
    1, 0, '[1 0 1 0]', 1;
    1, 1, '[0 1 0 1]', 1;
    0, 1, '[1 1 1 0]', 1;
    0, 1, '[1 1 1 0]', 0;
};

fprintf('\n=== Experiment 5: Basic I/O Interface ===\n');
fprintf('S.No | A1 | A0 | Data Input  | Control | Output Display\n');
fprintf('-----+----+----+-------------+---------+----------------\n');
expectedIO = {
    [1 1 0 0];
    [0 0 1 1];
    [1 0 1 0];
    [0 1 0 1];
    [1 1 1 0];
    [0 0 0 0];
};
for k = 1:size(tests, 1)
    set_param([modelName '/A1'], 'Value', num2str(tests{k,1}));
    set_param([modelName '/A0'], 'Value', num2str(tests{k,2}));
    if k >= 5
        set_param([modelName '/IO_2'], 'Value', tests{k,3});
    end
    set_param([modelName '/Control_input'], 'Value', num2str(tests{k,4}));
    simOut = sim(modelName);
    y = double(simOut.logsout.getElement('IO_Out').Values.Data(end, :));
    assert(isequal(y, expectedIO{k}), 'Exp 5 I/O mismatch at case %d', k);
    fprintf('%-4d | %-2d | %-2d | %-11s | %-7d | [%d %d %d %d]\n', ...
        k, tests{k,1}, tests{k,2}, tests{k,3}, tests{k,4}, y(1), y(2), y(3), y(4));
end

% Restore defaults (A1=0, A0=1, IO_2=[0 0 1 1], Control=1)
set_param([modelName '/A1'], 'Value', '0');
set_param([modelName '/A0'], 'Value', '1');
set_param([modelName '/IO_2'], 'Value', '[0 0 1 1]');
set_param([modelName '/Control_input'], 'Value', '1');
save_system(modelName, modelPath);
close_system(modelName, 0);
fprintf('Saved: %s\n', modelPath);
