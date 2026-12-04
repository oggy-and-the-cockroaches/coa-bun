% Experiment 7: Design and Implementation of Arithmetic Logic Unit (ALU) using MATLAB Simulink
% Builds exp07_alu.slx and verifies all 8 ALU operations (S2 S1 S0 = 000..111).

outDir = fileparts(mfilename('fullpath'));
modelName = 'exp07_alu';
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

% Selection inputs S2, S1, S0 -> 4*S2 + 2*S1 + S0
add_block('simulink/Sources/Constant', [modelName '/S2'], ...
    'Value', '1', 'Position', [40, 40, 80, 70]);
add_block('simulink/Sources/Constant', [modelName '/Const4'], ...
    'Value', '4', 'Position', [40, 85, 80, 115]);
add_block('simulink/Math Operations/Product', [modelName '/Prod4'], ...
    'Position', [120, 50, 155, 90]);

add_block('simulink/Sources/Constant', [modelName '/S1'], ...
    'Value', '1', 'Position', [40, 140, 80, 170]);
add_block('simulink/Sources/Constant', [modelName '/Const2'], ...
    'Value', '2', 'Position', [40, 185, 80, 215]);
add_block('simulink/Math Operations/Product', [modelName '/Prod2'], ...
    'Position', [120, 150, 155, 190]);

add_block('simulink/Sources/Constant', [modelName '/S0'], ...
    'Value', '0', 'Position', [120, 225, 155, 255]);
add_block('simulink/Math Operations/Add', [modelName '/Sel_Add'], ...
    'Inputs', '+++', 'Position', [210, 120, 245, 190]);

% Input Operands A = 4, B = 3 (uint8)
add_block('simulink/Sources/Constant', [modelName '/A'], ...
    'Value', '4', 'OutDataTypeStr', 'uint8', 'Position', [300, 40, 340, 70]);
add_block('simulink/Sources/Constant', [modelName '/B'], ...
    'Value', '3', 'OutDataTypeStr', 'uint8', 'Position', [460, 40, 500, 70]);

% 4 Bitwise Logical Blocks
bitBlk = sprintf('simulink/Logic and Bit\nOperations/Bitwise\nOperator');
add_block(bitBlk, [modelName '/Bitwise_AND'], ...
    'logicop', 'AND', 'UseBitMask', 'off', 'NumInputPorts', '2', ...
    'Position', [290, 130, 335, 175]);
add_block(bitBlk, [modelName '/Bitwise_OR'], ...
    'logicop', 'OR', 'UseBitMask', 'off', 'NumInputPorts', '2', ...
    'Position', [360, 130, 405, 175]);
add_block(bitBlk, [modelName '/Bitwise_XOR'], ...
    'logicop', 'XOR', 'UseBitMask', 'off', 'NumInputPorts', '2', ...
    'Position', [430, 130, 475, 175]);
add_block(bitBlk, [modelName '/Bitwise_NOT'], ...
    'logicop', 'NOT', 'UseBitMask', 'off', 'NumInputPorts', '1', ...
    'Position', [500, 130, 545, 175]);

% 4 Arithmetic Blocks
add_block('simulink/Math Operations/Add', [modelName '/Addition'], ...
    'Inputs', '++', 'Position', [570, 130, 610, 175]);
add_block('simulink/Math Operations/Add', [modelName '/Subtraction'], ...
    'Inputs', '+-', 'Position', [635, 130, 675, 175]);
add_block('simulink/Math Operations/Product', [modelName '/Multiplication'], ...
    'Inputs', '**', 'Position', [700, 130, 740, 175]);
add_block('simulink/Math Operations/Divide', [modelName '/Division'], ...
    'Inputs', '*/', 'Position', [765, 130, 805, 175]);

% Multiport Switch (8 data ports, Zero-based contiguous)
add_block(sprintf('simulink/Signal\nRouting/Multiport\nSwitch'), [modelName '/ALU_MUX'], ...
    'DataPortOrder', 'Zero-based contiguous', 'Inputs', '8', ...
    'Position', [480, 260, 560, 470]);

