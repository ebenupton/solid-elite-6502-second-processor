# The Master port's back-port series on the Tube port: the log

The Master port (/Users/ebenupton/elite_master_bp, branch `cpc-backport`, ac16ec3 to 552ed1c) took the CPC port's
findings in about fifty commits, each named by its id in the CPC plan (`docs/MASTER_BACKPORT.md` in the CPC port's
tree); its log is that repository's `docs/BACKPORT_LOG.md`. This port's `master/src` is the Master port's source with
the Tube's conditionals (`_TPART` 1 for the parasite, 2 for the hosts), so each of the Master's commits is merged
here in the Master's order (a three-way merge a file), and the in-tree Master port's disc stays byte-identical with
the Master port's at the matching commit (checked at every step with `build_bp/mref.sh`; at the tip, with the Master
port's dda87f5, the series' last code commit). What the change means for the Tube is decided a commit at a time:
whether the code exists on the parasite, on which side it runs, and whether the room it needs is there. A change
the parasite does not take is kept out of it with `IF _TPART` (and out of the hosts where they assemble the code),
so the Tube's build is as before.

## How it was measured

- **Work**: `tube/tools/twork.mjs` (and `harness/mcompare.mjs --work`, the same figure with the game state compared
  with SNG47's at every iteration): the parasite's own cycles per flight iteration of the gate pilot's run, waits
  (`pfwait`, `rpg`) and the interrupt (`&FE00` on) apart, on the Master host with a 4 MHz parasite. The emulation is
  deterministic: a figure moves only with the code (and with the page crossings that move with it). Every commit's
  figure here is over the run's first 2,500 iterations (2,437 flight iterations: combat, a hyperspace and the
  approach to the planet) unless it says otherwise; the baseline's over 10,000 is 123,836.2 (the handoff's).
