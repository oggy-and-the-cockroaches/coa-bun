% Experiment 6: Interrupt-Driven I/O using Software Polling in MATLAB Simulink
% Builds exp06_interrupt_driven_io.slx and verifies Common_IRQ, ISR_Active, Polling, and ACKs.

outDir = fileparts(mfilename('fullpath'));
modelName = 'exp06_interrupt_driven_io';
modelPath = fullfile(outDir, [modelName '.slx']);

if bdIsLoaded(modelName), close_system(modelName, 0); end
if exist(modelPath, 'file'), delete(modelPath); end

load_system('simulink');
new_system(modelName);
open_system(modelName);

set_param(modelName, 'SolverType', 'Fixed-step', ...
                     'Solver', 'FixedStepDiscrete', ...
                     'FixedStep', '0.01', ...
                     'StopTime', '12', ...
                     'SignalLogging', 'on', ...
                     'SignalLoggingName', 'logsout');

% Device status Pulse Generators (Amplitude=1, Period=12, Width=10%, PhaseDelay=2,4,6)
phases = [2 4 6];
yDev = [40, 150, 260];
for i = 1:3
    add_block('simulink/Sources/Pulse Generator', sprintf('%s/D%d_Status', modelName, i), ...
        'PulseType', 'Time based', 'Amplitude', '1', 'Period', '12', ...
        'PulseWidth', '10', 'PhaseDelay', num2str(phases(i)), ...
        'Position', [40, yDev(i), 90, yDev(i)+40]);
end

% 3-input OR -> Common_IRQ
add_block(sprintf('simulink/Logic and Bit\nOperations/Logical\nOperator'), [modelName '/OR_IRQ'], ...
    'Operator', 'OR', 'Inputs', '3', 'Position', [170, 140, 210, 200]);

% CPU ISR Switch
add_block('simulink/Sources/Constant', [modelName '/Interrupt_Service'], ...
    'Value', '1', 'Position', [210, 80, 245, 105]);
add_block('simulink/Sources/Constant', [modelName '/Normal_Operation'], ...
    'Value', '0', 'Position', [210, 225, 245, 250]);
add_block(sprintf('simulink/Signal\nRouting/Switch'), [modelName '/ISR_Switch'], ...
    'Criteria', 'u2 >= Threshold', 'Threshold', '0.5', ...
    'Position', [290, 130, 340, 210]);

% Polling Pulse Generators (Amplitude=1, Period=12, Width=5%, PhaseDelay=2,4,6)
yPoll = [60, 180, 300];
for i = 1:3
    add_block('simulink/Sources/Pulse Generator', sprintf('%s/Poll_D%d', modelName, i), ...
        'PulseType', 'Time based', 'Amplitude', '1', 'Period', '12', ...
        'PulseWidth', '5', 'PhaseDelay', num2str(phases(i)), ...
        'Position', [400, yPoll(i)+30, 450, yPoll(i)+70]);

    add_block(sprintf('simulink/Logic and Bit\nOperations/Logical\nOperator'), ...
        sprintf('%s/AND_D%d', modelName, i), ...
        'Operator', 'AND', 'Inputs', '3', ...
        'Position', [520, yPoll(i), 560, yPoll(i)+60]);

    add_block('simulink/Sinks/Display', sprintf('%s/ACK%d_Display', modelName, i), ...
        'Position', [640, yPoll(i)+10, 710, yPoll(i)+50]);
end

% Scope to observe waveforms
add_block('simulink/Sinks/Scope', [modelName '/Waveforms'], ...
    'NumInputPorts', '5', 'Position', [650, 380, 700, 460]);

% Wiring
add_line(modelName, 'D1_Status/1', 'OR_IRQ/1', 'autorouting', 'on');
add_line(modelName, 'D2_Status/1', 'OR_IRQ/2', 'autorouting', 'on');
add_line(modelName, 'D3_Status/1', 'OR_IRQ/3', 'autorouting', 'on');

add_line(modelName, 'Interrupt_Service/1', 'ISR_Switch/1', 'autorouting', 'on');
add_line(modelName, 'OR_IRQ/1',            'ISR_Switch/2', 'autorouting', 'on');
add_line(modelName, 'Normal_Operation/1',  'ISR_Switch/3', 'autorouting', 'on');

for i = 1:3
    add_line(modelName, 'ISR_Switch/1',               sprintf('AND_D%d/1', i), 'autorouting', 'on');
    add_line(modelName, sprintf('Poll_D%d/1', i),     sprintf('AND_D%d/2', i), 'autorouting', 'on');
    add_line(modelName, sprintf('D%d_Status/1', i),   sprintf('AND_D%d/3', i), 'autorouting', 'on');
    add_line(modelName, sprintf('AND_D%d/1', i),      sprintf('ACK%d_Display/1', i), 'autorouting', 'on');
end

add_line(modelName, 'OR_IRQ/1',     'Waveforms/1', 'autorouting', 'on');
add_line(modelName, 'ISR_Switch/1', 'Waveforms/2', 'autorouting', 'on');
add_line(modelName, 'AND_D1/1',     'Waveforms/3', 'autorouting', 'on');
add_line(modelName, 'AND_D2/1',     'Waveforms/4', 'autorouting', 'on');
add_line(modelName, 'AND_D3/1',     'Waveforms/5', 'autorouting', 'on');

% Enable signal logging
logBlks = {'OR_IRQ', 'ISR_Switch', 'AND_D1', 'AND_D2', 'AND_D3'};
logNames = {'Common_IRQ', 'ISR_Active', 'D1_ID', 'D2_ID', 'D3_ID'};
for i = 1:numel(logBlks)
    ph = get_param([modelName '/' logBlks{i}], 'PortHandles');
    set_param(ph.Outport(1), 'DataLogging', 'on', ...
        'DataLoggingNameMode', 'Custom', 'DataLoggingName', logNames{i});
end

save_system(modelName, modelPath);

simOut = sim(modelName);
t = simOut.logsout.getElement('Common_IRQ').Values.Time;
irq = double(simOut.logsout.getElement('Common_IRQ').Values.Data);
isr = double(simOut.logsout.getElement('ISR_Active').Values.Data);
d1  = double(simOut.logsout.getElement('D1_ID').Values.Data);
d2  = double(simOut.logsout.getElement('D2_ID').Values.Data);
d3  = double(simOut.logsout.getElement('D3_ID').Values.Data);

sampleTimes = [0.5, 2.1, 4.1, 6.1, 8.5];
expectedIRQ = [
    0 0 0 0 0;
    1 1 1 0 0;
    1 1 0 1 0;
    1 1 0 0 1;
    0 0 0 0 0
];
fprintf('\n=== Experiment 6: Interrupt-Driven I/O (Software Polling) ===\n');
fprintf('Time(s) | Common_IRQ | ISR_Active | D1_ID/ACK1 | D2_ID/ACK2 | D3_ID/ACK3\n');
fprintf('--------+------------+------------+------------+------------+-----------\n');
for i = 1:numel(sampleTimes)
    ts = sampleTimes(i);
    [~, idx] = min(abs(t - ts));
    row = [irq(idx), isr(idx), d1(idx), d2(idx), d3(idx)];
    assert(isequal(row, expectedIRQ(i, :)), 'Exp 6 mismatch at t=%.1f', ts);
    fprintf('%-7.1f | %-10d | %-10d | %-10d | %-10d | %-10d\n', ...
        t(idx), irq(idx), isr(idx), d1(idx), d2(idx), d3(idx));
end

close_system(modelName, 0);
fprintf('Saved: %s\n', modelPath);
