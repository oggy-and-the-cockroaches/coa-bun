% Experiment 8: Study and Verification of Booth's Multiplication Algorithm
% Verifies Example 1: (+6) * (+5) and Example 2: (-6) * (+5) using 4-bit signed two's complement.

clc;
run_booth(6, 5, 4);
fprintf('\n');
run_booth(-6, 5, 4);

function prodVal = run_booth(M_dec, Q_dec, n)
    fprintf('======================================================================\n');
    fprintf('Booth''s Multiplication: (%+d) x (%+d)  [n = %d-bit signed]\n', M_dec, Q_dec, n);
    fprintf('======================================================================\n');
    fprintf('%-10s | %-10s | %-4s | %-30s\n', 'Register A', 'Register Q', 'Q_-1', 'Operation');
    fprintf('-----------+------------+------+-------------------------------\n');

    A = 0;
    Q = mod(Q_dec, 2^n);
    M = M_dec;
    Q_minus1 = 0;

    fprintf('%-10s | %-10s | %-4d | %s\n', ...
        dec2bin_signed(A, n), dec2bin_signed(Q, n), Q_minus1, ...
        sprintf('Initialize (M = %s)', dec2bin_signed(M, n)));

    for step = 1:n
        Q0 = bitand(Q, 1);

        if Q0 == 1 && Q_minus1 == 0
            A = mod_signed(A - M, n);
            opStr = 'Q0,Q-1 = 10 -> A <- A - M';
            fprintf('%-10s | %-10s | %-4d | %s\n', ...
                dec2bin_signed(A, n), dec2bin_signed(Q, n), Q_minus1, opStr);
        elseif Q0 == 0 && Q_minus1 == 1
            A = mod_signed(A + M, n);
            opStr = 'Q0,Q-1 = 01 -> A <- A + M';
            fprintf('%-10s | %-10s | %-4d | %s\n', ...
                dec2bin_signed(A, n), dec2bin_signed(Q, n), Q_minus1, opStr);
        else
            opStr = sprintf('Q0,Q-1 = %d%d -> No Add/Sub', Q0, Q_minus1);
        end

        % Arithmetic Right Shift: (A, Q, Q_-1)
        new_Q_minus1 = bitand(Q, 1);
        A_lsb = bitand(A, 1);
        A_msb = bitget(A, n); % Sign bit preserved
        A = bitshift(A, -1) + A_msb * 2^(n-1);
        Q = bitshift(Q, -1) + A_lsb * 2^(n-1);
        Q_minus1 = new_Q_minus1;

        fprintf('%-10s | %-10s | %-4d | Arithmetic Shift Right (Step %d)\n', ...
            dec2bin_signed(A, n), dec2bin_signed(Q, n), Q_minus1, step);
    end

    combined = A * 2^n + Q;
    if combined >= 2^(2*n - 1)
        prodVal = combined - 2^(2*n);
    else
        prodVal = combined;
    end

    assert(prodVal == M_dec * Q_dec, 'Booth product mismatch!');
    fprintf('-----------+------------+------+-------------------------------\n');
    fprintf('Final Product (A Q) = %s %s = %+d\n', ...
        dec2bin_signed(A, n), dec2bin_signed(Q, n), prodVal);
end

function val = mod_signed(x, n)
    val = mod(x, 2^n);
end

function s = dec2bin_signed(x, n)
    s = dec2bin(mod(x, 2^n), n);
end