add_block('simulink/Sinks/Display', [modelName '/Display'], ...
    'Format', 'binary (Stored Integer)', ...
    'Position', [640, 340, 780, 390]);

% Wiring selection logic
add_line(modelName, 'S2/1', 'Prod4/1', 'autorouting', 'on');
add_line(modelName, 'Const4/1', 'Prod4/2', 'autorouting', 'on');
add_line(modelName, 'S1/1', 'Prod2/1', 'autorouting', 'on');
add_line(modelName, 'Const2/1', 'Prod2/2', 'autorouting', 'on');
add_line(modelName, 'Prod4/1', 'Sel_Add/1', 'autorouting', 'on');
add_line(modelName, 'Prod2/1', 'Sel_Add/2', 'autorouting', 'on');
add_line(modelName, 'S0/1', 'Sel_Add/3', 'autorouting', 'on');
add_line(modelName, 'Sel_Add/1', 'ALU_MUX/1', 'autorouting', 'on');

% Wiring A and B to operations
op2 = {'Bitwise_AND', 'Bitwise_OR', 'Bitwise_XOR', 'Addition', 'Subtraction', 'Multiplication', 'Division'};
for i = 1:numel(op2)
    add_line(modelName, 'A/1', [op2{i} '/1'], 'autorouting', 'on');
    add_line(modelName, 'B/1', [op2{i} '/2'], 'autorouting', 'on');
end
add_line(modelName, 'A/1', 'Bitwise_NOT/1', 'autorouting', 'on');

% Wiring operations to Multiport Switch (ports 2..9)
opsAll = {'Bitwise_AND', 'Bitwise_OR', 'Bitwise_XOR', 'Bitwise_NOT', ...
          'Addition', 'Subtraction', 'Multiplication', 'Division'};
for i = 1:numel(opsAll)
    add_line(modelName, [opsAll{i} '/1'], sprintf('ALU_MUX/%d', i+1), 'autorouting', 'on');
end
add_line(modelName, 'ALU_MUX/1', 'Display/1', 'autorouting', 'on');

aluPorts = get_param([modelName '/ALU_MUX'], 'PortHandles');
set_param(aluPorts.Outport(1), 'DataLogging', 'on', ...
    'DataLoggingNameMode', 'Custom', 'DataLoggingName', 'ALU_Out');

save_system(modelName, modelPath);

% Test all 8 combinations (000..111)
opNames = {'AND', 'OR', 'XOR', 'NOT', 'Addition', 'Subtraction', 'Multiplication', 'Division'};
expectedALU = [0, 7, 7, 251, 7, 1, 12, 1];
fprintf('\n=== Experiment 7: ALU Verification (A = 4, B = 3) ===\n');
fprintf('S2 | S1 | S0 | Addr | Operation      | Decimal | 8-bit Binary\n');
fprintf('---+----+----+------+----------------+---------+-------------\n');
for addr = 0:7
    s2 = bitget(addr, 3);
    s1 = bitget(addr, 2);
    s0 = bitget(addr, 1);
    set_param([modelName '/S2'], 'Value', num2str(s2));
    set_param([modelName '/S1'], 'Value', num2str(s1));
    set_param([modelName '/S0'], 'Value', num2str(s0));
    simOut = sim(modelName);
    val = double(simOut.logsout.getElement('ALU_Out').Values.Data(end));
    assert(val == expectedALU(addr + 1), 'Exp 7 ALU mismatch at opcode %d', addr);
    fprintf('%-2d | %-2d | %-2d | %-4d | %-14s | %-7d | %s\n', ...
        s2, s1, s0, addr, opNames{addr+1}, val, dec2bin(val, 8));
end

% Restore handout example S2=1, S1=1, S0=0 (Multiplication: 4*3=12)
set_param([modelName '/S2'], 'Value', '1');
set_param([modelName '/S1'], 'Value', '1');
set_param([modelName '/S0'], 'Value', '0');
save_system(modelName, modelPath);
close_system(modelName, 0);
fprintf('Saved: %s\n', modelPath);
