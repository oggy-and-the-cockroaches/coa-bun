% Experiment 8: Study and Verification of Booth's Multiplication Algorithm
% Verifies Example 1: (+6) * (+5) and Example 2: (-6) * (+5) using 4-bit signed two's complement,
% plus additional signed edge cases.

run_booth(6, 5, 4, true);
fprintf('\n');
run_booth(-6, 5, 4, true);

% Additional signed edge-case verifications (quiet)
edgeCases = [
    6, -5, 4;
   -6, -5, 4;
    0,  5, 4;
   -7,  7, 4;
    1, -1, 4;
  -12, 11, 8;
  -15, -9, 8
];
for idx = 1:size(edgeCases, 1)
    run_booth(edgeCases(idx, 1), edgeCases(idx, 2), edgeCases(idx, 3), false);
end
fprintf('\nAll %d Booth multiplication test cases passed.\n', 2 + size(edgeCases, 1));

function prodVal = run_booth(M_dec, Q_dec, n, verbose)
    if nargin < 4
        verbose = true;
    end
    minSigned = -(2^(n-1)) + 1; % Avoid -2^(n-1) negation overflow in n-bit Booth
    maxSigned = 2^(n-1) - 1;
    assert(M_dec >= minSigned && M_dec <= maxSigned, ...
        'M=%d out of %d-bit Booth range [%d, %d]', M_dec, n, minSigned, maxSigned);
    assert(Q_dec >= -(2^(n-1)) && Q_dec <= maxSigned, ...
        'Q=%d out of %d-bit signed range [%d, %d]', Q_dec, n, -(2^(n-1)), maxSigned);

    if verbose
        fprintf('======================================================================\n');
        fprintf('Booth''s Multiplication: (%+d) x (%+d)  [n = %d-bit signed]\n', M_dec, Q_dec, n);
        fprintf('======================================================================\n');
        fprintf('%-10s | %-10s | %-4s | %-30s\n', 'Register A', 'Register Q', 'Q_-1', 'Operation');
        fprintf('-----------+------------+------+-------------------------------\n');
    end

    A = 0;
    Q = mod(Q_dec, 2^n);
    M = M_dec;
    Q_minus1 = 0;

    if verbose
        fprintf('%-10s | %-10s | %-4d | %s\n', ...
            dec2bin_signed(A, n), dec2bin_signed(Q, n), Q_minus1, ...
            sprintf('Initialize (M = %s)', dec2bin_signed(M, n)));
    end

    for step = 1:n
        Q0 = bitand(Q, 1);

        if Q0 == 1 && Q_minus1 == 0
            A = mod_signed(A - M, n);
            if verbose
                fprintf('%-10s | %-10s | %-4d | %s\n', ...
                    dec2bin_signed(A, n), dec2bin_signed(Q, n), Q_minus1, 'Q0,Q-1 = 10 -> A <- A - M');
            end
        elseif Q0 == 0 && Q_minus1 == 1
            A = mod_signed(A + M, n);
            if verbose
                fprintf('%-10s | %-10s | %-4d | %s\n', ...
                    dec2bin_signed(A, n), dec2bin_signed(Q, n), Q_minus1, 'Q0,Q-1 = 01 -> A <- A + M');
            end
        end

        % Arithmetic Right Shift: (A, Q, Q_-1)
        new_Q_minus1 = bitand(Q, 1);
        A_lsb = bitand(A, 1);
        A_msb = bitget(A, n); % Sign bit preserved
        A = bitshift(A, -1) + A_msb * 2^(n-1);
        Q = bitshift(Q, -1) + A_lsb * 2^(n-1);
        Q_minus1 = new_Q_minus1;

        if verbose
            fprintf('%-10s | %-10s | %-4d | Arithmetic Shift Right (Step %d)\n', ...
                dec2bin_signed(A, n), dec2bin_signed(Q, n), Q_minus1, step);
        end
    end

    combined = A * 2^n + Q;
    if combined >= 2^(2*n - 1)
        prodVal = combined - 2^(2*n);
    else
        prodVal = combined;
    end

    assert(prodVal == M_dec * Q_dec, 'Booth product mismatch: got %d, expected %d', prodVal, M_dec * Q_dec);
    if verbose
        fprintf('-----------+------------+------+-------------------------------\n');
        fprintf('Final Product (A Q) = %s %s = %+d\n', ...
            dec2bin_signed(A, n), dec2bin_signed(Q, n), prodVal);
    end
end

function val = mod_signed(x, n)
    val = mod(x, 2^n);
end

function s = dec2bin_signed(x, n)
    s = dec2bin(mod(x, 2^n), n);
end
