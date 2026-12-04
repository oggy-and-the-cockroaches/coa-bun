% Experiment 3: Design and Implementation of Main Memory RAM and ROM using MATLAB Simulink
% Builds exp03_ram.slx and exp03_rom.slx and verifies RAM Write, RAM Read, and ROM Read.

outDir = fileparts(mfilename('fullpath'));
load_system('simulink');

%% ======================== PART A: 4x4 RAM ========================
ramName = 'exp03_ram';
ramPath = fullfile(outDir, [ramName '.slx']);
if bdIsLoaded(ramName), close_system(ramName, 0); end
if exist(ramPath, 'file'), delete(ramPath); end

new_system(ramName);
open_system(ramName);
set_param(ramName, 'SolverType', 'Fixed-step', ...
                   'Solver', 'FixedStepDiscrete', ...
                   'FixedStep', '0.1', ...
                   'StopTime', '1', ...
                   'SignalLogging', 'on', ...
                   'SignalLoggingName', 'logsout');

% Write Enable & Write Address A1, A0
add_block('simulink/Sources/Constant', [ramName '/WE'], ...
    'Value', '1', 'OutDataTypeStr', 'boolean', 'Position', [40, 40, 80, 70]);
add_block('simulink/Sources/Constant', [ramName '/A1'], ...
    'Value', '0', 'OutDataTypeStr', 'boolean', 'Position', [40, 100, 80, 130]);
add_block('simulink/Sources/Constant', [ramName '/A0'], ...
    'Value', '1', 'OutDataTypeStr', 'boolean', 'Position', [40, 160, 80, 190]);
add_block('simulink/Sources/Constant', [ramName '/New_data'], ...
    'Value', '[0 0 1 1]', 'Position', [220, 40, 310, 70]);

% NOT gates for A1' and A0'
add_block(sprintf('simulink/Logic and Bit\nOperations/Logical\nOperator'), [ramName '/NOT_A1'], ...
    'Operator', 'NOT', 'Position', [120, 130, 150, 160]);
add_block(sprintf('simulink/Logic and Bit\nOperations/Logical\nOperator'), [ramName '/NOT_A0'], ...
    'Operator', 'NOT', 'Position', [120, 190, 150, 220]);

% 4 3-input AND gates for 2-to-4 decoder gated by WE
yCells = [120, 210, 300, 390];
initRAM = {'[1 0 0 0]', '[0 0 0 0]', '[1 0 1 0]', '[1 1 1 1]'};
for c = 1:4
    andBlk = sprintf('%s/AND_Cell%d', ramName, c-1);
    add_block(sprintf('simulink/Logic and Bit\nOperations/Logical\nOperator'), andBlk, ...
        'Operator', 'AND', 'Inputs', '3', 'Position', [210, yCells(c), 250, yCells(c)+40]);
    cellBlk = sprintf('%s/RAM_CELL%d', ramName, c-1);
    add_block('simulink/Discrete/Enabled Delay', cellBlk, ...
        'DelayLength', '1', 'ShowEnablePort', 'on', ...
        'InitialCondition', initRAM{c}, ...
        'Position', [340, yCells(c)-10, 410, yCells(c)+45]);
end

% Read selection S1, S0 -> 2*S1 + S0
add_block('simulink/Sources/Constant', [ramName '/S1'], ...
    'Value', '0', 'Position', [450, 40, 490, 70]);
add_block('simulink/Sources/Constant', [ramName '/Const2'], ...
    'Value', '2', 'Position', [450, 90, 490, 120]);
add_block('simulink/Math Operations/Product', [ramName '/Prod'], ...
    'Position', [530, 55, 565, 95]);
add_block('simulink/Sources/Constant', [ramName '/S0'], ...
    'Value', '1', 'Position', [530, 130, 565, 160]);
add_block('simulink/Math Operations/Add', [ramName '/Add'], ...
    'Position', [600, 70, 635, 110]);

add_block(sprintf('simulink/Signal\nRouting/Multiport\nSwitch'), [ramName '/RAM_MUX'], ...
    'DataPortOrder', 'Zero-based contiguous', 'Inputs', '4', ...
    'Position', [680, 180, 740, 390]);
add_block('simulink/Sinks/Display', [ramName '/RAM_Display'], ...
    'Position', [790, 235, 880, 335]);

