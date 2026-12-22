// tworklib.mjs: the parasite's work per flight iteration (tube/tools/twork.mjs,
// harness/mcompare.mjs --work): a hook on the parasite's instructions,
// installed at the run's first iteration.
//   const w = makeWork(sy, { top, psyms });  onIter: (i, s, res) => w.onIter(i, res)
//   w.report(label) -> the line; w.result() -> { flight, work, irq, wait, host, prof }
// A flight iteration is TT100 to the next TT100 with exactly one MLOOP
// between them (harness/mcompare.mjs's flightRates, the Master port's
// profile). Of the parasite's cycles in those iterations:
//   work   its own: everything but the two below
//   wait   from the entry of pfwait (the flip's turn) or rpg (the ring full)
//          to the return to its caller: the host's time, not the parasite's
//   irq    the instructions in the top two pages (&FE00 on: pirq and its
//          unrolled sends, the ring drained by interrupt), whose number moves
//          with the host's timing
// and "host" is the host's cycles (2 MHz) those iterations took: the speed.
// Cycles are the parasite's own (not divided by its clock's multiple).
import { readFileSync } from "fs";

export function makeWork(sy, opts = {}) {
    const TOP = +(opts.top || 0);
    // labels, for the profile: resident and overlay S's (the others), overlay D's (X_C)
    const labs = { m: [], S: [], D: [] };
    if (TOP) {
        const seen = new Set();
        for (const m of readFileSync(opts.psyms, "utf8").matchAll(/'([^']+)':(\d+)/g)) {
            const k = m[1], v = +m[2];
            if (seen.has(k) || v < 0x0800 || /^(CODE|LOAD)/.test(k)) continue;
            seen.add(k);
            const inO = v >= sy.OVL_START && v < 0xFB00;
            labs[inO ? (k.endsWith("_C") ? "D" : "S") : "m"].push([k, v]);
        }
        for (const l of Object.values(labs)) l.sort((x, y) => x[1] - y[1]);
    }
    const labelOf = (pc, ram) => {
        const inO = pc >= sy.OVL_START && pc < 0xFB00;
        const lab = labs[inO ? (ram[sy.ovl_cur] === 1 ? "D" : "S") : "m"];
        let lo = 0, hi = lab.length - 1, r = "?";
        while (lo <= hi) { const m = (lo + hi) >> 1; if (lab[m][1] <= pc) { r = lab[m][0]; lo = m + 1; } else hi = m - 1; }
        return r;
    };
    const WAITS = ["pfwait", "rpg"].map(n => sy[n]).filter(v => v !== undefined);
    let installed = false, myIter = 0, prevTT = -1, hostAt = 0;
    const tot = { n: 0, work: 0, wait: 0, irq: 0, host: 0 }, cur = { work: 0, wait: 0, irq: 0 };
    const prof = new Map(), curProf = new Map();
    const onIter = (i, res) => {
        myIter = i + 1;
        if (installed) return;
        installed = true;
        const t = res.tube.t, par = t.par, ram = par.memory;
        let granted = par.cycles;
        { const ex = par.execute; par.execute = function (c) { granted += c * this.cpuMultiplier; return ex.call(this, c); }; }
        const pcyc = () => granted - par.cycles;
        let last = pcyc(), lastPc = -1, wait = null;
        t.addParHook(pc => {
            const now = pcyc(), d = now - last;
            last = now;
            if (lastPc >= 0) {
                if (wait) cur.wait += d;
                else if (lastPc >= 0xFE00) cur.irq += d;
                else { cur.work += d; if (TOP) { const k = labelOf(lastPc, ram); curProf.set(k, (curProf.get(k) || 0) + d); } }
            }
            if (wait && pc === wait.ret && par.s === wait.s) wait = null;
            else if (!wait && WAITS.includes(pc)) {
                const ret = ((ram[0x100 + ((par.s + 1) & 255)] | ram[0x100 + ((par.s + 2) & 255)] << 8) + 1) & 0xffff;
                wait = { ret, s: (par.s + 2) & 255 };
            }
            if (pc === sy.TT100) {
                const h = t.hostCycles();
                if (prevTT >= 0 && myIter === prevTT + 1) {
                    tot.n++; tot.work += cur.work; tot.wait += cur.wait; tot.irq += cur.irq; tot.host += h - hostAt;
                    for (const [k, v] of curProf) prof.set(k, (prof.get(k) || 0) + v);
                }
                cur.work = cur.wait = cur.irq = 0; curProf.clear();
                prevTT = myIter; hostAt = h;
            }
            lastPc = pc;
            return false;
        });
    };
    const per = v => (v / tot.n).toFixed(1);
    return {
        onIter,
        report: label => `${label}: ${tot.n} flight iterations: work ${per(tot.work)} cycles an iteration, irq ${per(tot.irq)}, wait ${per(tot.wait)}; host ${per(tot.host)} cycles an iteration, ${(2e6 * tot.n / tot.host).toFixed(2)} it/s`,
        top: () => [...prof.entries()].sort((x, y) => y[1] - x[1]).slice(0, TOP).map(([k, v]) => `  ${k.padEnd(20)} ${(v / tot.n).toFixed(1).padStart(9)}  ${(100 * v / tot.work).toFixed(2).padStart(6)}%`),
        result: () => ({ flight: tot.n, work: tot.work / tot.n, irq: tot.irq / tot.n, wait: tot.wait / tot.n, host: tot.host / tot.n,
            prof: Object.fromEntries([...prof.entries()].sort((x, y) => y[1] - x[1]).map(([k, v]) => [k, +(v / tot.n).toFixed(2)])) }),
    };
}
