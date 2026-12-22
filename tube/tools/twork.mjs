// twork.mjs: the parasite's work per flight iteration over the gate pilot's
// run (harness/mcompare.mjs --tube's: mpilot.mjs's pilot and commander patch,
// the boot's leftovers seeded from SNG47 at TT170), on the Tube build. The
// measure of a change to the parasite's code: the game state is SNG47's at
// every iteration, so the run is the same in any build that passes the gate,
// and what moves is the parasite's own cycles.
//
//   node tube/tools/twork.mjs [--host Master|B] [--disc d] [--psyms s]
//        [--iters 10000] [--top 0] [--out file.json]
//
// tworklib.mjs says what is counted (work, irq, wait; the host's cycles).
// harness/mcompare.mjs --tube H --work prints the same line for its
// candidate, with the game state compared.
// --top N lists the N labels with the most work (a label's range runs to the
// next label; the overlay region's labels by the overlay that is in).
import { writeFileSync } from "fs";
import { runElite, loadSyms, ROOT } from "../../harness/mlib.mjs";
import { makePilot, patchCommander } from "../../harness/mpilot.mjs";
import { parseArgs } from "../../harness/args.mjs";
import { makeWork } from "./tworklib.mjs";

const a = parseArgs({ host: "value", disc: "value", psyms: "value", iters: "value", top: "value", out: "value" });
const HOST = a.host || "Master";
const DISC = a.disc || `${ROOT}tube/build/elite-tube.ssd`;
const PSYMS = a.psyms || `${ROOT}tube/build/psyms.txt`;
const sy = loadSyms(PSYMS);
const ITERS = +(a.iters || 10000);
if (!process.env.TUBEMHZ) process.env.TUBEMHZ = HOST === "B" ? "3" : "4";
const REF = `${ROOT}master/reference/elite-master-sng47.ssd`, RSYMS = `${ROOT}master/reference/symbols.txt`;

// the boot's leftovers (mcompare.mjs --seed boot): the reference's state at TT170
const ref = await runElite({ disc: REF, syms: loadSyms(RSYMS), pilot: makePilot(), iters: 1, maxSecs: 200, patch: patchCommander });
if (!ref.init) throw new Error("reference run did not reach TT170");
const seedBoot = (cregions, written, rb) => {
    const out = [];
    let o = 0;
    for (const [, n, name] of ref.regions) {
        const c = cregions.find(r => r[2] === name);
        if (c && c[1] === n) for (let i = 0; i < n; i++) if (!written.has(c[0] + i) && rb(c[0] + i) !== ref.init[o + i]) out.push([c[0] + i, [ref.init[o + i]]]);
        o += n;
    }
    return out;
};
const w = makeWork(sy, { top: a.top, psyms: PSYMS });
const r = await runElite({
    disc: DISC, syms: sy, pilot: makePilot(), iters: ITERS, maxSecs: 4 * ITERS, patch: patchCommander, seedBoot, tube: HOST,
    onIter: (i, s, res) => w.onIter(i, res),
});
console.log(w.report(`twork ${HOST} (${process.env.TUBEMHZ} MHz), ${r.iters} iterations`) + (r.error ? " STOPPED: " + r.error : ""));
for (const l of w.top()) console.log(l);
if (a.out) writeFileSync(a.out, JSON.stringify({ disc: DISC, host: HOST, iters: r.iters, ...w.result() }));
process.exit(r.error || r.iters !== ITERS ? 1 : 0);