% Wire decoder
add_line(ramName, 'A1/1', 'NOT_A1/1', 'autorouting', 'on');
add_line(ramName, 'A0/1', 'NOT_A0/1', 'autorouting', 'on');

% Cell 0: ~A1 & ~A0 & WE
add_line(ramName, 'NOT_A1/1', 'AND_Cell0/1', 'autorouting', 'on');
add_line(ramName, 'NOT_A0/1', 'AND_Cell0/2', 'autorouting', 'on');
add_line(ramName, 'WE/1',     'AND_Cell0/3', 'autorouting', 'on');
% Cell 1: ~A1 & A0 & WE
add_line(ramName, 'NOT_A1/1', 'AND_Cell1/1', 'autorouting', 'on');
add_line(ramName, 'A0/1',     'AND_Cell1/2', 'autorouting', 'on');
add_line(ramName, 'WE/1',     'AND_Cell1/3', 'autorouting', 'on');
% Cell 2: A1 & ~A0 & WE
add_line(ramName, 'A1/1',     'AND_Cell2/1', 'autorouting', 'on');
add_line(ramName, 'NOT_A0/1', 'AND_Cell2/2', 'autorouting', 'on');
add_line(ramName, 'WE/1',     'AND_Cell2/3', 'autorouting', 'on');
% Cell 3: A1 & A0 & WE
add_line(ramName, 'A1/1',     'AND_Cell3/1', 'autorouting', 'on');
add_line(ramName, 'A0/1',     'AND_Cell3/2', 'autorouting', 'on');
add_line(ramName, 'WE/1',     'AND_Cell3/3', 'autorouting', 'on');

% Wire RAM cells & read MUX
add_line(ramName, 'S1/1', 'Prod/1', 'autorouting', 'on');
add_line(ramName, 'Const2/1', 'Prod/2', 'autorouting', 'on');
add_line(ramName, 'Prod/1', 'Add/1', 'autorouting', 'on');
add_line(ramName, 'S0/1', 'Add/2', 'autorouting', 'on');
add_line(ramName, 'Add/1', 'RAM_MUX/1', 'autorouting', 'on');

for c = 1:4
    add_line(ramName, 'New_data/1', sprintf('RAM_CELL%d/1', c-1), 'autorouting', 'on');
    add_line(ramName, sprintf('AND_Cell%d/1', c-1), sprintf('RAM_CELL%d/2', c-1), 'autorouting', 'on');
    add_line(ramName, sprintf('RAM_CELL%d/1', c-1), sprintf('RAM_MUX/%d', c+1), 'autorouting', 'on');
end
add_line(ramName, 'RAM_MUX/1', 'RAM_Display/1', 'autorouting', 'on');

ramPorts = get_param([ramName '/RAM_MUX'], 'PortHandles');
set_param(ramPorts.Outport(1), 'DataLogging', 'on', ...
    'DataLoggingNameMode', 'Custom', 'DataLoggingName', 'RAM_Out');
save_system(ramName, ramPath);

fprintf('\n=== Experiment 3a: RAM Write & Read Verification (Input = [0 0 1 1]) ===\n');
fprintf('WE | A1 | A0 | Enable Cell | Read (S1,S0) | Observed Output\n');
fprintf('---+----+----+-------------+--------------+----------------\n');
writeTests = [1 0 0; 1 0 1; 1 1 0; 1 1 1; 0 0 1];
expectedRAM = [0 0 1 1; 0 0 1 1; 0 0 1 1; 0 0 1 1; 0 0 0 0];
for k = 1:size(writeTests, 1)
    we = writeTests(k,1); a1 = writeTests(k,2); a0 = writeTests(k,3);
    set_param([ramName '/WE'], 'Value', num2str(we));
    set_param([ramName '/A1'], 'Value', num2str(a1));
    set_param([ramName '/A0'], 'Value', num2str(a0));
    set_param([ramName '/S1'], 'Value', num2str(a1));
    set_param([ramName '/S0'], 'Value', num2str(a0));
    simOut = sim(ramName);
    y = double(simOut.logsout.getElement('RAM_Out').Values.Data(end, :));
    assert(isequal(y, expectedRAM(k, :)), 'Exp 3a RAM mismatch at case %d', k);
    cellIdx = 2*a1 + a0;
    if we == 1, enStr = sprintf('Cell %d', cellIdx); else, enStr = 'None (Hold)'; end
    fprintf('%-2d | %-2d | %-2d | %-11s | (%d,%d)        | [%d %d %d %d]\n', ...
        we, a1, a0, enStr, a1, a0, y(1), y(2), y(3), y(4));
