// COA Lab Interactive Simulator (Experiments 1-8)
(function () {
  'use strict';

  // ---------- Navigation ----------
  const navBtns = document.querySelectorAll('.nav-btn');
  const panels = document.querySelectorAll('.exp-panel');
  navBtns.forEach((btn) => {
    btn.addEventListener('click', () => {
      navBtns.forEach((b) => b.classList.remove('active'));
      panels.forEach((p) => p.classList.remove('active'));
      btn.classList.add('active');
      document.getElementById(btn.dataset.exp).classList.add('active');
    });
  });

  function sanitizeBits(str, fallback) {
    const clean = (str || '').replace(/[^01]/g, '').padStart(4, '0').slice(-4);
    return clean.length === 4 ? clean : fallback;
  }

  function renderLeds(container, labels, bits) {
    container.innerHTML = bits
      .map(
        (b, i) =>
          `<div class="led ${b ? 'on' : ''}"><span>${labels[i]}</span><strong>${b}</strong></div>`
      )
      .join('');
  }

  // ---------- EXP 1: 4-bit PIPO Register ----------
  const pipoD = [1, 0, 1, 1];
  let pipoCLR = 1;
  let pipoQ = [1, 0, 1, 1];
  let pipoStep = 0;

  function updatePipoUI(note) {
    renderLeds(document.getElementById('pipo-leds'), ['Q1', 'Q2', 'Q3', 'Q4'], pipoQ);
    document.getElementById('pipo-status').textContent =
      `${note}: [${pipoQ.join(' ')}] (!CLR=${pipoCLR})`;
  }

  function appendPipoLog(clkLabel) {
    pipoStep += 1;
    const tr = document.createElement('tr');
    tr.innerHTML = `<td>${pipoStep}</td><td>${pipoD.join(' ')}</td><td>${pipoCLR}</td><td>${clkLabel}</td><td>${pipoQ.join(' ')}</td>`;
    document.getElementById('pipo-log').prepend(tr);
  }

  document.querySelectorAll('[data-pipo-bit]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const idx = Number(btn.dataset.pipoBit);
      pipoD[idx] = pipoD[idx] ? 0 : 1;
      btn.textContent = pipoD[idx];
      btn.classList.toggle('on', pipoD[idx] === 1);
    });
  });

  document.getElementById('pipo-clr').addEventListener('click', (e) => {
    pipoCLR = pipoCLR ? 0 : 1;
    e.target.textContent = pipoCLR;
    e.target.classList.toggle('on', pipoCLR === 1);
    if (pipoCLR === 0) {
      pipoQ = [0, 0, 0, 0];
      updatePipoUI('Cleared (Async)');
      appendPipoLog('X');
    }
  });

  document.getElementById('pipo-clk').addEventListener('click', () => {
    pipoQ = pipoCLR === 0 ? [0, 0, 0, 0] : [...pipoD];
    updatePipoUI(pipoCLR ? 'Latched' : 'Cleared');
    appendPipoLog('0 -> 1');
  });

  document.querySelectorAll('[data-pipo]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const [bits, clr] = btn.dataset.pipo.split(',');
      bits.split('').forEach((c, i) => {
        pipoD[i] = Number(c);
        const bEl = document.querySelector(`[data-pipo-bit="${i}"]`);
        bEl.textContent = c;
        bEl.classList.toggle('on', c === '1');
      });
      pipoCLR = Number(clr);
      const clrEl = document.getElementById('pipo-clr');
      clrEl.textContent = pipoCLR;
      clrEl.classList.toggle('on', pipoCLR === 1);
      pipoQ = pipoCLR === 0 ? [0, 0, 0, 0] : [...pipoD];
      updatePipoUI(pipoCLR ? 'Latched' : 'Cleared');
      appendPipoLog(pipoCLR ? '0 -> 1' : 'X');
    });
  });
  appendPipoLog('0 -> 1');
  updatePipoUI('Latched');

  // ---------- EXP 2: Common Bus System ----------
  let busS1 = 1;
  let busS0 = 0;
  const busRegs = ['1011', '1001', '1000', '0011'];
  const busNames = ['A', 'B', 'C', 'D'];

  function renderBus() {
    const addr = 2 * busS1 + busS0;
    document.getElementById('bus-addr').textContent = addr;
    const bits = busRegs[addr].split('').map(Number);
    renderLeds(document.getElementById('bus-leds'), ['B3', 'B2', 'B1', 'B0'], bits);
    document.getElementById('bus-readout').textContent =
      `Selected Register ${busNames[addr]} -> [${bits.join(' ')}]`;
    document.querySelectorAll('#bus-regs .reg-item').forEach((el) => {
      el.classList.toggle('active', Number(el.dataset.reg) === addr);
    });
    const tbody = document.getElementById('bus-table');
    tbody.innerHTML = [0, 1, 2, 3]
      .map((i) => {
        const s1 = (i >> 1) & 1;
        const s0 = i & 1;
        return `<tr class="${i === addr ? 'highlight' : ''}"><td>${s1}</td><td>${s0}</td><td>${i}</td><td>${busNames[i]}</td><td>[${busRegs[i].split('').join(' ')}]</td></tr>`;
      })
      .join('');
  }

  document.getElementById('bus-s1').addEventListener('click', (e) => {
    busS1 = busS1 ? 0 : 1;
    e.target.textContent = busS1;
    e.target.classList.toggle('on', busS1 === 1);
    renderBus();
  });
  document.getElementById('bus-s0').addEventListener('click', (e) => {
    busS0 = busS0 ? 0 : 1;
    e.target.textContent = busS0;
    e.target.classList.toggle('on', busS0 === 1);
    renderBus();
  });
  document.querySelectorAll('#bus-regs input').forEach((inp) => {
    inp.addEventListener('change', (e) => {
      const idx = Number(e.target.closest('.reg-item').dataset.reg);
      busRegs[idx] = sanitizeBits(e.target.value, busRegs[idx]);
      e.target.value = busRegs[idx];
      renderBus();
    });
  });
  renderBus();

  // ---------- EXP 3: RAM & ROM ----------
  let ramWE = 1, ramA1 = 0, ramA0 = 1, ramS1 = 0, ramS0 = 1;
  const ramCells = ['1000', '0000', '1010', '1111'];
  let romA1 = 1, romA0 = 0;
  const romCells = ['1000', '1001', '1010', '1011'];

  function renderMem() {
    const wAddr = 2 * ramA1 + ramA0;
    const rAddr = 2 * ramS1 + ramS0;
    document.getElementById('ram-out').textContent = `[${ramCells[rAddr].split('').join(' ')}]`;
    document.getElementById('ram-grid').innerHTML = ramCells
      .map((val, i) => {
        const cls = i === rAddr ? 'highlight' : '';
        return `<tr class="${cls}"><td>Cell ${i}</td><td>${(i >> 1) & 1} ${i & 1}</td><td>[${val.split('').join(' ')}]${ramWE && i === wAddr ? ' (Write Target)' : ''}</td></tr>`;
      })
      .join('');

    const romAddr = 2 * romA1 + romA0;
    document.getElementById('rom-out').textContent = `[${romCells[romAddr].split('').join(' ')}]`;
    document.getElementById('rom-grid').innerHTML = romCells
      .map((val, i) => `<tr class="${i === romAddr ? 'highlight' : ''}"><td>ROM ${i}</td><td>${(i >> 1) & 1} ${i & 1}</td><td>[${val.split('').join(' ')}]</td></tr>`)
      .join('');
  }

  function bindToggle(id, getter, setter) {
    document.getElementById(id).addEventListener('click', (e) => {
      const next = getter() ? 0 : 1;
      setter(next);
      e.target.textContent = next;
      e.target.classList.toggle('on', next === 1);
      renderMem();
    });
  }
  bindToggle('ram-we', () => ramWE, (v) => (ramWE = v));
  bindToggle('ram-a1', () => ramA1, (v) => (ramA1 = v));
  bindToggle('ram-a0', () => ramA0, (v) => (ramA0 = v));
  bindToggle('ram-s1', () => ramS1, (v) => (ramS1 = v));
  bindToggle('ram-s0', () => ramS0, (v) => (ramS0 = v));
  bindToggle('rom-a1', () => romA1, (v) => (romA1 = v));
  bindToggle('rom-a0', () => romA0, (v) => (romA0 = v));

  document.getElementById('ram-step').addEventListener('click', () => {
    const newData = sanitizeBits(document.getElementById('ram-newdata').value, '0011');
    document.getElementById('ram-newdata').value = newData;
    if (ramWE === 1) {
      ramCells[2 * ramA1 + ramA0] = newData;
    }
    renderMem();
  });
  renderMem();

  // ---------- EXP 4: Cache Memory Mapping ----------
  function computeCache(mainBytes, cacheBytes, blockBytes, ways) {
    const addrBits = Math.log2(mainBytes);
    const numBlocks = mainBytes / blockBytes;
    const numLines = cacheBytes / blockBytes;
    const wordBits = Math.log2(blockBytes);
    const lineBits = Math.log2(numLines);
    const directTag = addrBits - lineBits - wordBits;
    const assocTag = addrBits - wordBits;
    const numSets = numLines / ways;
    const setBits = Math.log2(numSets);
    const setTag = addrBits - setBits - wordBits;
    return { addrBits, numBlocks, numLines, numSets, wordBits, lineBits, directTag, assocTag, setBits, setTag, ways };
  }

  function renderCache() {
    const m = Number(document.getElementById('cache-main').value);
    const c = Number(document.getElementById('cache-size').value);
    const b = Number(document.getElementById('cache-block').value);
    const w = Number(document.getElementById('cache-ways').value);
    const r = computeCache(m, c, b, w);
    const pct = (bits) => ((bits / r.addrBits) * 100).toFixed(1);

    document.getElementById('cache-results').innerHTML = `
      <div class="card">
        <h3>Summary: ${r.addrBits}-bit Physical Address</h3>
        <p class="mono-readout">Main Memory Blocks: 2^${Math.log2(r.numBlocks)} (${r.numBlocks.toLocaleString()}) | Cache Lines: 2^${Math.log2(r.numLines)} (${r.numLines.toLocaleString()}) | Sets (${r.ways}-way): ${r.numSets.toLocaleString()}</p>
      </div>
      <div class="card">
        <h3>1. Direct Mapped (Tag: ${r.directTag}b | Line: ${r.lineBits}b | Word: ${r.wordBits}b)</h3>
        <div class="cache-bar">
          <div class="seg-tag" style="width:${pct(r.directTag)}%">Tag (${r.directTag})</div>
          <div class="seg-idx" style="width:${pct(r.lineBits)}%">Line (${r.lineBits})</div>
          <div class="seg-word" style="width:${pct(r.wordBits)}%">Word (${r.wordBits})</div>
        </div>
      </div>
      <div class="card">
        <h3>2. Associative Mapped (Tag: ${r.assocTag}b | Word: ${r.wordBits}b)</h3>
        <div class="cache-bar">
          <div class="seg-tag" style="width:${pct(r.assocTag)}%">Tag (${r.assocTag})</div>
          <div class="seg-word" style="width:${pct(r.wordBits)}%">Word (${r.wordBits})</div>
        </div>
      </div>
      <div class="card">
        <h3>3. ${r.ways}-Way Set-Associative (Tag: ${r.setTag}b | Set: ${r.setBits}b | Word: ${r.wordBits}b)</h3>
        <div class="cache-bar">
          <div class="seg-tag" style="width:${pct(r.setTag)}%">Tag (${r.setTag})</div>
          <div class="seg-idx" style="width:${pct(r.setBits)}%">Set (${r.setBits})</div>
          <div class="seg-word" style="width:${pct(r.wordBits)}%">Word (${r.wordBits})</div>
        </div>
      </div>`;
  }

  ['cache-main', 'cache-size', 'cache-block', 'cache-ways'].forEach((id) => {
    document.getElementById(id).addEventListener('change', renderCache);
  });
  document.getElementById('cache-reset').addEventListener('click', () => {
    document.getElementById('cache-main').value = '2147483648';
    document.getElementById('cache-size').value = '8388608';
    document.getElementById('cache-block').value = '128';
    document.getElementById('cache-ways').value = '4';
    renderCache();
  });
  renderCache();

  // ---------- EXP 5: Basic I/O Interface ----------
  let ioA1 = 0, ioA0 = 1, ioCtrl = 1;
  const ioVals = ['1100', '0011', '1010', '0101'];

  function renderIO() {
    const addr = 2 * ioA1 + ioA0;
    document.getElementById('io-sel-label').textContent = `IO_${addr + 1} (Addr ${addr})`;
    document.querySelectorAll('#io-devices .reg-item').forEach((el) => {
      el.classList.toggle('active', Number(el.dataset.io) === addr);
    });
    const outBits = ioCtrl ? ioVals[addr].split('').map(Number) : [0, 0, 0, 0];
    renderLeds(document.getElementById('io-leds'), ['D3', 'D2', 'D1', 'D0'], outBits);
    document.getElementById('io-status').textContent = ioCtrl
      ? `Enabled: Displaying IO_${addr + 1} -> [${outBits.join(' ')}]`
      : 'Disabled (Control = 0): Output reset to [0 0 0 0]';
  }
  document.getElementById('io-a1').addEventListener('click', (e) => {
    ioA1 = ioA1 ? 0 : 1;
    e.target.textContent = ioA1;
    e.target.classList.toggle('on', ioA1 === 1);
    renderIO();
  });
  document.getElementById('io-a0').addEventListener('click', (e) => {
    ioA0 = ioA0 ? 0 : 1;
    e.target.textContent = ioA0;
    e.target.classList.toggle('on', ioA0 === 1);
    renderIO();
  });
  document.getElementById('io-ctrl').addEventListener('click', (e) => {
    ioCtrl = ioCtrl ? 0 : 1;
    e.target.textContent = ioCtrl;
    e.target.classList.toggle('on', ioCtrl === 1);
    renderIO();
  });
  document.querySelectorAll('#io-devices input').forEach((inp) => {
    inp.addEventListener('change', (e) => {
      const idx = Number(e.target.closest('.reg-item').dataset.io);
      ioVals[idx] = sanitizeBits(e.target.value, ioVals[idx]);
      e.target.value = ioVals[idx];
      renderIO();
    });
  });
  renderIO();

  // ---------- EXP 6: Interrupt-Driven I/O ----------
  function evalIrqAt(t) {
    const dev = [2, 4, 6].map((ph) => (t >= ph && t < ph + 1.2 ? 1 : 0));
    const poll = [2, 4, 6].map((ph) => (t >= ph && t < ph + 0.6 ? 1 : 0));
    const commonIrq = dev[0] || dev[1] || dev[2] ? 1 : 0;
    const isr = commonIrq;
    const ack = [0, 1, 2].map((i) => (isr && poll[i] && dev[i] ? 1 : 0));
    return { commonIrq, isr, ack };
  }

  let irqTimer = null;
  function renderIrq(t) {
    document.getElementById('irq-time-val').textContent = `${t.toFixed(2)}s`;
    document.getElementById('irq-slider').value = t;
    const st = evalIrqAt(t);
    renderLeds(
      document.getElementById('irq-state'),
      ['Common_IRQ', 'ISR_Active', 'D1/ACK1', 'D2/ACK2', 'D3/ACK3'],
      [st.commonIrq, st.isr, st.ack[0], st.ack[1], st.ack[2]]
    );

    const canvas = document.getElementById('irq-canvas');
    const ctx = canvas.getContext('2d');
    const W = canvas.width, H = canvas.height;
    ctx.clearRect(0, 0, W, H);

    const names = ['Common_IRQ', 'ISR_Active', 'D1 / ACK1', 'D2 / ACK2', 'D3 / ACK3'];
    const colors = ['#38bdf8', '#818cf8', '#22c55e', '#f59e0b', '#ec4899'];
    const leftPad = 110;
    const rowH = H / 5;

    for (let r = 0; r < 5; r++) {
      const yBase = r * rowH + rowH * 0.72;
      const yHigh = r * rowH + rowH * 0.25;
      ctx.fillStyle = '#93a3c8';
      ctx.font = '12px Consolas, monospace';
      ctx.fillText(names[r], 10, (yBase + yHigh) / 2 + 4);

      ctx.strokeStyle = colors[r];
      ctx.lineWidth = 2;
      ctx.beginPath();
      for (let px = 0; px <= W - leftPad; px += 2) {
        const ts = (px / (W - leftPad)) * 12;
        const s = evalIrqAt(ts);
        const val = r === 0 ? s.commonIrq : r === 1 ? s.isr : s.ack[r - 2];
        const y = val ? yHigh : yBase;
        if (px === 0) ctx.moveTo(leftPad + px, y);
        else ctx.lineTo(leftPad + px, y);
      }
      ctx.stroke();
    }

    const cursorX = leftPad + (t / 12) * (W - leftPad);
    ctx.strokeStyle = '#ef4444';
    ctx.lineWidth = 1.5;
    ctx.beginPath();
    ctx.moveTo(cursorX, 0);
    ctx.lineTo(cursorX, H);
    ctx.stroke();
  }

  document.getElementById('irq-slider').addEventListener('input', (e) => {
    renderIrq(Number(e.target.value));
  });
  document.querySelectorAll('[data-irq-t]').forEach((btn) => {
    btn.addEventListener('click', () => renderIrq(Number(btn.dataset.irqT)));
  });
  document.getElementById('irq-play').addEventListener('click', (e) => {
    if (irqTimer) {
      clearInterval(irqTimer);
      irqTimer = null;
      e.target.textContent = 'Play';
      return;
    }
    e.target.textContent = 'Pause';
    irqTimer = setInterval(() => {
      let t = Number(document.getElementById('irq-slider').value) + 0.1;
      if (t > 12) t = 0;
      renderIrq(t);
    }, 60);
  });
  renderIrq(2.1);

  // ---------- EXP 7: 8-Operation ALU ----------
  let aluS2 = 1, aluS1 = 1, aluS0 = 0;
  const aluOps = [
    { name: 'AND (A & B)', fn: (a, b) => a & b },
    { name: 'OR (A | B)', fn: (a, b) => a | b },
    { name: 'XOR (A ^ B)', fn: (a, b) => a ^ b },
    { name: 'NOT (~A)', fn: (a) => (~a) & 0xff },
    { name: 'Addition (A + B)', fn: (a, b) => (a + b) & 0xff },
    { name: 'Subtraction (A - B)', fn: (a, b) => (a - b) & 0xff },
    { name: 'Multiplication (A × B)', fn: (a, b) => (a * b) & 0xff },
    { name: 'Division (A / B)', fn: (a, b) => (b === 0 ? 0 : Math.floor(a / b) & 0xff) },
  ];

  function renderALU() {
    const a = Math.max(0, Math.min(255, Number(document.getElementById('alu-a').value) || 0));
    const b = Math.max(0, Math.min(255, Number(document.getElementById('alu-b').value) || 0));
    const code = 4 * aluS2 + 2 * aluS1 + aluS0;
    const val = aluOps[code].fn(a, b);
    const bin = val.toString(2).padStart(8, '0');
    const hex = '0x' + val.toString(16).toUpperCase().padStart(2, '0');

    document.getElementById('alu-op-name').textContent = aluOps[code].name;
    document.getElementById('alu-dec').textContent = val;
    document.getElementById('alu-bin').textContent = `${bin} (${hex})`;

    document.getElementById('alu-table').innerHTML = aluOps
      .map((op, i) => {
        const res = op.fn(a, b);
        const sBits = `${(i >> 2) & 1} ${(i >> 1) & 1} ${i & 1}`;
        return `<tr class="${i === code ? 'highlight' : ''}"><td>${sBits}</td><td>${op.name}</td><td>${res}</td><td>${res.toString(2).padStart(8, '0')}</td></tr>`;
      })
      .join('');
  }
  ['alu-s2', 'alu-s1', 'alu-s0'].forEach((id, idx) => {
    document.getElementById(id).addEventListener('click', (e) => {
      if (idx === 0) aluS2 = aluS2 ? 0 : 1;
      if (idx === 1) aluS1 = aluS1 ? 0 : 1;
      if (idx === 2) aluS0 = aluS0 ? 0 : 1;
      const v = idx === 0 ? aluS2 : idx === 1 ? aluS1 : aluS0;
      e.target.textContent = v;
      e.target.classList.toggle('on', v === 1);
      renderALU();
    });
  });
  document.getElementById('alu-a').addEventListener('input', renderALU);
  document.getElementById('alu-b').addEventListener('input', renderALU);
  renderALU();

  // ---------- EXP 8: Booth's Multiplier ----------
  function toBinSigned(x, n) {
    const mod = 1 << n;
    return (((x % mod) + mod) % mod).toString(2).padStart(n, '0');
  }

  function runBooth(M_dec, Q_dec, n) {
    const mod = 1 << n;
    const minSigned = -(1 << (n - 1)) + 1;
    const maxSigned = (1 << (n - 1)) - 1;
    if (M_dec < minSigned || M_dec > maxSigned || Q_dec < -(1 << (n - 1)) || Q_dec > maxSigned) {
      throw new Error(`Inputs out of ${n}-bit Booth range [${minSigned}, ${maxSigned}]`);
    }
    let A = 0;
    let Q = ((Q_dec % mod) + mod) % mod;
    let Qm1 = 0;
    const rows = [
      { a: toBinSigned(A, n), q: toBinSigned(Q, n), qm1: Qm1, op: `Initialize (M = ${toBinSigned(M_dec, n)})` },
    ];

    for (let step = 1; step <= n; step++) {
      const Q0 = Q & 1;
      if (Q0 === 1 && Qm1 === 0) {
        A = (((A - M_dec) % mod) + mod) % mod;
        rows.push({ a: toBinSigned(A, n), q: toBinSigned(Q, n), qm1: Qm1, op: 'Q0,Q-1 = 10 -> A <- A - M' });
      } else if (Q0 === 0 && Qm1 === 1) {
        A = (((A + M_dec) % mod) + mod) % mod;
        rows.push({ a: toBinSigned(A, n), q: toBinSigned(Q, n), qm1: Qm1, op: 'Q0,Q-1 = 01 -> A <- A + M' });
      }
      const newQm1 = Q & 1;
      const aLsb = A & 1;
      const aMsb = (A >> (n - 1)) & 1;
      A = (A >> 1) | (aMsb << (n - 1));
      Q = (Q >> 1) | (aLsb << (n - 1));
      Qm1 = newQm1;
      rows.push({ a: toBinSigned(A, n), q: toBinSigned(Q, n), qm1: Qm1, op: `Arithmetic Shift Right (Step ${step})` });
    }

    const combined = (A << n) | Q;
    const signMask = 1 << (2 * n - 1);
    const prod = combined >= signMask ? combined - (1 << (2 * n)) : combined;
    return { prod, aBin: toBinSigned(A, n), qBin: toBinSigned(Q, n), rows };
  }

  function renderBooth() {
    const m = Number(document.getElementById('booth-m').value);
    const q = Number(document.getElementById('booth-q').value);
    const n = Number(document.getElementById('booth-n').value);
    try {
      const res = runBooth(m, q, n);
      document.getElementById('booth-summary').textContent =
        `Final Product (A Q) = ${res.aBin} ${res.qBin} = ${res.prod >= 0 ? '+' : ''}${res.prod}`;
      document.getElementById('booth-trace').innerHTML = res.rows
        .map((r) => `<tr><td>${r.a}</td><td>${r.q}</td><td>${r.qm1}</td><td>${r.op}</td></tr>`)
        .join('');
    } catch (err) {
      document.getElementById('booth-summary').textContent = `Error: ${err.message}`;
      document.getElementById('booth-trace').innerHTML = '';
    }
  }

  document.getElementById('booth-run').addEventListener('click', renderBooth);
  document.querySelectorAll('[data-booth]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const [m, q, n] = btn.dataset.booth.split(',').map(Number);
      document.getElementById('booth-m').value = m;
      document.getElementById('booth-q').value = q;
      document.getElementById('booth-n').value = String(n);
      renderBooth();
    });
  });
  renderBooth();

  // ---------- Built-in Browser Self-Test Suite ----------
  document.getElementById('run-selftest-btn').addEventListener('click', () => {
    const statusEl = document.getElementById('selftest-status');
    try {
      const c = computeCache(2 * 1024 ** 3, 8 * 1024 ** 2, 128, 4);
      if (c.addrBits !== 31 || c.directTag !== 8 || c.setTag !== 10) throw new Error('Exp 4 failed');
      const irq21 = evalIrqAt(2.1);
      if (!irq21.commonIrq || !irq21.ack[0] || irq21.ack[1]) throw new Error('Exp 6 failed');
      const aluMul = aluOps[6].fn(4, 3);
      if (aluMul !== 12) throw new Error('Exp 7 failed');
      if (runBooth(6, 5, 4).prod !== 30 || runBooth(-6, 5, 4).prod !== -30) {
        throw new Error('Exp 8 failed');
      }
      statusEl.textContent = 'PASS: All simulator engines verified';
      statusEl.className = 'selftest-status pass';
    } catch (e) {
      statusEl.textContent = `FAIL: ${e.message}`;
      statusEl.className = 'selftest-status fail';
    }
  });
})();
