% Build and simulate Experiment 1: 4-bit PIPO Register in Simulink
% Saves model to exp1_pipo_register_sim.slx

outDir = fileparts(mfilename('fullpath'));
modelName = 'exp1_pipo_register_sim';
modelPath = fullfile(outDir, [modelName '.slx']);
if bdIsLoaded(modelName)
    close_system(modelName, 0);
end
if exist(modelPath, 'file')
    delete(modelPath);
end

load_system('simulink');
load_system('simulink_extras');

new_system(modelName);
open_system(modelName);

% Set solver to fixed-step discrete for clean digital simulation
set_param(modelName, 'SolverType', 'Fixed-step', ...
                     'Solver', 'FixedStepDiscrete', ...
                     'FixedStep', '0.1', ...
                     'StopTime', '2');

% Add Constant blocks for D1, D2, D3, D4 (Boolean)
dVals = [1 0 1 1];
xFF = [160 280 400 520];
for i = 1:4
    blk = sprintf('%s/D%d', modelName, i);
    add_block('simulink/Sources/Constant', blk, ...
        'Value', num2str(dVals(i)), ...
        'OutDataTypeStr', 'boolean', ...
        'Position', [xFF(i), 40, xFF(i)+40, 70]);
end

% Add CLR Constant block (Boolean)
add_block('simulink/Sources/Constant', [modelName '/CLR'], ...
    'Value', '1', ...
    'OutDataTypeStr', 'boolean', ...
    'Position', [40, 100, 80, 130]);

% Add Clock block from Simulink Extras
add_block('simulink_extras/Flip Flops/Clock', [modelName '/CLOCK'], ...
    'Position', [40, 160, 80, 195]);

% Add 4 D Flip-Flop blocks from Simulink Extras
for i = 1:4
    blk = sprintf('%s/DFF%d', modelName, i);
    add_block('simulink_extras/Flip Flops/D Flip-Flop', blk, ...
        'Position', [xFF(i)-10, 220, xFF(i)+50, 300]);
end

% Add Mux (4 inputs)
add_block('simulink/Signal Routing/Mux', [modelName '/MUX'], ...
    'Inputs', '4', ...
    'Position', [320, 355, 360, 415]);

% Add Display block
add_block('simulink/Sinks/Display', [modelName '/DISPLAY'], ...
    'Position', [440, 345, 530, 425]);

% Wire D1..D4 -> DFF1..DFF4 (port 1 = D)
% Wire CLOCK -> DFF1..DFF4 (port 2 = CLK)
% Wire CLR -> DFF1..DFF4 (port 3 = !CLR)
% Wire DFF1..DFF4 (port 1 = Q) -> MUX (ports 1..4)
for i = 1:4
    add_line(modelName, sprintf('D%d/1', i), sprintf('DFF%d/1', i), 'autorouting', 'on');
    add_line(modelName, 'CLOCK/1', sprintf('DFF%d/2', i), 'autorouting', 'on');
    add_line(modelName, 'CLR/1', sprintf('DFF%d/3', i), 'autorouting', 'on');
    add_line(modelName, sprintf('DFF%d/1', i), sprintf('MUX/%d', i), 'autorouting', 'on');
end

% Wire MUX -> DISPLAY and enable signal logging on MUX output port
add_line(modelName, 'MUX/1', 'DISPLAY/1', 'autorouting', 'on');
muxPorts = get_param([modelName '/MUX'], 'PortHandles');
set_param(muxPorts.Outport(1), 'DataLogging', 'on', ...
    'DataLoggingNameMode', 'Custom', 'DataLoggingName', 'Q_out');

set_param(modelName, 'SignalLogging', 'on', 'SignalLoggingName', 'logsout');
save_system(modelName, modelPath);

% Run verification across test vectors
test_cases = [
    1 0 1 1 1;   % 1011, CLR=1 (handout example 1)
    0 1 1 0 1;   % 0110, CLR=1 (handout example 2)
    0 0 0 0 1;   % 0000, CLR=1
    1 1 1 1 1;   % 1111, CLR=1
    1 0 0 1 1;   % 1001, CLR=1
    0 1 0 1 1;   % 0101, CLR=1
    1 0 1 1 0    % 1011, CLR=0 (Clear active)
];

fprintf('\n=== Simulink Simulation Results (exp1_pipo_register.slx) ===\n');
fprintf('%-6s | %-12s | %-5s | %-12s\n', 'S.No.', 'Input (D1-D4)', 'CLR', 'Output (Q1-Q4)');
fprintf('-------+--------------+-------+---------------\n');

for k = 1:size(test_cases, 1)
    for i = 1:4
        set_param(sprintf('%s/D%d', modelName, i), 'Value', num2str(test_cases(k, i)));
    end
    set_param([modelName '/CLR'], 'Value', num2str(test_cases(k, 5)));

    simOut = sim(modelName);
    sig = simOut.logsout.getElement('Q_out').Values.Data;
    qFinal = double(sig(end, :));
    expectedQ = test_cases(k, 1:4) * test_cases(k, 5);
    assert(isequal(qFinal, expectedQ), 'Exp 1 mismatch at case %d', k);

    fprintf('%-6d | %d  %d  %d  %d   | %-5d | %d  %d  %d  %d\n', ...
        k, test_cases(k,1), test_cases(k,2), test_cases(k,3), test_cases(k,4), ...
        test_cases(k,5), qFinal(1), qFinal(2), qFinal(3), qFinal(4));
end

% Restore default handout inputs (1011, CLR=1) and save
for i = 1:4
    set_param(sprintf('%s/D%d', modelName, i), 'Value', num2str(dVals(i)));
end
set_param([modelName '/CLR'], 'Value', '1');
save_system(modelName, modelPath);
close_system(modelName, 0);
fprintf('\nModel saved: %s\n', modelPath);
