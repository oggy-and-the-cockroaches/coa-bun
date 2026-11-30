% Experiment 4: Study of Cache Memory Mapping Techniques
% Computes and verifies Direct, Associative, and 4-Way Set-Associative Cache fields.

mainMemBytes  = 2 * 1024^3;   % 2 GB = 2^31 bytes
cacheMemBytes = 8 * 1024^2;   % 8 MB = 2^23 bytes
blockBytes    = 128;          % 128 bytes = 2^7 bytes
ways          = 4;            % 4-way set-associative

addrBits   = log2(mainMemBytes);
numBlocks  = mainMemBytes / blockBytes;
numLines   = cacheMemBytes / blockBytes;
wordBits   = log2(blockBytes);

% 1. Direct Mapped Cache
lineBits_direct = log2(numLines);
tagBits_direct  = addrBits - lineBits_direct - wordBits;

% 2. Associative Mapped Cache
tagBits_assoc   = addrBits - wordBits;

% 3. 4-Way Set-Associative Mapped Cache
numSets         = numLines / ways;
setBits_set     = log2(numSets);
tagBits_set     = addrBits - setBits_set - wordBits;

assert(tagBits_direct + lineBits_direct + wordBits == addrBits);
assert(tagBits_assoc + wordBits == addrBits);
assert(tagBits_set + setBits_set + wordBits == addrBits);

fprintf('=== Experiment 4: Cache Memory Mapping Techniques ===\n');
fprintf('Main Memory = 2 GB (%d-bit address), Cache = 8 MB, Block = %d B\n', addrBits, blockBytes);
fprintf('Main Memory Blocks = 2^%d (%d), Cache Lines = 2^%d (%d)\n\n', ...
    log2(numBlocks), numBlocks, log2(numLines), numLines);

fprintf('1. Direct Mapped Cache:\n');
fprintf('   Tag = %d bits | Line = %d bits | Word = %d bits (Total = %d bits)\n\n', ...
    tagBits_direct, lineBits_direct, wordBits, tagBits_direct + lineBits_direct + wordBits);

fprintf('2. Associative Mapped Cache:\n');
fprintf('   Tag = %d bits | Word = %d bits (Total = %d bits)\n\n', ...
    tagBits_assoc, wordBits, tagBits_assoc + wordBits);

fprintf('3. 4-Way Set-Associative Mapped Cache (Sets = 2^%d = %d, Lines/Set = %d):\n', ...
    setBits_set, numSets, ways);
fprintf('   Tag = %d bits | Set = %d bits | Word = %d bits (Total = %d bits)\n', ...
    tagBits_set, setBits_set, wordBits, tagBits_set + setBits_set + wordBits);