end
save_system(ramName, ramPath);
close_system(ramName, 0);

%% ======================== PART B: 4x4 ROM ========================
romName = 'exp03_rom';
romPath = fullfile(outDir, [romName '.slx']);
if bdIsLoaded(romName), close_system(romName, 0); end
if exist(romPath, 'file'), delete(romPath); end

new_system(romName);
open_system(romName);
set_param(romName, 'SolverType', 'Fixed-step', ...
                   'Solver', 'FixedStepDiscrete', ...
                   'FixedStep', '0.1', ...
                   'StopTime', '1', ...
                   'ArrayLayout', 'Row-major', ...
                   'SignalLogging', 'on', ...
                   'SignalLoggingName', 'logsout');

add_block('simulink/Sources/Constant', [romName '/A1'], ...
    'Value', '1', 'Position', [40, 40, 80, 70]);
add_block('simulink/Sources/Constant', [romName '/Const2'], ...
    'Value', '2', 'Position', [40, 95, 80, 125]);
add_block('simulink/Math Operations/Product', [romName '/Product'], ...
    'Position', [130, 55, 170, 95]);
add_block('simulink/Sources/Constant', [romName '/A0'], ...
    'Value', '0', 'Position', [130, 140, 170, 170]);
add_block('simulink/Math Operations/Add', [romName '/Add'], ...
    'Position', [220, 75, 260, 115]);

add_block(sprintf('simulink/Lookup\nTables/Direct Lookup\nTable (n-D)'), [romName '/ROM_Table'], ...
    'NumberOfTableDimensions', '2', ...
    'InputsSelectThisObjectFromTable', 'Vector', ...
    'Table', '[1 0 0 0; 1 0 0 1; 1 0 1 0; 1 0 1 1].''', ...
    'Position', [320, 65, 400, 125]);
add_block('simulink/Sinks/Display', [romName '/Display'], ...
    'Position', [460, 55, 550, 135]);

add_line(romName, 'A1/1', 'Product/1', 'autorouting', 'on');
add_line(romName, 'Const2/1', 'Product/2', 'autorouting', 'on');
add_line(romName, 'Product/1', 'Add/1', 'autorouting', 'on');
add_line(romName, 'A0/1', 'Add/2', 'autorouting', 'on');
add_line(romName, 'Add/1', 'ROM_Table/1', 'autorouting', 'on');
add_line(romName, 'ROM_Table/1', 'Display/1', 'autorouting', 'on');

romPorts = get_param([romName '/ROM_Table'], 'PortHandles');
set_param(romPorts.Outport(1), 'DataLogging', 'on', ...
    'DataLoggingNameMode', 'Custom', 'DataLoggingName', 'ROM_Out');
save_system(romName, romPath);

fprintf('\n=== Experiment 3b: ROM Read Verification ===\n');
fprintf('A1 | A0 | Address | ROM Cell | Output\n');
fprintf('---+----+---------+----------+----------------\n');
romCases = [0 0; 0 1; 1 0; 1 1];
expectedROM = [1 0 0 0; 1 0 0 1; 1 0 1 0; 1 0 1 1];
for k = 1:4
    set_param([romName '/A1'], 'Value', num2str(romCases(k,1)));
    set_param([romName '/A0'], 'Value', num2str(romCases(k,2)));
    simOut = sim(romName);
    y = double(simOut.logsout.getElement('ROM_Out').Values.Data(end, :));
    assert(isequal(y, expectedROM(k, :)), 'Exp 3b ROM mismatch at case %d', k);
    addr = 2*romCases(k,1) + romCases(k,2);
    fprintf('%-2d | %-2d | %-7d | ROM %-4d | [%d %d %d %d]\n', ...
        romCases(k,1), romCases(k,2), addr, addr, y(1), y(2), y(3), y(4));
end
save_system(romName, romPath);
close_system(romName, 0);
fprintf('Saved: %s and %s\n', ramPath, romPath);
