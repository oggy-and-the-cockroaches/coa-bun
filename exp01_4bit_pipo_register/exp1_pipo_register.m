% Experiment 1: Design and Implementation of a 4-bit PIPO Register
% Simulates a 4-bit Parallel-In Parallel-Out (PIPO) Register using 4 D Flip-Flops
% (Matches COA Lab Handout Experiment 1)

fprintf('============================================================\n');
fprintf('  Experiment 1: 4-bit Parallel-In Parallel-Out (PIPO) Register\n');
fprintf('============================================================\n\n');

% Test vectors: [D1 D2 D3 D4]
test_inputs = logical([
    1 0 1 1;   % Handout example 1
    0 1 1 0;   % Handout example 2
    0 0 0 0;   % All zeros
    1 1 1 1;   % All ones
    1 0 0 1;   % Additional case
    0 1 0 1    % Additional case
]);

% Initial register state (Q1 Q2 Q3 Q4)
Q = false(1, 4);
CLR = true; % !CLR = 1 (normal operation, not cleared)

fprintf('%-6s | %-12s | %-5s | %-5s | %-12s\n', ...
    'S.No.', 'Input (D1-D4)', 'CLR', 'CLK', 'Output (Q1-Q4)');
fprintf('-------+--------------+-------+-------+---------------\n');

for k = 1:size(test_inputs, 1)
    D = test_inputs(k, :);

    % Before rising clock edge: Q holds previous value
    % On rising clock edge (CLK: 0 -> 1) with CLR == 1:
    if ~CLR
        Q = false(1, 4);
    else
        % 4 D Flip-Flops latch D1..D4 simultaneously
        Q = D;
    end
    assert(isequal(Q, D), 'PIPO load mismatch at row %d', k);

    fprintf('%-6d | %d  %d  %d  %d   | %-5d | %-5s | %d  %d  %d  %d\n', ...
        k, D(1), D(2), D(3), D(4), CLR, '0->1', Q(1), Q(2), Q(3), Q(4));
end

% Verify !CLR = 0 (Asynchronous Clear)
CLR = false;
if ~CLR
    Q = false(1, 4);
end
assert(isequal(Q, false(1, 4)), 'PIPO asynchronous clear failed');
fprintf('%-6d | %d  %d  %d  %d   | %-5d | %-5s | %d  %d  %d  %d (Cleared)\n', ...
    size(test_inputs, 1) + 1, test_inputs(end,1), test_inputs(end,2), ...
    test_inputs(end,3), test_inputs(end,4), CLR, 'X', Q(1), Q(2), Q(3), Q(4));

fprintf('\nResult: 4-bit PIPO register simulation verified successfully.\n');