- **Gate**: `tube/tools/tgate.sh` (here `build_bp/tgate_d.sh` on a saved build), both hosts: the lockstep replay
  of run1 against SNG47 (16,002 iterations), the pixel and dashboard oracles (the Master port's frames), the saves,
  the crash handler, the station, the dockings, the overlay swaps, the overlay storage, the internal co-processor,
  the dead registers, the sun's parking and the reference proofs, and the speed windows.
- **Stardust**: `tube/tools/tstars.py` (py65, 3,000 calls of STARS against the build before), for every change to
  STL1.

## The commits

"Tube" says what the parasite runs: **applied** (the Master's code runs on the parasite), **Master only** (merged
for the in-tree Master port, the Tube's build unchanged or changed only by blocks that move), **deferred** (merged,
the parasite's part under `IF _TPART` for want of room), **grind** (bytes, no change in what runs). Work is before ->
after on this port; the Master's figure is its own log's. Bytes are the parasite's free space by region (resident
code, overlay S, overlay D), + freed, - spent.

| Commit | Id | Master | Change | Tube | Work before -> after | Saved | Master saved | Bytes |
|---|---|---|---|---|---:|---:|---:|---|
| d29d15f | M1 | fb46d28 | ARCTAN is Area: none, and its table ACT is gone | none (the parasite had already left them out) | 147,198.7 | 0 (identical) | 25 | 0 |
| 90030b3 | M2 | 85987e4 | LASLI2's drawing of the laser lines is gone | applied | (group) | (group) | 0 | R +66 |
| ac4ae02 | B1 | 65ed251 | F_DROK cleared where a frame empties the disc rows it keeps | applied (a fix) | (group) | (group) | 10 | R -4 |
| 0aceb69 | M4 | ee067d7 | SIGHT's tail is gone: H_SIGHT's work is in SIGHT | applied | (group) | (group) | 4 | R +65 |
| 7d1fc5b | M3 | 1eded4b | ylookup worked out, not looked up | Master only (the hosts keep ylookup: r_ypg) | (group) | (group) | 5 | 0 |
| adee7c4 | M5 | ee9ef31 | BOMBOFF's loop of nine lines is gone | applied | (group) | (group) | 36 | R +49 |
| eaa11a6 | M6 | 10d98c3 | DOVDU19 and VNT3 are gone | applied | (group) | (group) | 36 | R +14, D +20 |
| 294b319 | M7 | 78fa20b | TT224's repeated gnum set-up is gone | applied | (group) | (group) | 22 | D +8 |
| 8c5efe0 | Q | 382e457 | Q = 0 at the altitude check | applied | (group) | (group) | 1 | R -2 |
| 271750c | D1 | fca56fd | The disc rows' window clamps are gone | Master only (bank 5 rasteriser) | 147,120.7 | 0 (identical) | 362 | 0 |
| 0f0af7a | F1 | fe476d6 | f_sight2 settles a bit-7 hit in line | applied (no gain in this window; kept, see below) | 147,120.7 -> 147,123.2 | -2.5 | 443 | R +16, S -39 |
| db10cd1 | G7 | 06393b9 | MALW copies back only what MVEIT can have changed | applied | 147,123.2 -> 146,930.3 | 192.9 | 122 | R -26 |
| 3e9c2ac | S7 | 18080f5 | STL1's dead non-record-mode machinery is gone | applied | 146,930.3 -> 146,744.9 | 185.4 | 228 | R +28 |
| c35dd37 | G3 | 84c3c81 | lv_mul by quarter squares | applied | 146,744.9 -> 146,626.3 | 118.6 | 149 | R -28 |
| 8b9c638 | D5 | 3b169af | R_SETBUF patches operands lazily | Master only (bank 5 rasteriser) | 146,626.3 | 0 (identical) | 84 | 0 |
| 1420254 | G9 | bd20628 | ZEKTRAN unrolled | applied | 146,626.3 -> 146,511.0 | 115.3 | 97 | R -29 |
| 671d505 | G10 | 658d588 | MA26: one test of QQ11 OR VIEW, HITCH's z_sign exit in line | applied | 146,511.0 -> 146,426.6 | 84.4 | 78 | R -12 |
| c6aa1c1 | F5 | 4818d77 | F_FRAME skips the calls with nothing to do | applied | 146,426.6 -> 146,365.0 | 61.6 | 66 | R -20 |
| bf976b6 | G13 | bc73db5 | MALC sets INF from malct for slots 0-5 | applied | 146,365.0 -> 146,337.7 | 27.3 | 25 | R -6 |
| a16f469 | G14 | b5b955c | MA15's copy of the ship's energy moves to MA14 | applied | 146,337.7 -> 146,312.5 | 25.2 | 36 | 0 |
| 3115923 | F2 | 0eba103 | f_text2's fast path for one unchanged row | deferred, then applied (fcf680f) | 146,312.5 | 0 (identical) | 150 | 0 |
| 92f1a62 | S4 | 8f067e4 | MU8 in line for MLSA and MLS2A | applied | 146,312.5 -> 146,213.1 | 99.4 | 166 | R -86 |
| 2726a06 | C9 | b89fd8a | PF_HOOK keeps XC, COL, YC and QQ17 only when it makes records | applied | 146,213.1 -> 146,191.9 | 21.2 | 38 | 0 |
| 5c8fc2b | C10 | 17f14f9 | pc_a9 zeroed only when d = 0 | applied | 146,191.9 -> 146,156.6 | 35.3 | 25 | S -1 |
| 7ff4657 | G1 | 323e145 | an indicator is drawn only when its source has changed | applied: hosts as the Master; the parasite sends DIALS' inputs in line | 146,156.6 -> 145,842.4 | 314.2 | 1311 | R -22 |
| a042515 | grind | - | DIALS, DOT, MSBAR and the bulbs at LSO | grind | 145,842.4 -> 145,854.2 | -11.8 | - | R +192, D -203 |
| f89b0e9 | G2 | eae4b29 | MVS4: MAD with alpha and beta patched in | applied | 145,854.2 -> 145,560.0 | 294.2 | 690 | R -196 |
| 3b974fc | G4 | 81c12b6 | NORM's square root by table | deferred (318 resident bytes): not applied | 145,560.0 | 0 (identical) | 332 | 0 |
| e180de2 | G6 | d70a40e | SPS2's A / 10 by a 64-byte table | deferred, then applied (fa917f5) | 145,560.0 | 0 (identical) | 227 | 0 |
| f989f9d | C2 | 192f29d | PC_ROWS: one pass over the thresholds | deferred, then applied (620f5f4) | 145,560.0 | 0 (identical) | 562 | 0 |
| 45a332f | G8 | 1f0f961 | MV45: z -= DELTA in line | deferred, then applied (25c064a) | 145,560.0 | 0 (identical) | 136 | 0 |
| 4e58709 | grind | - | the ship records' fields 18-28 in the frame's scratch | grind (CODE% &177F -> &16FB) | 145,560.0 -> 145,530.3 | 29.7 | - | R +132 |
| 1aacca7 | X1 | dcb92e3 | T1SYNC is in the cold pass | Master only (memory) | 145,530.3 | 0 (identical) | 83 | 0 |
| 32610f7 | S3 | f369b86 | STL1's y - beta * 256 with -beta patched in per pass | applied | 145,530.3 -> 144,879.1 | 651.2 | 598 | R -50 |
| 158424e | S1 | d88bef8 | STL1's multiplies through an offset quarter-square table | applied: its tables in the divide cache's pages, the cache dropped | 144,879.1 -> 144,676.7 | 202.4 | 899 | R +16 |
| d13327c | X2 | 7978aa7 | TKN2 and QQ16 are in HAZEL | moved (code pass to data pass, both resident) | 144,676.7 -> 144,716.8 | -40.1 | -6 | 0 |
| fa09e67 | S2 | 7d848a7 | MLSB skipped when |y_hi| * b < 256 | applied | 144,716.8 -> 144,575.0 | 141.8 | 367 | R -73 |
| 73615ba | C1 | b6df593 | PC_ROWS moves the last call's rows when pf_hold kept the records | deferred (387 bytes of S): not applied | 144,575.0 | 0 (identical) | 1445 | 0 |
| bddd700 | S6 | 701f976 | R_STARPLOT: no clip tests for records inside the window | Master only (the gain is the hosts'; 153 parasite bytes) | 144,575.0 -> 144,568.2 | 6.8 | 226 | 0 |
| 855c8ca | G18 | b998a06 | IRQ1 reads the ADC only when the joystick or the Bitstik is configured | Master only (the hosts' IRQ1; JSTK, BSTK the parasite's) | 144,568.2 | 0 (identical) | 82 | 0 |
| c5585d9 | X3 | e1a708a | shpcol, scacol and UNIV are in HAZEL | moved (both resident) | 144,568.2 -> 144,552.9 | 15.3 | 22 | 0 |
| 3c8e4b4 | D2 | cedbfdb | r_dmb's row loop ends on a sentinel | Master only (bank 5 rasteriser) | 144,552.9 | 0 (identical) | 64 | 0 |
| 0fabdd7 | F3 | b72ab53 | F_FRAME keeps 14 fewer zero-page bytes | applied | 144,552.9 -> 144,341.1 | 211.8 | 213 | R +140 |
| 25c064a | G8 | 1f0f961 | MV45: z -= DELTA in line | applied on the parasite | 144,341.1 -> 144,219.5 | 121.6 | 136 | R -31 |
| fa917f5 | G6 | d70a40e | SPS2's A / 10 by a 64-byte table | applied on the parasite | 144,219.5 -> 143,971.0 | 248.5 | 227 | R -58 |
| b484623 | M9 | - | the pirates' and the hermit's face lists are their originals' | grind (the CPC plan's M9) | 143,971.0 -> 143,987.6 | -16.6 | - | R +175 |
| c983334 | X4 | 9976f20 | RUPLA, RUGAL and RUTOK are in the cold pass again | Master only (memory; overlay D's on the Tube) | 143,987.6 | 0 (identical) | -1 | 0 |
| a305ee6 | S8 | 235d39f | STL1's kill tests and screen coordinates from two tables | Master only (512 bytes for 60 cycles) | 143,987.6 | 0 (identical) | 60 | 0 |
| 1c6e2ae | X5 | 06a182f | the kept rows' bank 5 part is in the shared region | Master only (memory) | 143,987.6 | 0 (identical) | 3 | 0 |
| 835c5c9 | D2b | 88b4b15 | r_dmb: r_dpe's head in line | Master only (bank 5 rasteriser) | 143,987.6 | 0 (identical) | 71 | 0 |
| c55cd47 | D3 | c424df2 | A row whose right end alone moved: r_dpr | Master only (bank 5 rasteriser) | 143,987.6 | 0 (identical) | 227 | 0 |
| f1e3dfc | S11 | 455787e | KILL1's three DORNDs in line | deferred (48 resident bytes): not applied | 143,987.6 | 0 (identical) | 61 | 0 |
| a8f61b4 | X6 | 7499598 | R_INIT is in the glue area | Master only (memory) | 143,987.6 | 0 (identical) | -6 | 0 |
| 0631924 | D4 | 188ba21 | Black strips: r_swk, a black copy of r_sw | Master only (bank 5 rasteriser) | 143,987.6 | 0 (identical) | 359 | 0 |
| c982d30 | M8 | - | one shared empty detail list | grind (the CPC plan's M8); the layout a page lower | 143,987.6 -> 143,984.1 | 3.5 | - | R +18 (then -256), S +256 |
| ea84b50 | G5 | dda87f5 | SCAN's deferred erase | Master only (the Tube's SCAN is split) | 143,984.1 -> 143,985.5 | -1.4 | 124 | 0 |
| 620f5f4 | C2 | 192f29d | PC_ROWS: one pass over the thresholds | applied on the parasite | 143,985.5 -> 143,517.5 | 468.0 | 562 | S -82 |
| fcf680f | F2 | 0eba103 | f_text2's fast path for one unchanged row | applied on the parasite | 143,517.5 -> 143,390.7 | 126.8 | 150 | S -151 |
| db2b93f | fix | d47cbcf | MA14: a hit on the station or a super-ship skips G14's stores (ma14k) | applied (a fix: the soak's finding, below) | not measured (two branch targets) | - | 0 | 0 |

(group): M2, B1, M4, M3, M5, M6, M7 and Q were measured together: 147,198.7 -> 147,120.7 (78.0 saved).
F2, G4, G6, C2 and G8 appear twice: merged first (the Tube's build unchanged), applied on the parasite later.
The tip, over the first 2,500 iterations: **147,198.7 -> 143,390.7, 3,808.0 saved (2.6%)**; over all 10,000 (the
planet's approach and the sun included): **123,836.2 -> 118,369.9, 5,466.3 saved (4.4%)**, 23.84 -> 23.88 it/s with
the Master host (held by the 25 a second cap). The full gate passes on the tip on both hosts (TUBE-REPORT.md).

## The byte ledger

Free bytes in the space view's memory after each step (R: resident code's gap, S: overlay S, D: overlay D, which
the space view cannot use). The resident code and S are one pool in steps of a page: the resident code's end decides
where the aligned tables and the overlay region start, so a resident gap of more than a page moves them a page
lower and gives S the page.

| Step | R | S | D | How, and its cost in flight |
|---|---:|---:|---:|---|
| Baseline (77a37b3) | 1 | 116 | 6,420 | |
| M2, B1, M4, M5, M6, Q (the predecessor's) | 189 | 116 | 6,448 | dead code out (0 cycles) |
| F1 | 205 | 77 | 6,448 | f_sgs into f_sight2, in S |
| G7, S7, G3, G9, G10 | 138 | 77 | 6,448 | spent on the changes |
| F5, G13, S4, C10, G1 | 4 | 76 | 6,448 | spent |
| **grind: LSO** | 196 | 76 | 6,245 | DIALS, DOT, MSBAR, the bulbs (192 bytes) at LSO, the original's sun line heap, unused on the parasite: 0 cycles (+12 by the move's page crossings) |
| G2 | 0 | 76 | 6,245 | spent |
| **grind: F_RP's fields 18-28 into the frame's scratch** | 132 | 76 | 6,245 | the ball line heaps' tails (F_SR's lifetime), CODE% &177F -> &16FB: 0 cycles (-30 by page crossings) |
| S3 | 82 | 76 | 6,245 | spent |
| **S1, with the divide cache dropped** | 98 | 76 | 6,245 | SQTL/SQTH in the cache's two pages; the cache's code out (+16); the cache's worth is in S1's net figure |
| S2 | 25 | 76 | 6,245 | spent |
| **F3** | 165 | 76 | 6,245 | a change that frees (14 zero-page bytes not kept) |
| G8, G6 on the parasite | 76 | 76 | 6,245 | spent |
| **grind: M9** | 251 | 76 | 6,245 | the pirates' and the hermit's face lists shared: about 18 cycles a ship |
| **grind: M8**, and the page | 13 | 332 | 6,501 | one empty detail list (0 cycles); the resident code 18 bytes lower, below a page: the region a page lower |
| C2, F2 on the parasite | 13 | 99 | 6,501 | spent |

Every grind step cost nothing in flight but the page crossings that move with the code, but M9 (about 18 cycles a
ship drawn, to test the type and, when the kind of list changes, patch f_ship's hue fetch).

## Not done, and why

| Id | Master saved | Bytes needed on the parasite | Why |
|---|---:|---|---|
| C1 | 1,445 | 387 of S | The largest of the series, but after C2 and F2 the space view has 112 bytes (13 resident, 99 S), and C1 alone would have needed 42 more than there were before C2 (345). The cheaper grinds are used; what is left is the trade below. |
| G4 | 332 | 318 resident (nrsq 126, SQRTT 192) | 1.0 cycle a byte; no room. |
| S11 | 61 | 48 resident | 1.3 a byte; no room after C2 and F2, which rate higher. |
| S8 | 60 | 512 of tables (less 19 of code) | 0.12 a byte: the series' lowest. |
| G5 | 124 | about 150 resident, and its own parasite halves (the Tube's SCAN is split: the parasite works out the blip and sends it, the hosts draw it) | 0.7 a byte, and a design of its own. |
| S6, G18 | 226, 82 | 153 (S6) | The hosts' code (R_STARPLOT, IRQ1): no parasite work saved. G18's test reads the parasite's JSTK and BSTK. |
| M3, D1, D2, D2b, D3, D4, D5, X1-X6 | | | The Master's bank 5 disc rasteriser and memory moves: the Tube's disc rows are the parasite's (p-disc.asm) and its hosts draw spans. |

**The trade left for the user.** The predecessor's ledger listed one trade that would fund C1, G4, S11 and F2's
like: LL9's vertices' dot products in line (commit 23e8127, from the Electron port's findings) cost the resident code
654 bytes for about 288 cycles an iteration on average over the Master's gate run (0.44 a byte, cheaper than C1's
3.7), but are worth about 3,200 cycles a ship in combat. Undoing it for the parasite would free the room for C1 (and
G4) at that worst case: a design decision, not taken here. (The ship edge lists, which nothing on the parasite
reads, 2,596 bytes: leaving them out was set aside on the user's direction earlier, TUBE-REPORT.md, the dumbhost branch's third
pass.)

## The soak (Commander Claude, 22-23 December)

elite-agent (`~/elite-agent` 4114559, agentd built by `master/tools/agentplay/build.sh`) played SNG47 while the Tube
replayed every keyboard and joystick read in lockstep (`campaign.mjs --deadregs`, three sessions at a time, then one: `--plan
soak`, `soak2` and `soak3` at `--scale 0.18`; soak2 and soak3 are new, the same kinds of play with elite-agent's
other modes, other seeds and the commanders soak leaves out). 24 sessions, 12 with the Master host and 12 with the
Model B host: 591,806 iterations compared (321,516 and 270,290), 749 game minutes, in elite-agent's modes curious,
efficient, fair, keyboard, nomission and load (two careers loaded from earlier sessions' discs), from Jameson and
six other commanders (one session, s907, played twice: below); all eight galaxies, both missions' briefings and
debriefings (but DEBRIEF2), 51 deaths, 30 escape pods, 33 energy bombs, 112 missiles, 57 galactic hyperspace jumps,
114 dockings, cargo and fuel scooped, and the disc menu 293 times with its error cases (65 filing-system errors,
every one in both machines at the same read), the save files compared after every disc access. Before it, a short
session on the unmodified 77a37b3 ran clean on both hosts and replayed clean (the set-up proved), and
`tube/tools/tbadsave.mjs` passes on both hosts (9 bytes each).

**One finding, caused by the back-port, fixed (db2b93f).** soak-cur-gear-s907 (Master host, equipped, curious)
diverged at iteration 14,097: K% slot 1's energy, SNG47 240, the Tube 2, after the agent's laser hit the station.
G14 (a16f469) put the store of the energy into the ship's block after MA14's STA INWK+35, and two branches still
went to the original's MA14+2, now that store: a hit on the station wrote SST (2), and a hit on a Constrictor or
Cougar by a laser other than military wrote the laser power. replay.mjs reproduces it on e9f592e and on the in-tree
Master port at dda87f5 (the Master port's own bug, which its soak found the same night: its d47cbcf); 77a37b3
replays clean. db2b93f merges d47cbcf (both branches to ma14k, past both stores; two branch offsets on the Tube);
the cut log (`master/tools/agentplay/repro/tube-ma14-station-energy.jsonl`) replays clean on db2b93f on both hosts,
the session played again on it from the start is clean to its end (23,314 iterations), and the full gate passes on
both hosts (TUBE-REPORT.md). 8 of the sessions (205,317 iterations) ran on db2b93f, the rest on e9f592e.

**Pre-existing, recorded.** soak2-key-gear-s971 (Model B host, keyboard) reports one observable: the roll marker not
found on SNG47's dashboard (ref -1, the Tube's at 30) for 7 iterations from 1,605, just after a missile; it replays
the same on 77a37b3, and the game state matches throughout. soak2-key-mission2-s967 ended as `hang-both` (both
machines in DFS at the same read, the original's own behaviour with an empty drive).

**Pixels.** fbreplay.mjs (the Master port at dda87f5) against tfbreplay.mjs over the first 4,000 iterations of three
sessions (soak-cur-jameson-s901, soak-cur-deadly-s902, soak2-eff-jameson-s961), each on both hosts: 10,196 frames
(10,197 with the Model B host) and 3,437 dashboards matched, 0 mismatched (1 to 5 sampling gaps a run).

## Tooling changed with the code

- `tube/tools/tstars.py` as the Master's `test_stars.py` for S4: GFORCE, the glue's, may move (each build's own).
- `harness/msavetest.mjs` (S1: HAZEL's data from `&C000`), `harness/mfbcmp.mjs` (G5's `--dash`),
  `harness/msunslot.mjs` (a831ec8: SUNUP's watch), as the Master's.
- `master/tools/streams.py`: a frame pass `Area: lso` (the LSO grind), checked by `tube/build.sh`'s map of the
  parasite.
- `tube/tools/facesx.py` (new): the parasite's copy of the face lists with M9's and M8's sharing, made by
  `tube/build.sh`.
- `build_bp/` (not in the repository): `step.sh`, `port.sh`, `rescode.py` (CODE%'s conflict, now any parasite
  value), `tq.sh` (twork on saved builds), `tgate_h.sh` (the gate a host at a time).
