% verify_all.m - Unified Verification Runner for COA Lab Experiments (1-8)
% Usage:
%   matlab -batch "verify_all"
%   verify_all(false)  % Skip Simulink models (pure MATLAB only)

function results = verify_all(includeSimulink)
    if nargin < 1
        includeSimulink = license('test', 'Simulink') == 1;
    end

    rootDir = fileparts(mfilename('fullpath'));
    scripts = {
        'Exp 1 (MATLAB): 4-bit PIPO Register',    fullfile(rootDir, 'exp01_4bit_pipo_register',   'exp1_pipo_register.m'),        false;
        'Exp 1 (Simulink): 4-bit PIPO Register',  fullfile(rootDir, 'exp01_4bit_pipo_register',   'build_and_run_exp1.m'),        true;
        'Exp 2 (Simulink): Common Bus System',    fullfile(rootDir, 'exp02_common_bus_system',    'build_and_run_exp2.m'),        true;
        'Exp 3 (Simulink): Main Memory RAM/ROM',  fullfile(rootDir, 'exp03_main_memory_ram_rom',  'build_and_run_exp3.m'),        true;
        'Exp 4 (MATLAB): Cache Memory Mapping',   fullfile(rootDir, 'exp04_cache_memory_mapping', 'exp04_cache_mapping.m'),       false;
        'Exp 5 (Simulink): Basic I/O Interface',  fullfile(rootDir, 'exp05_basic_io_interface',   'build_and_run_exp5.m'),        true;
        'Exp 6 (Simulink): Interrupt-Driven I/O', fullfile(rootDir, 'exp06_interrupt_driven_io',  'build_and_run_exp6.m'),        true;
        'Exp 7 (Simulink): 8-Op ALU',             fullfile(rootDir, 'exp07_alu',                  'build_and_run_exp7.m'),        true;
        'Exp 8 (MATLAB): Booth''s Multiplier',    fullfile(rootDir, 'exp08_booths_multiplier',    'exp08_booths_multiplier.m'),   false;
    };

    n = size(scripts, 1);
    results = struct('name', cell(n, 1), 'status', cell(n, 1), 'elapsedSec', cell(n, 1), 'error', cell(n, 1));
    failures = 0;

    fprintf('\n====================================================================\n');
    fprintf('  COA Lab Verification Suite (Simulink enabled: %d)\n', includeSimulink);
    fprintf('====================================================================\n');

    for i = 1:n
        name = scripts{i, 1};
        scriptPath = scripts{i, 2};
        needsSimulink = scripts{i, 3};
        results(i).name = name;

        if needsSimulink && ~includeSimulink
            results(i).status = 'SKIP';
            results(i).elapsedSec = 0;
            results(i).error = 'Simulink disabled or unavailable';
            continue;
        end

        tStart = tic;
        try
            run_isolated(scriptPath);
            results(i).status = 'PASS';
            results(i).elapsedSec = toc(tStart);
            results(i).error = '';
        catch ME
            results(i).status = 'FAIL';
            results(i).elapsedSec = toc(tStart);
            results(i).error = ME.message;
            failures = failures + 1;
            fprintf(2, '[FAIL] %s: %s\n', name, ME.message);
        end
    end

    fprintf('\n====================================================================\n');
    fprintf('  Verification Summary\n');
    fprintf('====================================================================\n');
    fprintf('%-42s | %-6s | %s\n', 'Experiment', 'Status', 'Time (s)');
    fprintf('-------------------------------------------+--------+----------\n');
    for i = 1:n
        fprintf('%-42s | %-6s | %7.2f\n', results(i).name, results(i).status, results(i).elapsedSec);
    end
    fprintf('====================================================================\n');

    if failures > 0
        error('verify_all:Failed', '%d experiment(s) failed verification.', failures);
    end
    fprintf('All enabled experiments passed!\n');
end

function run_isolated(scriptPath)
    assert(exist(scriptPath, 'file') == 2, 'Script not found: %s', scriptPath);
    run(scriptPath);
end
