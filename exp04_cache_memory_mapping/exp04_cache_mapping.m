% Experiment 4: Study of Cache Memory Mapping Techniques
% Computes and verifies Direct, Associative, and N-Way Set-Associative Cache fields.

mainRes = compute_cache_mapping(2 * 1024^3, 8 * 1024^2, 128, 4);

assert(mainRes.addrBits == 31, 'Expected 31-bit address for 2 GB main memory');
assert(mainRes.direct.tag == 8 && mainRes.direct.line == 16 && mainRes.direct.word == 7);
assert(mainRes.assoc.tag == 24 && mainRes.assoc.word == 7);
assert(mainRes.setAssoc.tag == 10 && mainRes.setAssoc.set == 14 && mainRes.setAssoc.word == 7);

% Additional sanity check: 64 KB main memory, 4 KB cache, 16 B block, 2-way
altRes = compute_cache_mapping(64 * 1024, 4 * 1024, 16, 2);
assert(altRes.addrBits == 16);
assert(altRes.direct.tag == 4 && altRes.direct.line == 8 && altRes.direct.word == 4);
assert(altRes.setAssoc.tag == 5 && altRes.setAssoc.set == 7 && altRes.setAssoc.word == 4);

fprintf('=== Experiment 4: Cache Memory Mapping Techniques ===\n');
fprintf('Main Memory = 2 GB (%d-bit address), Cache = 8 MB, Block = %d B\n', ...
    mainRes.addrBits, mainRes.blockBytes);
fprintf('Main Memory Blocks = 2^%d (%d), Cache Lines = 2^%d (%d)\n\n', ...
    log2(mainRes.numBlocks), mainRes.numBlocks, log2(mainRes.numLines), mainRes.numLines);

fprintf('1. Direct Mapped Cache:\n');
fprintf('   Tag = %d bits | Line = %d bits | Word = %d bits (Total = %d bits)\n\n', ...
    mainRes.direct.tag, mainRes.direct.line, mainRes.direct.word, mainRes.addrBits);

fprintf('2. Associative Mapped Cache:\n');
fprintf('   Tag = %d bits | Word = %d bits (Total = %d bits)\n\n', ...
    mainRes.assoc.tag, mainRes.assoc.word, mainRes.addrBits);

fprintf('3. %d-Way Set-Associative Mapped Cache (Sets = 2^%d = %d, Lines/Set = %d):\n', ...
    mainRes.ways, mainRes.setAssoc.set, mainRes.numSets, mainRes.ways);
fprintf('   Tag = %d bits | Set = %d bits | Word = %d bits (Total = %d bits)\n', ...
    mainRes.setAssoc.tag, mainRes.setAssoc.set, mainRes.setAssoc.word, mainRes.addrBits);

function res = compute_cache_mapping(mainMemBytes, cacheMemBytes, blockBytes, ways)
    assert(mainMemBytes > 0 && cacheMemBytes > 0 && blockBytes > 0 && ways > 0, ...
        'All cache parameters must be positive.');
    assert(cacheMemBytes <= mainMemBytes, 'Cache size cannot exceed main memory size.');
    assert(mod(log2(mainMemBytes), 1) == 0 && mod(log2(cacheMemBytes), 1) == 0 && ...
           mod(log2(blockBytes), 1) == 0 && mod(log2(ways), 1) == 0, ...
        'Sizes and associativity must be powers of 2.');

    addrBits  = log2(mainMemBytes);
    numBlocks = mainMemBytes / blockBytes;
    numLines  = cacheMemBytes / blockBytes;
    wordBits  = log2(blockBytes);
    numSets   = numLines / ways;
    assert(numSets >= 1, 'Number of sets must be >= 1.');

    lineBits_direct = log2(numLines);
    tagBits_direct  = addrBits - lineBits_direct - wordBits;

    tagBits_assoc   = addrBits - wordBits;

    setBits_set     = log2(numSets);
    tagBits_set     = addrBits - setBits_set - wordBits;

    assert(tagBits_direct + lineBits_direct + wordBits == addrBits);
    assert(tagBits_assoc + wordBits == addrBits);
    assert(tagBits_set + setBits_set + wordBits == addrBits);

    res = struct( ...
        'addrBits', addrBits, ...
        'blockBytes', blockBytes, ...
        'numBlocks', numBlocks, ...
        'numLines', numLines, ...
        'numSets', numSets, ...
        'ways', ways, ...
        'direct', struct('tag', tagBits_direct, 'line', lineBits_direct, 'word', wordBits), ...
        'assoc', struct('tag', tagBits_assoc, 'word', wordBits), ...
        'setAssoc', struct('tag', tagBits_set, 'set', setBits_set, 'word', wordBits) ...
    );
end
