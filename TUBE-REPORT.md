# Tube Elite: report

Branch `tube` in `~/elite-full-tube` (not pushed, not merged); the latest work on `tubediscs` in `~/elite-full-tubeplanets`, published as github.com/ebenupton/solid-elite-6502-second-processor. One disc
for both hosts, `tube/build/elite-tube.ssd` (a BBC Master, or a BBC Micro
Model B with 64K of sideways RAM, with a 6502 Second Processor), built by
`sh tube/build.sh` (which also builds everything below; `sh master/build.sh`
first).
Maps and protocol: `docs/TUBE-MAP.md`; the plan with what happened:
`docs/TUBE-PLAN.md` section 7.

## The lens flare in every view (branch `cpc-backport`, 2026-12-24)

The Master port's 277d85c: `f_flt` (master/src/gfx-flare.asm) no longer
requires the front view (`LDA VIEW : ORA F_SUX+1 : ORA F_SUY+1` became
`LDA F_SUX+1 : ORA F_SUY+1`), and nor does the parasite's `fl_arm`
(tube/src/p-probe.asm), which arms the probes on the same tests: the sun in
the rear and side views now has its flare. `F_SUX` and `F_SUY` are `SUN`'s
projection for the view on show; the probes, `FL_BEH` and the dirty rows
know nothing of the view. The in-tree Master port's disc is byte-identical
with 277d85c's.

The pixel references are made again from it (scratch/master-ref.ssd,
scratch/fbref, scratch/dashref; the old ones kept as master-ref-f40b8a8.ssd,
fbref-prev-f40b8a8 and dashref-prev-f40b8a8). Against the old reference
run1's frames change in two stretches, 7190-7306 and 14158-14909, the
sun in the left view (and in the right view at 7306), flared now; the
dashboard is unchanged (4,968 matched). tfbreplay.mjs --dumpn over
7185-7310 shows the flare drawn in the left view, both buffers, and
nothing left of it after the change to the right view.

The gate (tube/tools/tgate.sh, MAXJ=1) passes on both hosts: the Master
port byte-identical, lockstep 16,002 and TUBEINT 602 clean, storage 100
pages 0 differ, pixels 15,325 and dashboard 4,967 matched 0 mismatched,
saves, crash, station, docking, overlays (none within the space view), the
sun's parking, dead registers and the reference proofs. Flight 1000-1400:
23.46 it/s with the Master host (85,269 cycles; 85,270 before) and 20.73
with the Model B host (96,492; 96,592). The frozen rear-view scene (tbench
--pin --scene rear; its sun is not in the rear view): 24.25 and 18.24 it/s
(the README's 24.28 and 18.30, within noise).

## The Master port's back-port of the CPC port's findings (branch `cpc-backport`, 2026-12-22)

The Master port took the CPC port's findings in about fifty commits (its
`cpc-backport`, ac16ec3 to dda87f5: 120,599 to 110,240 cycles a flight
iteration, 8.6%). They come here in the Master's order, each merged into
master/src as it is (the in-tree Master port's disc is the Master port's
at every step: byte-identical with dda87f5's at the tip), and each decided
for the Tube on its own: whose code it is (the parasite's, the hosts' or
neither's), and whether the parasite has the room. docs/BACKPORT_LOG.md
has every commit, its figure and its bytes.

**What the parasite runs.** The game logic's changes (G7, S7, G3, G9,
G10, G13, G14, G2, G6, G8, F3) and the stardust's (S4, S3, S1, S2), the
frame layer's (F1, F5, F2) and the planet's (C9, C10, C2), with the dead
code out (M1, M2, M4, M5, M6, M7) and B1's fix. G1 is the hosts' DIALS as
the Master's; on the parasite DIALS now sends its 14 inputs in line (314
cycles an iteration). S1's offset quarter squares take the two pages of
STL1's divide cache, which goes (STL1 divides every time; t_evict makes the
tables again after overlay T has been in): net 202 cycles. Left out: C1
(387 bytes of S), G4 (318 resident), S11 (48), which there is no room for,
S8 (0.12 cycles a byte), G5 (the Tube's SCAN is split between the two
processors), and the hosts' or the Master's own (S6, G18, D1-D5, M3, X1-X6).

**The room.** The space view had 1 resident byte and 116 of S. Freed
without a cost in flight: LSO, the original's sun line heap, unused on the
parasite, holds 192 bytes of the dashboard's parasite halves (copied there
from overlay D by COLD); F_RP's last eleven arrays go to the ball line
heaps' tails as frame scratch (CODE% &177F to &16FB); the pirates' and the
hermit's face lists are their originals' with a hue table each (the CPC
plan's M9, about 18 cycles a ship) and the empty detail lists one (M8);
F3 frees 140. The resident code then ends below a page boundary, so the
aligned tables and the overlay region start a page lower (&B700) and S
gains the page. At the tip: 13 resident bytes and 99 of S free.

**The measure.** The parasite's own work a flight iteration of the gate
pilot's run (tube/tools/twork.mjs, the Master host, a 4 MHz parasite),
waits and interrupts apart, over the first 2,500 iterations: 147,198.7 at
77a37b3, 143,390.7 at the tip, 3,808.0 saved (2.6%).
Over all 10,000 iterations (the planet's approach and the sun included):
123,836.2 at 77a37b3, 118,369.9 at the tip: 5,466.3 saved (4.4%), at
23.88 iterations a second with the Master host (23.84).

**The gate** (tgate.sh, both hosts, on the tip): PASS. The in-tree Master port
byte-identical with the Master port's dda87f5 disc; on both hosts the
lockstep against SNG47 (16,002 iterations, 0 findings), the internal
co-processor (Master), the storage (100 pages, 0 differ), pixels (15,327
matched, 0 mismatched) and dashboard (4,968 matched, 0 mismatched),
saves, crash, station, dockings, overlays (none within the space view),
the sun's parking, dead registers (MCOMPARE PASS) and the reference's
proofs. The baseline's gate (77a37b3) ran its Master-host half to the same
results first, to prove the harness. Flight iterations 1000-1400: 23.45 a
second with the Master host (85,270 cycles an iteration; 23.35 and 85,657
at 77a37b3) and 20.71 with the Model B host (96,592; 20.45 and 97,789).
The parasite's work over the gate pilot's 10,000 iterations with the
Model B host (3 MHz): 116,367.2 cycles a flight iteration, 22.78 it/s.

**The soak** (Commander Claude, 22-23 Dec; docs/BACKPORT_LOG.md, "The
soak"): elite-agent against SNG47 with the Tube in lockstep, 24 sessions
(12 a host), 591,806 iterations compared, 749 game minutes, every
elite-agent mode but nosave, all eight galaxies, deaths, pods, bombs,
galactic jumps, dockings, scooping, the disc menu and its errors, two loaded
careers. One finding, the back-port's: G14's store of a hit ship's energy
had become the target of MA14+2, so a laser hit on the station wrote 2 as
its energy (and one on a Constrictor or Cougar, by a laser other than
military, the laser power). The Master port's own bug (b5b955c), fixed there
the same night (d47cbcf) and merged here (db2b93f): the repro and the
session clean on both hosts, and the full gate (build_bp/tgate_d.sh with
MAXJ=1, against the Master port's d47cbcf disc) passes on both hosts:
lockstep 16,002 and TUBEINT 602 clean, storage 100 pages 0 differ, pixels
15,327 and dashboard 4,968 matched 0 mismatched, saves, crash, station,
docking, overlays (none within the space view), the sun's parking, dead
registers and the reference proofs; flight 1000-1400 23.45 it/s (Master
host) and 20.71 (Model B host), as before. Pixels over three soak sessions
(4,000 iterations each, both hosts): 0 mismatched. The frozen scenes
(tbench.mjs) on e9f592e against 77a37b3: the parasite's work 0.3 to 2.2%
less in every scene (README's table).

## No stars, sun or flare through the station from inside it (branch `tubediscs`, 2026-11-25)

The Master port's change (its renderer.md, "Inside the station"; the
full-master commit before this one, in master/src). The game docks only
once the station's centre is within 127 of us on every axis, but the
slot's face is 160 from a Coriolis station's centre (196 for the Dodo), so
for the last two or three iterations of every docking we are inside the
station's hull, where LL9's part 5 finds every face turned away and the
station draws nothing: the stars, the sun and the lens flare beyond it
showed through. F_SHIP, recording the station with none of its faces
visible, sets the star count at ff_stars to 0, and F_PLANET, recording the
sun after it, takes GSUNON from the same byte, so the frame sends no stars
(C_STARS with none: the host's erase has emptied that buffer's records),
no sun (its disc goes through the disc heap's incremental path, as a disc
that has left the screen) and no flare; f_reset puts the count back. All
of it is on the parasite: the host draws what it is sent, as before.

The parasite's resident frame layer grows by 22 bytes (13,306 to 13,328),
to 1 byte below the divide cache's page (&AF00): 23 bytes were free there.
The star count serves as the flag, so it needs no variable and no test at
ff_stars. Overlay S and the hosts are unchanged.

tube/tools/tdockview.mjs flies the scene on either host (harness/
mdockview.mjs's): a docking run into the slot, and a station we sit
inside and then leave.

By tbench --pin (all seven scenes a run), the parasite's work moves by
-61 to +273 cycles an iteration with the Master host (beachball +273,
+0.3%, a scene with no station: the frame layer's code moves by up to 22
bytes) and -7 to +161 with the Model B host (combat +161, +0.3%); docking
-17 and +87, zone +48 and +71.

The gate (both hosts): PASS. The Master port byte-identical with
scratch/master-ref.ssd, made again from this build, as were scratch/fbref
and scratch/dashref (fbreplay.mjs over run1: its frames are the last
reference's, 0 mismatched, as run1 docks with the docking computer's
instant docking and is never inside the station); lockstep, the
internal co-processor, the storage, pixels (15,330 matched, 0
mismatched) and dashboard, saves, crash, station, dockings, overlays (none
within the space view), the sun's parking, dead registers and the
reference's proofs on both hosts. Flight iterations 1000-1400: 23.35 a
second with the Master host (85,657 cycles an iteration) and 20.45 with
the Model B host (97,789).

## The Model B host's hand-off to the MOS; two more of the circle engine's (branch `tubediscs`, 2026-11-25)

**The Model B host's interrupts.** irqm, the Model B host's IRQ1V
handler, takes timer 1 (the rupture's two points a field), the vsync and
register 4's requests and passes anything else to the MOS through hbirqv,
which nothing set: such an interrupt jumped through &0000 and crashed the
host. hstart now keeps the MOS's IRQ1V there. With that, the hand-off had
the Model B port's race: timer 1 firing after irqm read the flags and
before the MOS did was taken by the MOS for its clock and cleared, and the
point was lost. hb_t1init now hides timer 1 in the MOS's mask for the
system VIA (&0279), so the MOS never sees it and irqm always does. Nothing
the game enables reaches the hand-off today; a disc command, a future
source or another machine could. tube/tools/tadcrace.mjs raises CB1 (the
ADC's end of conversion, its interrupt turned on) 0 to 400 cycles before
each firing of timer 1: with the fix, 1,500 fields all with both points;
at the parent, the host crashed at the first; with the vector set and the
mask not, 89 of 1,500 fields lost a point. The Master host and the Master
port pass the MOS nothing: no change there.

**pms_core's a and K2 in the record, and pm_fdiv in one loop**, the Master
port's 83cfe49 and d913aa2 (from the Model B port's daad854 and 73d6c41),
on the parasite in overlay S: 23 bytes of S (93 -> 116 free to the ring).
By tbench --pin, the changed routines are faster wherever a planet is
drawn (the record's copy, 36 cycles an iteration; about 15 cycles a
division); some scenes read up to 62 cycles more in code they do not
change (L_REC, MALC, MALW, the frames' work about 1%), as the frames fall
against the host. The gate at the tip (both hosts, all three commits):
PASS; flight iterations 1000-1400 at 23.32 a second with the Master host
(85,751 cycles an iteration) and 20.45 with the Model B host (97,787).

## The Model B port's findings, by way of the Master port (branch `tubediscs`, 2026-11-25)

Three of the Model B port's speed findings, as the Master port took them
(its 1480b14 and 1ccc086), each one commit with the parasite's and the
hosts' parts, the in-tree Master port's disc byte-identical to the Master
port's at the matching commit: jumps to the next instruction and branches
over a JMP gone from the renderer (on both hosts: the repair's and
R_RESETBUF's falls, the disc window's and the line clipper's direct
branches, R_POLY's r_pf8 in the hosts' build and the 8-bit DDA's st; on
the parasite: F_SHIP's fsh_done, f_behind, f_plrows, SP2 into cpdot and
PF_HOOK's pfh9 and pfh3h), and, in one commit, PR_PUT calling pr_ins,
which returns by RTS, and pc_circ setting the products' pointers' high
bytes once a circle (the circle engine is the parasite's, in overlay S).
Room: overlay S 62 bytes (31 -> 93 free to the ring), the parasite's
resident code 12 (the gap before the divide cache 11 -> 23), each host's
bank 7 3 (Master host 2,604 free, Model B host 1,984).

tube/tools/tbench.mjs --pin (new: the stardust and RAND put in with the
scene, as the Master port's mbench --pin), one scene a run, the parasite's
cycles (in host cycles) less its waits and its Tube traffic, by profile,
before and after the two commits, Master host / Model B host:

| Scene | Before | After |
|---|---:|---:|
| Flight | 40,967 / 54,442 | 40,906 / 54,366 |
| Combat | 21,110 / 27,947 | 21,116 / 27,903 |
| Beach ball | 41,005 / 54,580 | 40,972 / 54,496 |
| Sun | 34,812 / 46,848 | 34,782 / 46,838 |
| Docking | 54,412 / 72,669 | 54,366 / 72,645 |
| Zone | 66,263 / 88,330 | 66,253 / 88,253 |
| Rear | 40,424 / 53,741 | 40,408 / 53,722 |

The changed routines are faster wherever they run; the circle engine's
rows' loop, moved down in overlay S, gives some of its gain back in page
crossings (pr_dx, pr_hup), and the frames' work in code these do not change
(L_REC, LL48, MALC, MALW) moves by up to 1% with how the frames fall
against the host: one commit measured alone shows rises of up to 26
cycles in a scene (0.06%) from these, and the Master host's combat is 6
cycles up over the two (its frames held by the 25 a second cap).

Both commits pass the gate together (tgate.sh, both hosts, at the
second: lockstep clean over run1's 16,002 iterations, pixels and panel
against scratch/fbref and scratch/dashref made again from the Master
port's 1ccc086, 0 mismatched; the old ones kept as fbref-pre1125 and
dashref-pre1125). Flight iterations 1000-1400 run at 23.29 a second with
the Master host (85,873 cycles an iteration) and 20.39 with the Model B
host (98,096). The Model B port's MULT3 change does not apply (the
Master's MULT3, the parasite's too, makes its products in line with no
path for sums of 256 or more), and its painter and one-bank disc layer
changes do not either: the disc rows are made on the parasite and sent as
spans.


## The Electron port's findings, by way of the Master port (branch `tube-electron-wins`, 2026-11-23)

The Master port's series of the Electron port's speed findings arrives on
the Tube as it is, one commit for each of the Master port's, with the
parasite's and the hosts' parts: the planet's boundary rows with no call
and PF_HOOK's smaller save set, the text steps over the rows in use, the
one-byte stars erased by a store and the dots' two pixels at once (the
hosts'), LL9's scaling looked up in LL21T, part 5's faces and the
vertices' dot products in line, STL1 with no call, the row runs entered
by a jump (both hosts, at full strength), the hangar's routines in the
cold pass (overlay D's already on the parasite), STL1's divide cache, the
polygon edges with no call, the steep edges' own loops (on the parasite
the one-pass generator's own steps), the unclipped polygons' short edge
head, the circle engine's in-lining and L_REC's dot products in line. At
every commit the in-tree Master port's disc is byte-identical to the
Master port's at the matching commit. Nothing was left out or shrunk for
want of room; the parasite runs every change at full strength.

Every commit of the series passes the gate (tgate.sh, both hosts; the
harness and docs commits leave the disc as it was). At the tip, flight
iterations 1000-1400 run at 23.28 a second with the Master host (85,910
cycles an iteration) and 20.35 with the Model B host (98,268); the sun
window 4000-4300 at 24.91 and 24.89. The rest of the Electron port's
list does not apply here, as on the Master port (its README, part 9):
the projection's division and the ship blocks' unrolled copies were here
already, the disc rows are made on the parasite and sent as spans, and
phase B's kept character row and the painter's routines jumped to and
back were left out as too small for a fast stack (under 0.2% each by the
Electron's measurements).

The room, in bytes of the space view's memory (resident code, S, the
ring), each made first in the commit that needed it (the planet's rows,
the vertices' dot products, STL1 with no call and its divide cache), in
the series' order (docs/TUBE-MAP.md's
"The memory account" has every region before and after):

| Move | Resident | Elsewhere |
|---|---:|---|
| The sound's VIA writes left out (the fix below) | -12 | D -51 |
| SNE into overlay D (only FMLTU2 reads it) | -48 | D +48 |
| Deleting typed text (F_DELCHAR, f_delchar0) into overlay D, behind G_DELCHAR | -50 | D +52 |
| f_drule into overlay D (f_drule_d, behind a stub) | -65 | D +72 |
| The frame's scratch in the ball line heap, the state below WP | -430 | - |
| ppring stores the ring stubs' high byte once | -20 | - |
| F_INIT's first part in the boot's staging | -34 | staging +36 |
| ovl_sinit and pidx in the page at &FE00 | -72 | page FE 78 to 6 free |
| ARCTAN's body, ACT and LL38 left out (nothing calls them on the parasite) | -133 | - |
| The flare's half-widths first in S's code (no padding, up to 63) | - | S: 0 at that layout |
| f_line8 from S to the resident code | +33 | S -33 |
| The ring in three pages (&FB00), for the stardust in line | (region +256) | - |
| fload from S to the resident code, for the divide cache | +81 | S -81 |
| The divide cache's pages hold the boot's last code and overlay T | (with the cache) | S: R_INIT, r_lost, fh_rect into T |

Afterwards: 11 bytes in the resident gap and 31 at S's end (42 in the
space view; the next page needs 245 more off the resident code or 225 off
S), 30 at the end of T's image, D 6,420 free.

**The sound's VIA writes.** The parasite has no SHEILA; VIA is defined
so that ACCCON's one write lands in the shared workspace's first byte,
but NOISE's vsync mask and unmask and SOFLUSH's sound chip writes were
still assembled for it and wrote four bytes of the shared workspace
(&0B03, &0B06, &0B11, &0B12). With the workspace rearranged, &0B11 became
the disc's kept row 17's left end, and run1's frames from iteration 1,252
on differed from the Master port's (a black span across the planet's top
row in buffer 1), found with a write watch. The parasite makes no sound of
its own, so those writes are now left out under `_TPART = 1`; only
ACCCON's remains.

Evidence for the moves: tube/tools/pcov.mjs over run1 (16,000
iterations, both hosts) and the code; the direct-mode-only routines the
space view can still reach stayed resident (BOX, LOIN, NWSPS, tnpr, FRS1,
FLIP, the rotating ships' loops). The stack page: lowest S over run1 &BA
in direct mode (the title), &CF in the space view; XX3 to &193 (37
vertices): at most 38 bytes between, not used.

The ring (tbench.mjs, four pages against three, the same build otherwise):
unchanged but for docking with the Master host (14.18 to 13.65, -3.7%) and
combat with the Model B's (24.34 to 23.89, -1.9%). Two pages against
three: Master host sun 23.98 to 21.45 (-10.6%), docking 13.74 to 11.90
(-13.4%), combat 25.42 to 24.57 (-3.3%); Model B docking 10.95 to 10.45
(-4.6%): not taken.

The parasite's tests, one build against another on py65 (the Master
port's harness tests for the parasite's own memory): tube/tools/tstars.py
(the stardust), tpoly.py (R_POLY's phase A and its C_SPANS stream) and
tlrec.py (L_REC). Each change they cover was proved identical with them
(the commits give the runs): the divide cache (3,000 calls with --d255,
3,000 --strict), the polygon edges (20,000 polygons a run), L_REC's
in-lining (5,000 ships).

tbench.mjs, a48f530 against this build, iterations a second: Master host
flight 21.64 -> 23.60, combat 25.30 -> 25.44, beach ball 20.75 -> 23.27,
sun 22.56 -> 24.19, docking 13.36 -> 13.96, zone 12.72 -> 13.89, rear 21.26
-> 23.92; Model B host flight 16.41 -> 17.73, combat 23.80 -> 24.06, beach
ball 15.81 -> 17.78, sun 17.28 -> 18.90, docking 10.14 -> 11.14, zone 9.81
-> 10.73, rear 15.95 -> 17.98.

## sun-slot 11c32b0 and ce07991 merged: the sun's edge, the clouds' seed, MV40's K2, the leftovers; the frozen benchmark; the reference's proofs (branch `tube-cpc`, 2026-11-17)

The parasite shares the game's source, so the Master's changes arrive as
they are: SUN cut to part 1 with its rows, HLOIN2, EDGES and PLS1 `Area:
none` (labels only on the parasite, as every such block), the orange table
`Tube: none` (the hosts' copy had it), H_HLOIN gone, F_CLOUD without its
DORND2 stepping (the hosts draw the cloud's dots as sent and take no random
numbers), MV40's ADC #0 and SBC #0 with H_CIRC's PLS1 gone, WPLS an RTS,
and TGT, FLAG, SUNX and LSX in the comparison's exclusions. The lockstep
uses the same reference patch (its new sites and keepRand) through
sunref.json beside psyms.txt. The in-tree Master port is byte-identical to
11c32b0.

Dead registers: runElite's deadRegs runs on the Tube, with the parasite's
own claims (TUBE_DEAD_AFTER: the Master port's, and Y after DIALS, as the
parasite's cpdot and DOT leave COMY or COMPAS's Y); tgate.sh runs
mcompare.mjs --deadregs over 10,000 iterations on both hosts.

With the game's play changed (MV40's planets move), run1's recorded play
parts from the game at iteration 1,685, so its windows past that show
other scenes. The speed figure is now tube/tools/tbench.mjs, mbench.mjs's
frozen scenes on the Tube (the same scenes, one module): per scene the
host's cycles a frozen iteration, and the parasite's work, its cycles less
its waits for the host, which equals the wall time but in the capped
combat scene (the parasite is the bottleneck), and does not move with where
the flips fall. Published build (59e46ca) against this branch, cycles a
frozen iteration (it/s):

| Scene | Master host, 59e46ca | Master host, now | Model B host, 59e46ca | Model B host, now |
|---|---:|---:|---:|---:|
| flight | 95,727 (20.89) | 92,417 (21.64) | 127,641 (15.67) | 121,870 (16.41) |
| combat (capped; work) | 79,119 (50,995) | 79,060 (49,114) | 84,183 (67,872) | 84,036 (64,608) |
| beachball | 100,139 (19.97) | 96,372 (20.75) | 130,681 (15.30) | 126,477 (15.81) |
| sun | 118,049 (16.94) | 88,635 (22.56) | 156,265 (12.80) | 115,714 (17.28) |
| docking | 161,392 (12.39) | 149,695 (13.36) | 212,779 (9.40) | 197,150 (10.14) |
| zone | 175,412 (11.40) | 157,285 (12.72) | 227,993 (8.77) | 203,801 (9.81) |
| rear | 96,827 (20.66) | 94,067 (21.26) | 128,827 (15.52) | 125,376 (15.95) |

The sun scene gains most: S_SUN and the sun's rows are gone. A small change
is best quoted by the parasite's work, or the cycles of the routines it
touches, as the frozen scenes' wall figures move by up to 1.5% with where
the frame flips fall.

The reference's proofs run against the Tube (sun-slot ce07991's,
non-vacuous): msunref.mjs --tube with the sun posed ahead and large, the
parasite against SNG47 with the whole patch and --deadregs, identical over
1,500 iterations with the patch's sites run (SUN's JSR DORND 55,536 times,
MV40's ADC and SBC K2 1,608 and 1,268), and the control without MV40's
sites differing at iteration 66; msunslot's full scene with the clouds'
keepRand restored 112 times in the reference, and the control without it
differing from the build at iteration 490. Both on both hosts.

Gate (tgate.sh, both hosts, scratch/gate4): Master port byte-identical to
11c32b0; lockstep 16,002 clean on both, TUBEINT 602 clean; storage 95
pages, 0 differ; pixels 15,328 matched and dashboard 4,967, 0 mismatched,
against scratch/fbref made again from 11c32b0's Master port; saves,
crash, station, docking ok; overlays 13 loads of D and 14 of S, none within
the space view; msunslot's four scenes pass; mcompare --deadregs over
10,000 iterations passes on both (DIALS, SUN, PIXEL2, PLANET and WPLS
scrambled at every return).

Soak (campaign.mjs --plan publish --deadregs, Commander Claude, on each
host: scratch/pub-M, scratch/pub-B): 12 sessions, 277.8 game minutes,
195,364 iterations compared (173,771 in flight), all clean, 0 findings on
both hosts: the sun's parking, fights, visible suns, deaths, galactic
hyperspace, docking, the docked screens and disc menu, and a load from a
saved disc.

## The joystick and the Bitstik on the parasite (branch `tube-cpc`, 2026-11-17)

The parasite's JOPOS was never written: with the joystick configured
(JSTK) DK15 read zeros for the stick, and with the Bitstik (B in the pause
screen: BSTK) the main loop's part 2 set the speed from a twist of 0. The
hosts' IRQs already sample the ADC into their own JOPOS (the Master host's
IRQ1 at timer 1, as the original's; the Model B host's hb_irq at the
vsync). Now, at each key scan while JSTK or BSTK is set, p_keyq (p-io.asm)
asks for it: a C_DKS whose key is &FF (the parasite's keys are 0-&7F),
which hdks_body hands to hdkx (tube/src/h-joy.asm), and the host sends
JOPOS's three bytes.

Placed so that it moves nothing: p_fillkl's first five bytes (LDA #C_KEYS,
JSR preq4) are now JSR p_keyq and LDX #0, and p_keyq is in a new pass,
"Area: tail", at the resident code's end after F_INIT; hdks_body's first
three (LDX #3, PHP) are JMP hdkx, and h-joy.asm is the last of each host's
code, after the tokens. Every label but those ends is where it was.

tube/tools/tbitstik.mjs (a new game, launch, COPY, B, DELETE, then ADC
channel 3 swept through eight values): SNG47, the Master host and the
Model B host give the same table, BSTK 0 to &FF and DELTA = min(40,
JOPOS+2 / 4) for each JOPOS+2 the game read; 5ad2c4a kept JOPOS+2 at 0
and DELTA at 0.

Cost: with neither configured, a 9-cycle test (LDA, ORA, BEQ) and a JSR
and JMP at each key scan: harness/mcompare.mjs --iters 4000 with the
keyboard pilot, the Master host 22.18 to 22.19 it/s, the Model B host 20.31
to 20.32. With the joystick or the Bitstik, one request a key scan, about
99 us (about one a flight iteration): run1, which flies with the joystick
configured, pays it in its windows, against 5ad2c4a in cycles an iteration
300-403 +24 / +124, 1000-1400 +84 / +298, 1500-1900 +93 / +260, 0-3550 +45 /
+128 (Master host / Model B host). Bytes: 41 of the resident code's room
(137 to 96), 42 of the Master host's kernel room (673 to 631), 42 of the
Model B host's bank 7 room (2062 to 2020).

Gate (tgate.sh, both hosts, scratch/gate3): Master port byte-identical to
sun-slot 7fadfdf; lockstep 16,002 clean on both, TUBEINT 602 clean;
storage 95 pages, 0 differ; pixels 15,395 and dashboard 3,185 matched, 0
mismatched, on both; saves, crash, station, docking ok; 14 loads of D and
of S, none within the space view; msunslot.mjs's four scenes pass on both
hosts.

## full-master d881b7f (the CPC port's findings) and sun-slot 7fadfdf (the sun's parking) merged (branch `tube-cpc`, 2026-11-17)

Four steps on `tube-cpc` (from `tubediscs` 59e46ca), each built and the
last two gated:

| commit | what |
|---|---|
| ccb2fb2 | Merge full-master 4bfee74: the optional moons, rings and banded planets removed, with the Tube's own support (tube/build.sh's options, p-layout.asm's RG_ variables and MOON=on refusal, tmoon.sh, the docs): every image and the disc byte for byte as 59e46ca's |
| f17754f | Merge full-master d881b7f: streams.py's fall-through fix and the CPC port's eleven speed-ups, with the Tube's equivalents (below) |
| 66caa83 | Build: a block ending in a label alone falls through too (MVEIT's part 1 at .MV3); the Tube's copies get the fall-through ASSERTs (129 seams); images unchanged |
| a32b0c0 | Merge sun-slot 7fadfdf: the sun parked in SUNPK while the station holds its slot; S_SUN gone from the parasite |
| 5ad2c4a | Tube, parasite: f_discspans' rows kept while unchanged (fdk) and made in pairs (fcs), which did not fit until S_SUN went |

The in-tree Master port assembles byte-identically to full-master d881b7f
at f17754f and to sun-slot 7fadfdf at a32b0c0 and 5ad2c4a.

### The fall-through fault

The published build (59e46ca, GitHub 6ced3e5's disc) did not have it live,
in either form (a block ending in a constant, MT16's DTW7; or in a label
alone): the parasite places every block of the game's source in the
source's order in one copy, so a block and the one it falls into cannot be
parted (FEED, MT16 and TT26 were resident, &344D to &344F), and both fixed
streams.py versions write its copies byte for byte as before. tube_main
had no fall-through check at all; it now writes the ASSERT after every
falling block in every copy the parasite and the hosts assemble. The
renderer's files' Area passes were scanned for a fall-through across a tag
line: none.

### The CPC findings on the Tube

| Finding | Where on the Tube | Done |
|---|---|---|
| 1.6 SOINT skipped when silent | the hosts' vsync | Master host: LINSCN, as merged; Model B host: its own hb_irq, the same test |
| 1.5 stl_pat patches only on change | parasite | as merged |
| 2.2 stardust roll products skipped at zero | parasite | as merged |
| 1.1 compass dot removed and drawn only when it moves | parasite (COMPAS) and host (DOT, C_PDOT) | the parasite's cpdot sends nothing for an unmoved dot (pdot_l sets what DOT leaves from the dot itself), and the old dot then the new for a moved one (pdot_s): no copy of DOT's results, two C_PDOTs or none |
| 3.1 MLTU2's zero exit | parasite | as merged |
| 4.1 disc rows in pairs (fcs) | parasite (frame layer) | as merged, once S_SUN's room was free (5ad2c4a) |
| 4.9 R_POLY's dead edge count | parasite | dead there already (every polygon is one-pass); the one-pass generator's own chain walks (owalk, oo_seq) lose theirs |
| 1.3 DIL's cache slots from DIALS | both hosts' DIALS | as merged |
| 2.3 stardust pitch products skipped at zero | parasite | as merged |
| PF_HOOK's dead copy | parasite (overlay S) | as merged |
| 1.4 disc rows kept when unchanged (fdk) | parasite (frame layer) | as merged, F_DROK in the workspace's tail; R_POLY's STZ F_DROK stays the Master port's (the parasite's polygon edges are in R_NDX2/3), from 5ad2c4a |

To fit the CPC merge (49 bytes free then between the resident code and
overlay S), f_sunrows and f_line8, reached only from F_FRAME, which loads
S, went into overlay S, and r_cc's dead byte in the workspace took
f_tcol.

### The sun's parking on the parasite

The game's change arrives as it is (SUNSC, SUNUP and SUNBK resident; SUNLAU
in overlay D, as its only caller, TT110's launch, is). SUNPK and SUNPF are
game state in WP's tail, &0ACF-&0AF4, two pages below the Master port's
&0CCF-&0CF4, each byte's place in its page kept; the shared workspace
before the page aligned R_NDISCL gives back ss_zs's 37 bytes and pk_b. The
parasite's own S_SUN is gone: 432 bytes of the resident code, 703 of
overlay S, 69 of the workspace and G_FRAME's call. F_TCH moved into the
workspace's tail (in the frame layer it crossed a page). The lockstep and
the soaks compare against SNG47 with master/tools/sunref's patch (copied
beside psyms.txt), with SUNPK compared as a region and INF at SUNPK held as
the original's K% + 444 after the Tube's K% shift.

### The room

| Parasite | 59e46ca | f17754f (CPC) | a32b0c0 (+ sun) | 5ad2c4a (+ fcs, fdk) |
|---|---|---|---|---|
| Shared workspace | &0AD1-&1933 | &0AD1-&1932 | &0AF7-&192B | &0AF7-&192C |
| Resident code | &1934-&AEAE, 81 free | &1933-&AEE5, 26 free | &192C-&AD88, 119 free | &192D-&AF76, 137 free |
| Overlay region | &B600 | &B600 | &B500 | &B700 |
| Overlay S | 17,330, 78 free | 17,385, 23 free | 16,682, 982 free | 16,682, 470 free |
| Overlay D | 10,470, 6,938 free | 10,470, 6,938 free | 10,581, 7,083 free | 10,581, 6,571 free |

| Hosts and disc | 59e46ca | 5ad2c4a |
|---|---|---|
| Master host: kernel free | 684 | 673 (LINSCN's test) |
| Master host: bank 7 | &9400-&B6A2, 2,397 free | &9200-&B4A6, 2,905 free (S 53 pages stored, not 55) |
| Model B host: bank 7 free | 2,078 | 2,062 (hb_irq's test, DIL) |
| Model B host: banks 5, 6 | D 41 pages, S 55 | D 42, S 53 |
| Disc | 459 of 800 sectors | 459 (PCODE 198, HOVD 42, HOVS 53) |

### Gates (both hosts, from the one disc)

* tgate.sh on the CPC merge (66caa83's build): Master port byte-identical
  to d881b7f; lockstep 16,002 clean on both hosts, TUBEINT 602 clean;
  storage 96 pages, 0 differ; pixels 16,972 matched, 0 mismatched,
  dashboard 3,433 matched, 0 mismatched, on both; saves, crash, station
  and docking ok (0 loads between frames); 13 loads of D and of S, none
  within the space view.
* tgate.sh on 5ad2c4a: Master port byte-identical to 7fadfdf; lockstep
  (SNG47 with the sun's parking patched in) 16,002 clean on both hosts,
  TUBEINT 602 clean; storage 95 pages, 0 differ; pixels 15,395 matched, 0
  mismatched, dashboard 3,185 matched, 0 mismatched, on both, against
  scratch/fbref made again from 7fadfdf's Master port; saves, crash, station
  and docking ok; 14 loads of D and of S, none within the space view.
* The soak log that found the doorbell race
  (~/elite-soak7-tubeb/scratch/w2/soak/tb2-diso-disc-s9513, TUBE=B
  replay.mjs): clean on the CPC build and on 5ad2c4a, 21,517 iterations, 0
  findings.
* Commander Claude soaks of 5ad2c4a, one per host (campaign.mjs --plan soak
  --only soak-cur-debrief1-s905,soak-cur-galaxy3-s904 --scale 0.5: the disc
  menu without dcat1 and dnameesc, the docked screens, the charts, eight
  dockings a session): 135.5 game minutes and 120,244 iterations on each
  host, both sessions clean, 0 findings.

### Speeds

run1's windows, cycles an iteration at 2 MHz (the Master host's parasite at
4 MHz, the Model B host's at 3 MHz). With the sun's parking the game parts
from run1's recorded play at iteration 3,772 (a docking goes otherwise), so
14400-14507 (the second launch towards Lave's beach ball) and 4000-4300 no
longer show the same scenes; 1500-1900, the approach to the planet (its
disc 159 to 191 rows), takes 14400-14507's place as the big planet window,
and the table quotes the windows before the parting:

| | Flight 1000-1400 | 0-3550 | Beach launch 300-403 | Approach 1500-1900 |
|---|---:|---:|---:|---:|
| Master host, 59e46ca | 88,419 (22.62) | 92,037 (21.73) | 180,151 (11.10) | 101,937 (19.62) |
| Master host, 5ad2c4a | 87,238 (22.93) | 91,383 (21.89) | 177,890 (11.24) | 100,025 (20.00) |
| Model B host, 59e46ca | 102,774 (19.46) | 100,689 (19.86) | 217,916 (9.18) | 123,565 (16.19) |
| Model B host, 5ad2c4a | 99,353 (20.13) | 99,248 (20.15) | 214,782 (9.31) | 119,779 (16.70) |

The CPC merge's own figures on the old windows (66caa83, the game as
before): Master host 87,860 / 91,677 / 178,837 / 143,219 (14400-14507) /
79,851 (4000-4300, the 25 fps cap); Model B host 100,913 / 99,901 /
215,839 / 177,911 / 79,853.

Each step on its own (cumulative builds, cycles an iteration; a negative
figure is a gain), on the windows that stay comparable:

| Step | Master: 300-403 | 1000-1400 | 1500-1900 | 0-3550 | Model B: 300-403 | 1000-1400 | 1500-1900 | 0-3550 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| SOINT skipped (hosts) | +47 | +98 | -45 | +11 | +94 | +9 | -100 | -11 |
| stl_pat | -91 | -7 | -7 | -11 | +3 | -11 | -32 | -22 |
| roll products | -919 | -406 | -579 | -214 | -1,293 | -1,020 | -927 | -406 |
| compass (cpdot) | -152 | -181 | -12 | -34 | -352 | -471 | -434 | -180 |
| MLTU2 | -110 | -86 | -19 | -56 | -167 | -85 | -31 | -67 |
| one-pass counts | -137 | +5 | -24 | -1 | -362 | -4 | +6 | -6 |
| DIL slots (hosts) | -4 | -99 | +4 | -10 | +27 | -6 | -3 | 0 |
| PF_HOOK | -39 | +105 | -103 | 0 | -89 | -91 | -27 | -11 |
| pitch products | +108 | +10 | -181 | -45 | +161 | -180 | -264 | -95 |
| the sun's parking | +264 | -89 | +13 | -12 | +959 | -190 | -26 | +51 |
| fcs | -29 | +91 | +2 | +10 | -200 | +88 | -7 | -91 |
| fdk | -1,182 | -624 | -969 | -292 | -1,816 | -1,458 | -1,936 | -613 |

The small positive figures (the largest: the pitch products' +108 and +161
in 300-403, PF_HOOK's +105 and SOINT's +98 in the Master host's 1000-1400,
fcs's +91 and +88 there) are steps whose own work is less but whose frames
meet the host's flip and vsync at other points; the sun's parking costs
+264 and +959 in the launch window, where the parked sun is moved and drawn
each iteration in the safe zone (the Master port's +1.0% in its in-zone
combat window). No step is slower over 0-3550 by more than 51 cycles (the
sun's, on the Model B host).

## full-master 539288d and 027a258 merged: the planet's half steps every iteration (branch `tubediscs`, 2026-11-09)

full-master 539288d turns the planet by half the original's angle on every
iteration (H_MVS4 after part 7's last MVS4, with MVS5H's 1/32-radian steps)
where it used to turn by the full angle on the iterations with MCNT even,
and the harness gives SNG47 the same half steps (harness/mlib.mjs's
halfPart8, in place of zeroing the counters on odd iterations). The parasite
is a 65C02 running the same game source, so H_MVS4 and MVS5H arrive as they
are; runElite's patch applies only to a build without H_MVS4, so on the Tube
it is SNG47, the lockstep's reference, that gets halfPart8.

full-master 027a258 then makes the half steps the original's MVS5's own,
with guarded extra shifts for the planet (MVS5's label mvs5hf, which the
harness now looks for in place of H_MVS4), in place of the 166-byte
H_MVS4/MVS5H copy: the same results, bit for bit, the same game state and
every frame the same as 539288d's. The parasite gets 117 bytes of hot code
back; the room made for H_MVS4 below is kept (all of it lossless), so the
resident code now has 144 bytes free.

### Merges

* The one disc (below), full-master 539288d and then 027a258 merged with no
  conflicts. The Master port assembles byte-identically to full-master
  027a258.

### The room (lossless)

H_MVS4 and MVS5H are hot code, resident on the parasite: 146 bytes more,
the resident code to &B089, so the overlay region would have started at
&B100 and overlay S ended 178 bytes past the ring. What moved, all on the
parasite:

| What | Where to | Resident bytes freed |
|---|---|---:|
| LAUN, HFS2 (the launch and hyperspace tunnels, falling into HFS1's rings, D's already; DOENTRY reaches LAUN through a stub) | overlay D ("Tube: ovl D") | 20 |
| ping (TT102's "O" on a chart, through a stub) | overlay D | 6 |
| F_HANGAR, fhg_pat (gfx-hangar.asm; only G_HANGAR, D's, calls them) | overlay D ("Area: ovl D") | 20 |
| fch_d, fchd2 (gfx-frame_cold.asm: F_CHAR's noting of the text drawn directly, as fch_dd under _TPART = 1, behind a stub fch_d) | overlay D | 35 |
| pchr (p-glue.asm: C_CHAR for the text drawn directly, behind a stub) | overlay D | 44 |
| p_start, G_INIT | the boot's staging area, with p_boot | 33 |
| p-probe1.asm (the flare's probes' helpers, 83 bytes) | the low area, into the padding of the run's first ALIGN, which pchr, G_INIT and p_start left | 83 |

Code before that ALIGN (before log at &2300) frees nothing by itself: the
padding takes it, so the probes' helpers went in to fill it, before p-io.asm
so that pbl's unrolled sends (in one page) need no pad. p_start calls F_INIT
last, with S% pushed as its return address, since F_INIT loads overlay S
over the staging area. The stubs (JSR povd : EQUW) for pchr and fch_d are
reached only on the screens drawn directly, where D is in.

| | Before | After |
|---|---|---|
| Resident code | &1400-&AFF7, 8 free | &1400-&AFE4, 27 free (with 539288d's H_MVS4); &1400-&AF6F, 144 free (027a258) |
| Low code (PLOW) | 27 free | 27 free |
| Overlay D | 10,538 bytes (42 pages), 6,870 free | 10,679 bytes (42 pages), 6,729 free |
| Overlay S | 17,330 bytes, 78 free | 17,330 bytes, 78 free |
| Master host's storage | 97 pages | 97 pages |
| The disc | 646 of 800 sectors | 648 of 800 sectors (PCODE 209) |

### run1 against the new reference

With the half steps the patched SNG47 plays run1's keys out as a different
game after the first launch. What run1 shows now (the Master port's frames,
every 25 iterations): docked at Lave, a launch towards Lave's beach ball and
a hyperspace jump (300-403), flight with the beach ball ahead (1000-1400),
deep space and the side and rear views to about 3,600, the sun on screen in
the rear view (3975-4325), charts and long flight to 13,900, Lave's planet
in the rear view, a death (14041) and a reload, a launch from Lave flying
into its beach ball until it fills the screen (14400-15400), a second death
(15422), the status screen and the galactic chart, docked, at 16,000. It
never docks. The windows 12105-12212 (now open space) and 15987-16000 (now
the galactic chart) no longer show what they did; the speed windows are
now flight 1000-1400, 0-3550, the beach ball launches 300-403 and
14400-14507, and the sun 4000-4300 (tgate.sh's too).

### Pixel references

scratch/fbref and scratch/dashref made again from 539288d's build
(fbreplay.mjs over run1: 18,196 frames hashed; the old ones kept as
*-883a65e), and scratch/master-ref.ssd from 027a258's (539288d's kept as
master-ref-539288d.ssd): 027a258's frames are 539288d's, which the pixel
gate below confirms on the Tube.

### Gates (both hosts, from the one disc)

* tgate.sh (MAXJ=3), on the build with 027a258: Master port byte-identical;
  lockstep 16,002 iterations clean on both hosts, TUBEINT (the internal
  co-processor) 602 clean; pixels 16,972 frames matched (5 sampling gaps), 0 mismatched, dashboard
  3,433 matched (1 gap), on both; saves byte-identical; storage 97 pages, 0
  differ; crash and station ok; docking (tdock.mjs's six configs) ok with 0
  loads between frames; overlays over run1 13 loads of D and 13 of S, none
  within the space view (the swaps out of it: TT18's tunnel, the charts,
  the two deaths).
* tscenes.sh: the 13 scenes on both hosts, 0 drops, 0 drawn whole, only the
  known flare frames differ (sunnear 416-417, sungrow and sunswap 339-340).
* tdrows.mjs, iterations 300-420, 1000-1400, 4000-4300 and 14400-14520, on
  both hosts: 939 frames, 96,918 band rows, 0 wrong.
* tbadsave.mjs on both hosts: &F2, &BD, "X", "A", "/" Bad command; 0 and
  &18 Bad string; &80 Bad name; "s" saved: every byte as SNG47.
* tloadcmp.mjs: the Master host reaches the title 22.82 s after SHIFT+BREAK,
  the Model B host 22.75 s; with no second processor the Master and the
  Model B say so, and so does a Model B with no sideways RAM, in mode 7.
* The soak's three repros (on the build with 539288d, whose game is
  027a258's): all three replay in lockstep clean on both hosts
  (tube-oscli-lowercase-save 25,011 iterations, tube-badcommand-hostcrash
  11,464, tube-delt-savosc 5,211), but none reaches its point any more:
  they were recorded against the original with the counters zeroed on odd
  iterations, and with the half steps SNG47 leaves the recorded game (a key
  logged at DOKEY read at TL1) at iterations 1,861, 1,995 and 3,052, before
  the disc commands they were cut for. What they checked, tbadsave.mjs
  checks directly (above).
* harness/mcompare.mjs --iters 10000 --loose: MCOMPARE PASS on the Master
  port and both hosts (below).

### Speeds

run1's windows, it/s (the Master host's parasite at 4 MHz, the Model B
host's at 3 MHz):

| | Flight 1000-1400 | 0-3550 | Beach 300-403 | Beach 14400-14507 | Sun 4000-4300 |
|---|---:|---:|---:|---:|---:|
| Original (SNG47, the half steps) | 12.76 | 15.51 | 8.10 | 9.06 | 28.77 |
| Master port (027a258) | 14.16 | 16.09 | 6.96 | 8.10 | 25.04 |
| Tube, Master host | 22.60 | 21.70 | 11.10 | 13.92 | 25.05 |
| Tube, Model B host | 19.46 | 19.75 | 9.17 | 11.19 | 25.04 |

The first launch (300-403) is the one window whose scene is as it was
before the half steps: the Master host 11.10 before and now, the Model B
host 9.18 and 9.17. The other windows show a different game from before,
so their figures do not compare with 53948c1's. In the sun's window
the original's wireframe sun runs at 28.77 and the solid builds are held by
the 25 fps cap. The Master port's own gate run (harness/mcompare.mjs
--iters 10000 --loose, MCOMPARE PASS on all three; the deterministic
pilot's launches, fights, approaches and jumps, the same game on every
build; flight iterations per emulated second): the original 15.93, the
Master port 15.21 (0.955), the Tube's Master host 22.99 (1.443), its Model B
host 21.08 (1.323).

## One disc for both hosts (branch `tubediscs`, 2026-11-07)

`tube/build/elite-tube.ssd` boots on a BBC Master 128 (with a 6502 Second
Processor or its internal 65C102) and on a BBC Micro Model B with 64K of
sideways RAM and a 6502 Second Processor; it replaces each host's own disc.
docs/TUBE-MAP.md "The disc" has the catalogue and the boot.

### The disc budget

An 80-track single-sided DFS disc: 800 sectors (the catalogue 2), 31 files.
Each host needs its loader (the Master's 6 sectors, the Model B's 3), its
images (the Master's eight, 302 sectors as images; the Model B's five, 242)
and the two files the hosts share: BDATA (15) and PCODE (208), the
parasite's image, which was already one build for both hosts (`_HOSTB`
FALSE in p-layout.asm; the hosts differ only on their side of the
protocol). With the images as they were, all of it would just fit (795
sectors), with no room for saved commanders.

What does not need to be on the disc: the Master host's images are mostly
empty pages (40 of bank 5's 64, 29 of bank 6's) and the STA runs' pages,
whose code hstart's s_gen already writes at the host's start (37.6K; the
images held 24K of those pages to carry 6K of overlay storage in bytes
192-255). Packing those images' zero runs (tube/tools/zpack.py; the loader
unpacks) takes them from 302 sectors to 153:

| Image | As image | Packed |
|---|---:|---:|
| HRASTA (ANDY) | 16 | 16 |
| HBANK5 | 64 | 16 |
| HBANK6 | 64 | 34 |
| HSTB7 | 64 | 17 |
| HSTB4 | 32 | 8 |
| HSTZ (HAZEL) | 32 | 31 |
| HSTM2 | 16 | 17 |
| HSTM1 | 14 | 14 |

The disc: 646 of 800 sectors, 20 of 31 files; 154 sectors and 11 files free
for commanders. The Model B host's row runs (48 pages of bank P) and its
images' empty pages (about 40 sectors packed) are left as they are, the
Model B loader patching bank numbers at image offsets. If the disc ever
runs short, those row runs are the next thing to generate at boot (48
sectors).

### The boot

!BOOT runs ELITE (tube/src/boot.asm, 44 bytes at &0900): OSBYTE 0 with X=1
returns the MOS version, 3 or more on a Master (3.20, 3.50; 4 the ET, 5 the
Compact), 1 on a Model B (2 a B+), and it *RUNs ELITEM (the Master loader)
or ELITEB (the Model B loader). Each loader checks the Tube and its
sideways RAM and stops with a mode 7 message if either is missing.
tloadcmp.mjs's boots:

* Master, no second processor: "This ELITE needs a 6502 co-processor:
  *CONFIGURE TUBE, then SHIFT+BREAK."
* Model B, no second processor: "This ELITE needs a 6502 Second Processor."
* Model B with a second processor and no sideways RAM: "This ELITE needs 64K
  of sideways RAM (four 16K banks)." (this message had gone to the game's
  mode 1 screen, unreadable; it now clears to mode 7 first, as the others do)

The files sit in the order the loaders read them (the Master: its images,
BDATA, PCODE, HMAIN; the Model B: BDATA, its images, PCODE), so each host's
reads run through the disc with one seek forward; the Master loader's FTAB
copies BDATA last.

### Boot time (jsbeeb, SHIFT+BREAK to the title screen)

The Master host 22.98 s (28.29 s with its images unpacked: 149 fewer
sectors to read, and unpacking costs less than reading them), the Model B
host 22.91 s. hstart's generation of the STA runs and
tables (the parasite's start to TITLE) is 0.73 s on the Master, 0.40 s on
the Model B.

### Checks

* tloadcmp.mjs --ref: the host's RAM, shadow RAM, ANDY, HAZEL, the sideways
  RAM banks and the parasite's memory at TITLE byte-identical with what
  tubediscs 53948c1's boot left (on the Model B, the stash bank's first
  &E00 bytes, the MOS's main RAM as hstart found it, differ by the MOS
  clocks, DFS's catalogue and the boot program at &0900, as they must).
* The Master port builds byte-identically (scratch/master-ref.ssd).

### Gates (both hosts, from the one disc)

* tgate.sh (MAXJ=3): Master port byte-identical; lockstep 16,002 iterations
  clean on both hosts, TUBEINT (the internal co-processor) 602 clean;
  pixels 13,445 frames matched (3 sampling gaps), 0 mismatched, dashboard
  2,738 matched, on both; saves byte-identical; storage 97 pages, 0 differ;
  crash and station ok; docking (six configs) ok with 0 loads between
  frames; overlays 11 loads of D and 12 of S, none within the space view.
* tscenes.sh: the 13 scenes on both hosts, 0 drops, 0 drawn whole, only the
  known flare frames differ (sunnear 416-417, sungrow and sunswap 339-340).
* tdrows.mjs, iterations 300-420, 1000-1400, 12105-12220 and 15900-16000, on
  both hosts: 734 frames, 90,862 band rows, 0 wrong.
* tbadsave.mjs on both hosts: &F2, &BD, "X", "A", "/" Bad command; 0 and
  &18 Bad string; &80 Bad name; "s" saved: every byte as SNG47.
* Speeds as before (the same images): run1's windows within 0.1% (0-3550
  within 0.45%: it starts at the boot's end, whose phase against the vsync
  moves with the boot's length).

## The soak's fixes and full-master 883a65e merged (branch `tubediscs`, 2026-11-07)

Two merges onto the briefing's and ESCAPE's frames with no overlay loads:
the soak's three disc fixes (below, "The soak against SNG47") and
full-master 883a65e, whose circle hold rule makes a close planet's records
every frame and a distant one's (z at least 512 x 256) on the iterations
with MCNT even, the ones it turns on; the half spin is unchanged.

### Merges

* harness/mlib.mjs: both lines fixed runElite's labelOf in the overlay
  region; the one kept takes D's labels while D is in and S's otherwise, up
  to RING (the ring is neither overlay's).
* elite-source.asm: DELT's and the save's savc0 copies sit in blocks that are
  in overlay D, next to the briefing's changes, with no overlap; streams.py
  and p-layout.asm take both.
* The Master port assembles byte-identically to full-master 883a65e.

### The room

| | Before | After |
|---|---|---|
| Resident code | &1400-&AFF7, 8 free | &1400-&AFF7, 8 free |
| Low code (PLOW) | &137F-&13E3, 28 free | &137F-&13E4, 27 free (savc0) |
| Overlay D | 10,524 bytes, 6,884 free | 10,538 bytes, 6,870 free (DELT's and the save's savc0 copies) |
| Overlay S | 17,339 bytes, 69 free | 17,330 bytes, 78 free (pf_hold 9 bytes shorter) |
| Master host's storage | 97 pages | 97 pages |
| Master host's HAZEL | &C000-&DFFF | &C000-&DEFF: the MOS's page &DF00 is never the host's |

### Pixel references

scratch/master-ref.ssd, scratch/fbref and scratch/dashref made again from
883a65e's build (fbreplay.mjs over run1: 14,597 frames hashed); the old
ones kept as *-7b80a99.

### Gates (both hosts)

* tgate.sh: Master port byte-identical; lockstep 16,002 iterations clean,
  TUBEINT 602 clean; pixels 13,445 frames matched (3 sampling gaps), 0
  mismatched; dashboard 2,738 matched; saves byte-identical; storage 97
  pages, 0 differ; crash and station ok; docking (tdock.mjs's six configs)
  ok with 0 loads between frames; overlays over run1 11 loads of D and 12 of
  S, none within the space view.
* tscenes.sh: the 13 scenes, 0 drops, 0 drawn whole, only the known flare
  frames differ (sunnear 416-417, sungrow and sunswap 339-340).
* tdrows.mjs, iterations 300-420, 1000-1400, 12105-12220 and 15900-16000:
  734 frames, 90,862 band rows, 0 wrong.
* tbadsave.mjs: &F2, &BD, "X", "A", "/" Bad command; 0 and &18 Bad string;
  &80 Bad name; "s" saved: every byte as SNG47, the host back in its loop.
* The soak's three repros clean: tube-oscli-lowercase-save 25,011
  iterations, tube-badcommand-hostcrash 11,462, tube-delt-savosc 5,747.
* harness/mcompare.mjs --iters 10000 --loose: MCOMPARE PASS on the Master
  port and both hosts.

### Speeds

run1's windows, it/s (the Master host's parasite at 4 MHz, the Model B
host's at 3 MHz):

| | 1000-1400 | 3420-3550 | 0-3550 | 300-403 | 5355-5457 | 12105-12212 | 15987-16000 |
|---|---:|---:|---:|---:|---:|---:|---:|
| Original (SNG47, the half spin) | 12.89 | 27.99 | 15.99 | 8.12 | 29.69 | 8.50 | 22.76 |
| Master port (7b80a99) | 15.29 | 25.04 | 17.00 | 7.14 | 25.04 | 7.59 | 25.69 |
| Master port (883a65e) | 14.16 | 25.04 | 16.33 | 6.94 | 25.04 | 7.37 | 25.69 |
| Tube, Master host, before | 23.28 | 25.04 | 22.10 | 11.33 | 25.04 | 12.73 | 25.35 |
| Tube, Master host | 22.72 | 25.04 | 21.82 | 11.10 | 25.03 | 12.43 | 25.34 |
| Tube, Model B host, before | 20.57 | 25.04 | 20.39 | 9.40 | 25.04 | 10.30 | 23.62 |
| Tube, Model B host | 19.52 | 25.04 | 19.90 | 9.18 | 25.04 | 10.03 | 23.62 |

The drops are the close-up planet's records made every frame where they
were held on alternate ones, as on the Master port. The Master port's own
gate run (mcompare --iters 10000): the original 14.14, the Master port
12.08 (0.854), the Tube's Master host 19.98 (1.413), its Model B host 16.90
(1.194).

## The rotating ships with no overlay loads (branch `tubediscs`, 2026-11-07)

During the Constrictor briefing's key waits each frame of the ship loaded S
and then D back: 2.29 frames a second on either host. Making PAUSE resident
alone could not fix it: PAUSE is reached from DETOK, in D, through a call
that stays on the stack (BRPS's stub), so F_FRAME's ovl_dact would still
bring D back after every frame. PAUSE2 was never the problem: it only reads
the keys, with no frames. The audit of every frame caller found the same
pattern in one place the brief did not name, and it was worse: ESCAPE, in D,
ran its 97 frames of the Cobra leaving at 3 frames a second, 31 s, in the
space view (no recorded run presses it, so tswap never saw it).

### What moved

| Change | Resident bytes | |
|---|---:|---|
| PAUSE resident, with MT23's stub | +27 | 22 and 5: PAUSE falls into the stub after its last frame, which loads D for the rest of the token |
| LL9B's hold, under IF _TPART = 1 | +11 | ovl_dn saved and zeroed round the frame, so ovl_dact sees no calls into D and S stays in. All LL9B's callers (BRL1, BRL2, PAS1, PAUSE) are resident |
| ESCAPE resident to the end of its frames | +45 | 45 of code, its stub gone and ES2's in its place: ES2, the replacement ship (27 bytes), stays in D behind a stub that jumps |
| DOENTRYM into D | -36 | DOENTRY's wait and mission checks after the hangar: 26 bytes less a stub of 5, and the stubs of EN1, EN4 and BRIEF (15), which nothing resident reaches now |
| BR1S into D | -33 | BR1's start of the game after the title screens, 38 bytes less a stub of 5: it falls into BAY, whose stub loaded D there before |

Net +14: the resident code ends at &AFF7 (8 bytes free), OVL_START stays
&B000. Overlay D is 10,524 bytes (42 pages, 6,884 free); S is unchanged
(17,339, 69 free); the hosts' storage is as before (97 pages). The low code's
28 free bytes are not used. DOENTRYM, BR1S and ES2 are in streams.py's
NORETURN, so their stubs jump and leave no call into D on the stack for the
frames after them. Headers and the IF _TPART blocks only in the shared
source: the Master port assembles byte-identically. The two frame changes
are one commit because each alone trips F_TCH's page assertion (the layout
between them moves it across a page).

### Overlay loads and frame rates

tdock.mjs, one boot, each screen reached from flight; loads of D / S:

| | Before | After |
|---|---:|---:|
| Boot, title screens, first launch | 3 / 4 | 3 / 4 |
| Constrictor briefing | 19 / 18 | 5 / 4 |
| Constrictor debrief | 2 / 1 | 2 / 1 |
| Mission 2 message (brief2), plans (brief3), debrief | 2 / 1 each | 2 / 1 each |
| Escape pod to the hangar | 99 / 98 | 2 / 1 |
| Loads between two frames | 109 | 0 |

The title's rotating ships never swapped (TITLE and BR1 are resident, with
nothing of D's on the stack), the hangar is one frame, and the mission 2
screens and debriefs have no moving ship: their key waits are PAUSE2's. The
loads left in the briefing are the changes between text and frames, which
need D and S in turn.

| Frames a second | Master host, before | after | Model B host, before | after |
|---|---:|---:|---:|---:|
| PAUSE's key waits | 2.29 | 24.38 | 2.29 | 23.54 |
| ESCAPE's frames | 3.13 | 19.34 | 3.04 | 18.87 |
| BRIEF's frames (no change: no loads before either) | 20.10 | 20.12 | 19.96 | 19.96 |

ESCAPE's 97 frames now take 5.0 s (Master host), 31.0 s before.

### Checks

tube/tools/tdock.mjs now runs all five of harness/mbrief.mjs's mission states
and an escape pod (the PC set to ESCAPE at a TT100), and fails on any overlay
load between two frames (p_flip) with no TT66 and no text (TT26) between
them. The text exception is needed: BR2's frame, the briefing's first text
and PAUSE's first frame have loads between them that belong to the text. On
5efa684's build the check fails with 109; on this one it passes with 0. In
flight text is printed too, so tswap.mjs stays the gate for the space view.

### Gates (both hosts)

* tgate.sh: Master port byte-identical to 7b80a99's; lockstep 16,002
  iterations clean, TUBEINT 602 clean; pixels 13,441 frames matched (7
  sampling gaps), 0 mismatched; dashboard 2,738 matched; saves
  byte-identical; storage 97 pages, 0 differ; crash and station ok;
  docking (tdock.mjs's six configs) ok with 0 loads between frames;
  overlays over run1 11 loads of D and 12 of S, none within the space view.
* tscenes.sh: the 13 scenes, 0 drops, 0 drawn whole, only the known flare
  frames differ (sunnear 416-417, sungrow and sunswap 339-340), both hosts.
* tdrows.mjs, iterations 300-420, 1000-1400, 12105-12220 and 15900-16000:
  734 frames, 90,862 band rows, 0 wrong (both hosts).
* harness/mlib.mjs's labelOf named a call site in overlay D after a label
  of S at a nearby address, as the two overlays' addresses overlap. With D
  3 bytes shorter, the deterministic pilot's wait in TT223 (t2) was named
  ps_bnd, and the pilot, which answers each key read by its site, held the
  key for ever: tscenes.sh's Tube runs stopped at iteration 20. It now
  uses the overlay that is in, as tmachine.mjs's labelOf already did.

### Speeds

run1's windows, it/s:

| | 1000-1400 | 3420-3550 | 0-3550 | 300-403 | 5355-5457 | 12105-12212 | 15987-16000 |
|---|---:|---:|---:|---:|---:|---:|---:|
| Tube, Master host, before | 23.28 | 25.04 | 22.10 | 11.33 | 25.04 | 12.72 | 25.40 |
| Tube, Master host | 23.28 | 25.04 | 22.10 | 11.33 | 25.04 | 12.73 | 25.35 |
| Tube, Model B host, before | 20.55 | 25.04 | 20.39 | 9.40 | 25.04 | 10.30 | 23.62 |
| Tube, Model B host | 20.57 | 25.04 | 20.39 | 9.40 | 25.04 | 10.30 | 23.62 |

The one drop, 25.40 to 25.35 on the Master host's sun window (measured again
on 5efa684's build: 78,751 cycles an iteration against 78,900), is 0.2% over
13 iterations; nothing in flight runs the code that changed, but the run's
addresses moved. Its cause was not traced.

## The soak against SNG47: three disc bugs (branch `tube-fix-oscli-case`, 2026-11-06)

An elite-agent soak (agentplay with the Tube as the candidate, `TUBE=Master` and
`TUBE=B`: 14 sessions a host, 2,118 game minutes, 1.79 million iterations
compared with SNG47; scratch/soak in the soak-harness worktree) found three
ways in which the Tube's disc commands did not do what the original does. All
three come from one of SNG47's own bugs: DELT copies the name to delete one
byte too far (X = 9, not 8), over the first byte of savosc's "SAVE", so after a
delete the next save's command starts with whatever byte followed the name in
INWK. The original keeps that broken command, and answers the save with "Bad
string", "Bad command" or "Bad name", or saves if the byte is "s".

### 1. A lower-case "save" (fixed in 2372163)

The MOS takes "save" as SAVE; p_oscli recognised only upper-case S and L when
choosing to send commbuf to the host (mode 1) and to bring it back (mode 2),
so the host saved its stale buffer (soak-cur-death-s909 on the Model B host:
six commander files of &FF). p_oscli now masks the byte with &DF first.

### 2. The Master host crashed on an unrecognised command

"<F2>AVE :0.E.CLAUDE ..." (or "XAVE", "AAVE", "/AVE", "<BD>AVE") is offered to
the ROMs, which decline it; DFS then runs it as *RUN, finds no file in the
directory or the library, and hands it back through FSCV 11. The MOS's FSCV
11 handler answers "Bad command" only if &DF02 bit 7 is set; otherwise it
selects the filing system that &DF00 names and, if that is the current one
(&DF01), passes FSCV 11 to the filing system again. hstart, hzout and hzin
moved all 32 pages of HAZEL, and only &DFC0-&DFFF (DFSST2) was put back for a
disc command, so the MOS's page held the loader's staging zeros: &DF00 =
&DF01 = &DF02 = 0, and DFS and the MOS called each other until the host's
stack wrapped, DFS ran $.ELITE (the host's loader, at &2000 over the host's
code) and the host ran main RAM at &3030 and wrote page &0D. The Model B host,
with no HAZEL, was right.

hzmv now moves 31 pages (&C000-&DEFF): the host's HAZEL contents end below
&DF00 (the recursive tokens to &DEE9), so the MOS's page &DF00-&DFFF is the
MOS's own at all times, and the host no longer saves and restores
&DFC0-&DFFF (DFSST2 stays the Master port's). No new bytes; the host's code
is 18 bytes shorter.

### 3. A load of overlay D undid DELT's damage

savosc is in overlay D, which each load of D restores from the host's image,
so after a launch and a docking the command was whole again and the save
worked where the original says "Bad string" (soak-cur-mission2-s903,
iteration 5748, both hosts). savc0, one byte in the low code (PLOW, now 27
bytes free; no resident or overlay S bytes), holds savosc's first byte: DELT
copies it there after its loop, and the save puts it back into savosc before
the command (12 bytes of overlay D code, which has 6,867 free). The Master
port is unchanged.

The soak harness's two workarounds for these bugs (deltsave, badcmd,
`TUBEWA=none`) are gone.

### Checks

* tube/tools/tbadsave.mjs, both hosts: savosc's first byte poked as DELT
  leaves it (savosc and savc0), a new game, docked, "@" 2 CLAUDE drive 0; the
  same on SNG47 (master/reference). &F2, &BD, "X", "A", "/": "Bad command"
  (254); 0 and &18: "Bad string" (253); &80: "Bad name" (204); "s": saved.
  Every byte gets SNG47's error, number and message, on the parasite (once),
  the host back in its loop with its stack whole (lowest &C4-&DD in the
  command), never in main RAM. Before: the Master host ran main RAM for the
  first five.
* The three repros (master/tools/agentplay/repro/tube-*.jsonl), replayed on
  both hosts with no workarounds: tube-oscli-lowercase-save 25,011
  iterations clean, tube-badcommand-hostcrash 11,462 clean (it ran to its
  log's end; before, the Master host crashed), tube-delt-savosc 5,747 clean
  (both machines answer the save "Bad string" at iteration 5747).
* harness/mlib.mjs: runElite's labelOf now takes overlay D's labels while D
  is in and S's otherwise (D's and S's share addresses). With D's code moved
  by 12 bytes, a key wait in gnum was named after a routine of S and
  makePilot never answered it: tscenes.mjs's flight stopped at the Buy Cargo
  screen (20 iterations of 318, until its time ran out).

### Gates (both hosts)

* tgate.sh: Master port byte-identical; lockstep 16,002 iterations clean,
  TUBEINT 602 clean; pixels 13,441 frames matched (7 sampling gaps), 0
  mismatched; dashboard 2,738 matched; saves byte-identical; storage 97
  pages, 0 differ; crash, station and docking ok; overlays 11 D and 12 S
  loads, none within the space view. Speeds (it/s, 1000-1400, 0-3550,
  300-403, 12105-12212, 15987-16000): Master host 23.27, 22.10, 11.33,
  12.71, 25.34 (before: 23.28, 22.10, 11.33, 12.72, 25.40); Model B host
  20.57, 20.39, 9.40, 10.30, 23.62 (before: 20.55, 20.39, 9.40, 10.30,
  23.62).
* tscenes.sh: the 13 scenes, 0 drops, 0 drawn whole, only the known flare
  frames differ (sunnear 416-417, sungrow and sunswap 339-340).
* tdrows.mjs, iterations 300-420, 1000-1400, 12105-12220 and 15900-16000:
  734 frames, 90,862 band rows, 0 wrong (both hosts).
* tsavetest.mjs (in tgate.sh): save, load, the error path and the catalogue
  as before on both hosts.

### The soak sessions again

Every session that ended or diverged on these bugs (death-s909, load-s914,
mission2-s903, debrief2-s906), and the others the workarounds had covered
(debrief1-s905, wanted-s908, rich-s910, keyboard-s911, load-s913), replayed
from its log with no workarounds (`TUBEWA=none`, now gone) on each host, to the
log's end, observation on. load-s913 starts from the disc that jameson-s901
saved (its E.CLAUDE added to this build's disc), and load-s914 from the disc
that this replay of death-s909 saved (replay.mjs --savediscs).

| session | iterations | Master host | Model B host |
|---|---:|---|---|
| soak-cur-death-s909 | 50,114 | clean | clean |
| soak-load-s914 | 10 / 11 | clean | clean |
| soak-cur-mission2-s903 | 171,106 | clean | clean |
| soak-cur-debrief2-s906 | 63,256 | clean | clean |
| soak-cur-debrief1-s905 | 73,765 | clean | clean |
| soak-cur-wanted-s908 | 116,112 | clean | clean |
| soak-cur-rich-s910 | 117,729 | clean | clean |
| soak-cur-keyboard-s911 | 94,380 | clean | clean |
| soak-load-s913 | 112,556 | clean | clean |

That is 798,000 iterations a host with no findings: no divergence, no
differing save file, no page &0D write. death-s909 and load-s914 used to end
with six commander files of &FF and a control-flow divergence, debrief2-s906
with a differing E.C, and mission2-s903 with the save at iteration 5748.

## Nothing the space view runs in overlay D (branch `tubediscs`, 2026-11-05)

SUN's part 3 had been in overlay D since the disc heap's room was made, but
it also runs in the space view whenever Elite's sun is on screen: SUN goes
on past H_SUN for its random numbers and the sun line heap, and its part 2
fell into part 3's stub. Every such iteration loaded D for it and S back
for the frame: run1 (the half-spin original's game) from iteration 15987
ran at 3.11 it/s on the Master host. The pixels and the game were right.

### What the space view runs, back in the resident code

An audit of every call into overlay D (the 53 stubs, by their callers)
found four more routines that flight reaches, none of them in run1; each
is resident again, as on the Master port (its "Tube: ovl D" tag gone):

| Back in the resident code | Bytes | The space view's call |
|---|---:|---|
| SUN's part 3 | 155 | Elite's sun on screen (SUN part 2 falls into it) |
| EDGES | 49 | SUN's part 3, HLOIN2 (parts 2 and 4) and WPLS (the sun leaving the screen) |
| FRS1, fq1 | 38 | FRMIS: a missile fired |
| tnpr1, tnpr | 37 | the main loop's part 8: cargo scooped |
| TT147, prq | 10 | hyp: "range?" when the fuel is too little |

The resident code gains 289 bytes, less the six stubs it had (30): 259. The calls into
D from flight that remain all leave the space view through a TT66 or a
new game: the charts (TT22, TT23 ...), TT18 (the hyperspace tunnel),
ESCAPE, DEATH's canisters (fq1, after its TT66), BEGIN and BAY.

### The room (lossless)

| Where | Bytes | What |
|---|---:|---|
| The low code, below CODE% | 101 | p-disc0.asm (the disc heap's drop, the surface's cold paths) assembled at the workspace's end (PLOW, &137F-&13E3), copied in by p_boot from the boot's staging area; the workspace ends 53 bytes lower as its last variables (the disc heap's flags and counts, the flare's probes, R_POLY's scratch) go into the hole between WP's VEC and the dummy SHEILA byte (&0CD1-&0D05), which p_boot zeroes |
| Overlay D | 58 | HFS1 to HF8, the tunnels' rings (63 bytes, a stub of 5): HFS2, with LAUN, stays resident and falls into HFS1's stub after its TT66, so a docking takes S out in direct mode as CIRCLE2's stub did |
| Overlay D | 31 | BRIEF's start, before its frames (36 bytes, a stub of 5): reached only by DOENTRY's JMP, and its stub jumps (streams.py's NORETURN), so no call into D is on the stack for the briefing's frames (BRL1 on, resident) |
| Overlay S | 36 | fh_rect, the hangar's rectangles (gfx-hangar.asm's new "Area: ovl S" block): only f_hback calls it, as F_FRAME's lines, with S in |

Headers and tag lines only in the shared sources: the Master port
assembles byte-identically. The resident code ends at &AFE9 (22 bytes
free), OVL_START stays &B000; overlay D is 10,527 bytes (42 pages, 6,881
free) and S 17,339 (69 bytes free to the ring), so the hosts' storage is
as before (97 pages). Not workable, by the overlay manager's rules: DOENTRY
past LAUN (HALL's frame would come back into D with S in), BRIEF's frames
(no call into D on the stack to bring D back), the line clipping (LL145:
an enemy's laser at us in flight). PAUSE, D's, still ran the briefing's
rotating ship with D's routines on the stack, so each of those frames
loaded S and D back (fixed in the section above).

### Checks

tube/tools/tswap.mjs now counts the swaps within the space view (S loaded
back with GMODE bit 7 still set: no TT66 between the call into D and the
next frame); tgate.sh runs it over run1 on both hosts with --max 0: 11
loads of D and 12 of S, none within the space view (before: 27 and 28, 14
within it). tube/tools/tdock.mjs, also in the gate, runs what run1 does
not: a docking from the space view with the Constrictor mission's
briefing (harness/mbrief.mjs's brief1 state, GOIN), its key waits, STATUS,
the launch and 50 iterations of flight: the same labels reached and the
same overlay loads as before, the same screens (but the rotating ship's
phase at a key wait), no crash.

### Gates (both hosts)

* tgate.sh: Master port byte-identical to 7b80a99's; lockstep 16,002
  iterations clean, TUBEINT 602 clean; pixels 13,441 frames matched (7
  sampling gaps), 0 mismatched; dashboard 2,738 matched; saves
  byte-identical; storage 97 pages, 0 differ; crash, station and docking
  ok; overlays as above.
* tscenes.sh: the 13 scenes, 0 drops, 0 drawn whole, only the known flare
  frames differ (sunnear 416-417, sungrow and sunswap 339-340).
* tdrows.mjs, iterations 300-420, 1000-1400, 12105-12220 and 15900-16000:
  734 frames, 90,862 band rows, 0 wrong (both hosts).

### Speeds

run1's windows, it/s (the Master host's parasite at 4 MHz, the Model B's at
3 MHz); 15987-16000 is Elite's sun in flight:

| | 1000-1400 | 0-3550 | 300-403 | 12105-12212 | 15987-16000 |
|---|---:|---:|---:|---:|---:|
| Original (SNG47, the half spin) | 12.89 | 15.99 | 8.12 | 8.50 | 22.76 |
| Master port (7b80a99) | 15.29 | 17.00 | 7.14 | 7.59 | 25.69 |
| Tube, Master host, before | 23.27 | 22.10 | 11.33 | 12.71 | 3.11 |
| Tube, Master host | 23.28 | 22.10 | 11.33 | 12.72 | 25.40 |
| Tube, Model B host | 20.55 | 20.39 | 9.40 | 10.30 | 23.62 |

"Before" is 8595446's build (on the Model B host its windows other than
the sun's were the same as now: 20.55, 20.39, 9.40, 10.29). Elsewhere nothing changed beyond 0.01 it/s (3420-3550 and 5355-5457 are at
the 25 fps cap on every build).


## The circle engine's arithmetic, its holds and the half spin; room for overlay S (branch `tubediscs`, 2026-11-04)

full-master 7b80a99 merged: the circle engine's Tier A arithmetic (pis_t,
the 192-entry square root table; the zero-page-pointer 16 x 16 multiply;
the tighter divide; short products), the circles' records made on the
iterations the planet turns (MCNT even, a multiple of 4 in deep space) and
held, moved with the disc, on the others, and the planet's half spin made
in the game: H_MVS4 (MVEIT part 7's last MVS4) skips part 8 for the planet
on iterations with MCNT odd. On the parasite H_MVS4 is resident, in the
run. The SNG47 patch that matches it (master/tools/agentplay/lib.mjs,
harness/mlib.mjs) applies to any build without H_MVS4, so the Tube's
lockstep, pixel and speed replays get it as the Master port's do.
gfx-merid.asm and gfx-planet7.asm have no Tube conditionals and grow by 984
bytes: overlay S goes from 16,319 to 17,303 bytes, which from &B400 would be
919 bytes past the ring.

### Room: what the space view never runs, into overlay D

Overlay S keeps every feature (the engine runs every iteration in flight,
in game context and in the frame, so it must be in memory with the rest of
the space view); the room comes from resident code that runs only on the
screens drawn directly, or while docked, or never on the parasite at all
(the host does it). Each part is a block of its own in elite-source.asm
(headers only: the Master port assembles byte-identically), tagged "Tube:
ovl D", or "both, ovl D" and "bothb, ovl D" (new in streams.py) where the
hosts keep a copy of the block; the Tube halves go by their files' "Area:
ovl D" passes (gfx-hooks.asm and gfx-hangar.asm are passed now too).

| Moved to overlay D | Bytes | Why the space view never runs it |
|---|---:|---|
| FILLKL's own scan, fkdet, fkl to fkrb | 188 | never run: FILLKL jumps to p_fillkl first (the host scans the keyboard) |
| DA1 to DA6 (TT26's justified paragraphs) | 138 | DTW4 bit 7 without bit 6 comes only from MT14, through overlay D's extended tokens |
| DEEOR, COLD, setzp, SETINTS, SOFLUSH, SOUS1, SOOFF, p_soflush | 124 | the boot, once, with D in |
| CLYNS, H_CLYNS, G_CLRTEXT, F_CLRTEXT, p_clyns | 86 | MESS and me2 call CLYNS only off the space view |
| TT17afterall to TJS1 | 84 | TT17 off the space view |
| EN1 to EN5 (DOENTRY's missions) | 78 | after the hangar (HALL, overlay D's), docked |
| RREN, RRL1 (CHPR's glyph drawing); RRDEL and ZES2 (its deletion) | 77 | never run: H_CHAR and H_DEL return from CHPR first |
| HLOIN3, p_hloin | 52 | HLOIN past H_HLOIN: off the space view |
| TT217, NEWBRK, stackpt | 52 | the disc menu's keys and its error path (p-io.asm's, in D) |
| BAY, BRIS, TT170, TT67K, F_HANG0 | 44 | docked, the briefings' first screen, the game's start |
| TT110L (TT110's launch) | 43 | docked |
| PIXELD, p_pixel | 34 | PIXEL past H_DOT: off the space view |
| T95D (T95 on a chart) | 18 | on a chart |
| DET1's 6845 write, WSCAN's wait | 18 | never run: they jump to p_det1 and p_wscan first |

Nothing moved leads to a frame of the space view while it is on the stack:
F_FRAME would load S and then, with D's routines on the stack, D back,
every frame (TT102's "@", whose new commander restarts the title, stays
resident). The labels the code around them shares stay resident as blocks
of their own (SOUR1, RR2, RR4, DA7, out, NLUNCH, PXOFF), and every stub the
run gained (BAY, BRIS, CLYNS, COLD, DA1, DEEOR, EN1, EN4, HLOIN3, PIXELD,
RRDEL, RREN, T95D, TT110L, TT17afterall) is a call or fall-through from a
path that is off the space view or never run. The frame layer's small state
(F_BX, F_BY, F_DCOL, f_tcol, f_zsv, F_SLV: 125 bytes) moves into the glue,
where the run's first ALIGN (before log, now at &2300) takes it into its
padding.

The resident code ends at &AFD0 (47 bytes free), OVL_START is &B000 and
overlay S ends at &F396 (105 bytes free to the ring); D is 10,720 bytes
(42 pages), 6,688 free. The hosts: the Master host stores the overlays' 97
pages (D's 42 and S's code's 55, 8 more than before) in 105 slots, as bank
4's STA-run page tails (bytes 192-255) now hold pages as bank 7's do (HSTB4
on the disc, 8 of its 16 slots used); the Model B host's bank S holds D at
42 of its 50 pages, and bank D S's code at 55 pages, 9 free. On the
original's run1 (before the merge) the overlay loads are unchanged by the
move: 20 of D and 20 of S, at the same iterations.

Still possible without losses if S grows again: the parasite's stack page
(the bottom of page 1 could hold a table once the parasite's deepest stack
is measured); not workable: a third overlay for the engine (it runs every
iteration). Not taken, with losses (bytes each): PMQ as a subroutine on the
Tube (115), a three-page ring (256), the old square root (226), no kept rows
(566). rp_mul16 and pm_mul16 (both 16 x 16 multiplies in S) are not
interchangeable: rp_mul16's callers hold the rasteriser's edge state in the
zero page pm_mul16 uses. No second copy of any table was found.

### The original with the half spin plays run1 differently: a death, and LOINQ's C

The planet's vectors reach the game through K2, so with the half spin
run1's recorded keys play out a different game after the first launch: it
flies on from the system it jumps to, is killed at iteration 10657 and
starts again at Lave, and it never docks before 16000. The death showed a
Tube bug that run1 had never reached: the parasite's LOIN and LOINQ
(p-dash.asm: the host draws the line) left C as it came, where Master's
LOINQ leaves it clear but for some lines of one or two pixels; DEATH's BOX
ends with a LOINQ and nWq's first DORND takes C in, so the stardust and the
random numbers differed. The parasite's LOINQ now returns C as Master's
does: clear, but set for a point with X1 >= 128, for (X1, Y1) to (X1 + 1,
Y1) with X1 MOD 4 = 0, and for (X1, Y1) to (X1, Y1 - 1) or (X1 + 1, Y1 - 1)
with Y1 MOD 8 = 0 (Master's LOINQ, its listed bytes run in a 65C02 model,
over every line of up to two pixels each way, 1.2 million, and 3,000 random
lines: C on entry never matters, and every longer line ends with C clear).
51 bytes, in the glue, which the ALIGN's padding takes. Checked first on
the original's run1 with a death forced at iteration 1000 (a poke: FSH,
ASH and ENERGY low, the planet at z = 256), which diverged at the death
before and is clean after.

The pixel references (scratch/master-ref.ssd, scratch/fbref,
scratch/dashref) are made again from 7b80a99's build (the previous ones are
kept as scratch/*-68c5dba).

### Gates (both hosts)

* tgate.sh: Master port byte-identical to 7b80a99's; lockstep 16,002
  iterations against the patched SNG47 clean (through the death), TUBEINT
  602 clean; pixels: 13,442 frames (Master host) and 13,443 (Model B)
  matched, 0 mismatched; the dashboard 2,737 and 2,738, 0 mismatched; saves
  byte-identical; storage 97 pages, 0 differ; crash and station ok.
* tscenes.sh: the 13 scenes, 0 drops, 0 drawn whole, only the known flare
  frames differ (sunnear 416-417, sungrow and sunswap 339-340), with the
  Master host's parasite at 4 MHz and the Model B's at 3 MHz as the script
  asks (harness/mlib.mjs's runElite now boots the Tube at TUBEMHZ, as
  tmachine.mjs does; it ran every Tube at 3 MHz before).
* tdrows.mjs, iterations 300-420, 1000-1400, 12105-12220 and 15900-16000: 734
  frames, 90,861 band rows, 0 wrong (both hosts).
* Before the merge, on the original's run1, each commit's gate: as before,
  speeds within 0.02 it/s.

### Speeds

run1's windows (main-loop iterations per emulated second; the Master host's
parasite at 4 MHz, the Model B host's at 3 MHz), with the half-spin
original as the reference. As run1 now plays a different game after the
first launch, 3420-3550 and 5355-5457 are open space (everything but the
original at the 25 fps cap) where they were the docking and the second
beach-ball approach, which is now 12105-12212 (the launch from Lave after
the death):

| | 1000-1400 | 3420-3550 | 0-3550 | 300-403 | 5355-5457 | 12105-12212 |
|---|---:|---:|---:|---:|---:|---:|
| Original (SNG47, the half spin) | 12.89 | 27.99 | 15.99 | 8.12 | 29.69 | 8.50 |
| Master port (7b80a99) | 15.29 | 25.04 | 17.00 | 7.14 | 25.04 | 7.59 |
| Tube, Master host | 23.27 | 25.04 | 22.10 | 11.33 | 25.04 | 12.71 |
| Tube, Model B host | 20.55 | 25.04 | 20.39 | 9.40 | 25.04 | 10.29 |

300-403 (the first launch: the same scene in both runs) compares with the
original's run1: the Master port 6.46 to 7.14, the Master host 10.58 to
11.33, the Model B host 8.71 to 9.40 (the arithmetic and the holds). The
move into overlay D and LOINQ's C cost nothing: on the original's run1 the
gate's five windows are as before within 0.02 it/s.

The Master port's own gate run (harness/mcompare.mjs --iters 10000, with
--tube and TUBEMHZ 4 or 3 for the Tube: the deterministic pilot's launches,
fights, approaches and hyperspace jumps, the same game on every build;
flight iterations per emulated second): the original 14.14, the Master
port 12.61 (0.892), the Tube's Master host 19.84 (1.402), its Model B host
17.04 (1.205).


## The distant dot under the faces (branch `tubediscs`, 2026-10-31)

full-master 09cd0af and 68c5dba (f_sdot: a ship's distant dot drawn under its
faces from z_hi = FC_DOTZ[type] out, and as the dot alone when FC_MINVIS
skips the faces) add 186 bytes to the parasite's resident code, which put
overlay S 191 bytes past the ring. Room, by moving resident blocks that run
only with overlay D in (tube/tools/pcov.mjs now records the overlay in at
each address: bits 16 and 32) into D, by their "Tube: ovl D" tags:

| Block | Bytes | Stub |
|---|---:|---|
| NA2% (the default commander, read only by JAMESON) | 100 | none |
| PAUSE, MT23, MT29 (one fall-through run; JMTB's) | 36 | none |
| PAUSE2 (JMTB's) | 11 | none |
| MT6, MT5 (JMTB's) | 13 | none |
| EDGES (SUN part 3's; HLOIN2's, which run1 never calls) | 34 | 5 |

The resident code now ends at &B3E3 (28 bytes free to &B3FF), OVL_START is
&B400 again and S ends at &F3BE (65 free to the ring). Code before the
font's alignment (CLYNS, p_clyns) frees nothing: the padding takes it.
NA2%'s checksum (tube/build.sh) is now set in D's image (HOVD) as well as in
PCODE's copy. D is 9,665 bytes, 38 pages: the Master host's storage takes
one more page, bank 5's from &B800 (its code ends at &B579). The lockstep's
compared NA% region (harness/mlib.mjs) is NA% to CHK, the last saved
commander and its checksums, without the constant NA2%.

Gates, both hosts: Master port byte-identical to 68c5dba's build; lockstep
16002 clean, TUBEINT 602 clean; storage 89 pages, 0 differ; pixels against
68c5dba's fbref 14605 matched, 6 sampling gaps, 0 mismatched; dashboard 3529
matched; saves, crash, station ok; overlay loads D 21, S 21 and tswap's 14
swaps in 12 iterations, as before. The 13 bench scenes: 0 drops, 0 drawn
whole, only the known flare frames differ. harness/mdotgap.mjs (--pose,
--title) passes on the Master port; it reads the Master's screen, so the
Tube's dot is checked by the pixel gate instead. Speeds: as before within
0.02 it/s (Master host 0-3550 20.44, 300-403 10.58; Model B host 0-3550
18.09, 300-403 8.72).

## Overlay S's state never kept on the host (branch `tubediscs`, 2026-10-30, fourth pass)

Overlay S's state (3,328 bytes, 13 pages: the dirty extents, the disc
spans, the written extents, the rasteriser's scalars and the disc heap) is
now never stored on the host. Before this, when S went out in space mode
its state went to the host (C_OVLPUT) and came back with S (C_OVLGET of a
third "overlay"); now the hosts keep only S's image from the state's end,
and the state is rebuilt on the parasite (p-ovl.asm's ovl_need).

**The swaps** (tube/tools/tswap.mjs: S going out while GMODE bit 7 is set).
Every one is a call into overlay D that leaves the space view for a screen
drawn directly; none is in flight proper. Run1 0-16000, 14 swaps in 12
iterations: DFAULT and STATUS together at 0 and 5161 (the status screen),
TT18 at 403, 3956, 5457, 9235 and 13168 (hyperspace), HALL at 3551, 8818,
12766 and 15875 (docking), TT23 at 5073 (the short-range chart); in 0-6000,
9 of them, which made the 9 state loads.

**What is invalidated, and how** (r_lost, p-lost.asm, at overlay S's end so
that S's hot code keeps its addresses). Nothing is known of either buffer:
in each, every row inside the border (1-191) is dirty from 2 to 253 (the
frames' clip window), with no disc rows, no second disc and no kept rows
(R_RESETBUF: k_clear and the per-buffer scalars); the disc heap is emptied
(both capacities 0: the next fit starts the surface's rows unknown, each
buffer repainting them whole once, as R_INIT leaves it); nothing is written
(R_WR, r_wt). Each buffer's next frame blacks the play area (prep, or the
disc layer's black on the dirty extent less the new span) and draws the
frame; the text map and the sights, which redraw what a frame writes over
(f_text2, f_sight2), come back over it, giving the Master port's pixels.
Phase B, the flare's probes and the stars' relay hold nothing between
frames; the text map, the star records (on the host) and the counts are
resident and untouched. If S went out in direct mode, as before, the next
space-mode frame starts buffer 0 afresh (GSTASH, f_b0new).

**Freed.** Master host: bytes 192-255 of bank 4's STA-run pages (&8000-&BFFF),
4,096 bytes in 64 pieces of 64 (the state used 52 of them; the rest were
already spare), with hss_get, hss_put and C_OVLPUT's handler (h_ovlput and
its page loop) gone; the space could hold 16 more overlay pages kept as
four pieces (as bank 7's are), or tables read with bank 4 paged. Model B
host: bank D now holds S's image from &8000 (51 pages, to &B2FF), leaving
&B300-&BFFF free (3,328 bytes, 13 contiguous pages: room for more overlay
images or host tables), with hb_ovlput gone. The parasite's resident glue
is 40 bytes shorter (the state's send); overlay S gains r_lost (63 bytes,
65 free).

**Cost of a swap** (2 MHz cycles, the Master host at a 4 MHz parasite /
the Model B host at 3 MHz, run1 0-16000):

| | Master host before | after | Model B host before | after |
|---|---:|---:|---:|---:|
| S going out (ovl_need, with D's load) | 297,440 | 226,406 | 319,468 | 242,604 |
| S's state back (13 loads) | 64,723 | 0 | 64,693 | 0 |
| the 48 iterations from each swap to 3 after it | 99,660,186 | 98,399,486 | 102,560,894 | 101,340,610 |

The state's two transfers cost about 136K cycles a swap; r_lost and the
whole repaint of each buffer's next frame cost less than that (the swaps
nearly always change the screen anyway). Around the swaps (it/s, before /
after): Master host 395-420 13.38 / 13.84, 3545-3570 8.58 / 8.70, 5150-5175
3.81 / 3.84; Model B host 11.47 / 11.71, 8.19 / 8.30, 3.27 / 3.30. Wider:
0-6000 19.46 / 19.48 and 17.01 / 17.02, 0-16000 20.16 / 20.17 and 18.02 /
18.03.

**Speed** (it/s, the usual windows; the Master host at 4 MHz, the Model B
host at 3 MHz):

| Host | Flight | Docking | 0-3550 | Beach 300-403 | Beach 5355-5457 |
|---|---:|---:|---:|---:|---:|
| Master, before | 21.59 | 10.75 | 20.43 | 10.49 | 10.44 |
| Master, after | 21.59 | 10.75 | 20.43 | 10.60 | 10.51 |
| Model B, before | 17.77 | 10.21 | 18.09 | 8.66 | 8.29 |
| Model B, after | 17.77 | 10.21 | 18.10 | 8.71 | 8.33 |

The beach windows end on a swap (TT18 at 403 and 5457), so they lose the
state's send.

**Gates** (scratch/gnost, both hosts): Master port byte-identical (disc
sha1 18bd6de3...); lockstep 16002 clean, TUBEINT 602 clean; storage 88 pages,
0 differ (tstore.mjs: every page the host keeps is now an image, nothing set
aside for S's state); pixels 14606 matched, 0 mismatched; dashboard as
before (fbcmp's 51 alignment artefacts); tsavetest, tcrash, tstation ok.
tdrows, both hosts, 300-420, 1000-1400, 3940-3975, 5150-5175 and 5355-5470
(the swaps at 403, 3956, 5161 and 5457 inside): 764 frames, 88,507 band
rows, 0 wrong, 0 stray writes, 0 unverified.
The 13 bench scenes (tscenes.sh, scratch/scnost), both hosts: 0 drops, 0
drawn whole, only the known flare frames differ (sunnear 416-417, sungrow
and sunswap 339-340). The same tdrows windows on the build before give the
same 76 rows of black over black outside the band.
Small-heap fallback (HEAPN 900 smaller, Model B host): run1 0-6000 1,548
drops and frames drawn whole, pixels 5,341 matched, 0 mismatched; tdrows
(the windows above) 0 wrong.

## The command stream: fewer bytes, cheaper sends (branch `tubediscs`, 2026-10-30, third pass)

**The stream before** (tube/tools/tstream.mjs, run1, bytes an iteration;
the host's cycles for the command at 2 MHz, Master host, 4 MHz parasite):

| Window | All | C_DSPANS | its row bytes and &FF row ends | C_SPANS | C_STARS | other |
|---|---|---|---|---|---|---|
| flight 1000-1400 | 697 | 571 (35.2K host cycles) | 68 + 68 | 0 | 66 | 60 |
| docking 3420-3550 | 1,309 | 506 (45.3K) | 101 + 101 | 592 (83.0K) | 65 | 146 |
| beach 300-403 | 1,319 | 1,036 (64.9K) | 126 + 126 | 0 | 65 | 218 |
| beach 5355-5457 | 1,923 | 1,657 (100.7K) | 163 + 163 | 0 | 66 | 200 |

The disc layer's spans are most of it, and their rows nearly always follow
one another (row + 1: 98-99% of rows). The polygons' rows (C_SPANS) are
already two bytes a row, and docking's host time in them is the filling.
Nearly every byte goes through the ring in every window (tube/tools/dprof.mjs:
the ring's stubs and IRQ, about 35 parasite cycles a byte, 15-21% of the
parasite's time on the beach, against 10 for a direct send).

| Change | Bytes an iteration (flight / docking / beach 300 / beach 5355) | Host cycles in C_DSPANS (same) | Master host it/s | Model B host it/s | Kept |
|---|---|---|---|---|---|
| before | 697 / 1,309 / 1,319 / 1,923 | 35.2K / 45.3K / 64.9K / 100.7K | 21.31 / 10.68 / 20.27 / 10.34 / 10.20 | 17.54 / 10.08 / 17.96 / 8.56 / 8.13 | |
| 1. C_DSPANS: 0 for the next row (no row byte, no &FF), &FF and the row otherwise, &FF 0 at the end; r_dspin reads XL into X and the row into Y | 632 / 1,210 / 1,195 / 1,760 | 33.8K / 43.8K / 62.4K / 97.1K | 21.50 / 10.75 / 20.39 / 10.46 / 10.37 | 17.71 / 10.18 / 18.08 / 8.65 / 8.26 | yes |
| 2. The ring's stubs without their CLI (2 cycles a byte; p_sync clears the I flag in hframe's pushed flags in ring mode, the one place a PLP turned interrupts off in ring mode: 1,178 stub entries in 0-3550, now none) | the same | the same | 21.59 / 10.75 / 20.43 / 10.49 / 10.44 | 17.77 / 10.21 / 18.09 / 8.66 / 8.29 | yes |

(it/s in the order flight / docking / 0-3550 / beach 300-403 / beach
5355-5457.) Against before: Master host +1.3% / +0.7% / +0.8% / +1.5% /
+2.4%; Model B host +1.3% / +1.3% / +0.7% / +1.2% / +2.0%. Space: HAZEL one
byte less (r_dspin 76 bytes, from 77), the resident parasite code the same
size (the stubs' 12 CLIs paid for p_sync's 12 bytes), overlay S's psb 10
bytes more (from the padding before the flare's page).

Looked at and not done: the colour byte predicted (a span's colour equals
the colour at the same place in the row two above 88-99% of the time, but
the table on both sides costs about 20 parasite cycles a span against 35 a
byte saved, and the host about 5 a span, a loss in host-bound docking);
contiguous spans (XL = the last XR + 1, 23-30% of spans: the test costs
more than the bytes save); C_SPANS rows as deltas (docking is host-bound,
and the host would decode more).

**Gates** (scratch/bw/g1, both hosts): Master port byte-identical to
full-master 91e431c's; lockstep 16002 clean, TUBEINT 602 clean; storage 88
pages, 0 differ; pixels 14606 matched, 0 mismatched (the dashboard's 51 are
fbcmp's alignment, as before); tsavetest, tcrash, tstation ok. The 13
scenes: 0 drops, 0 drawn whole on both hosts, only the known flare frames
differ. tdrows: both hosts, 604 frames, 86,275 band rows, 0 wrong.
Small-heap fallback (HEAPN 900 smaller, Model B host): run1 0-6000 pixels
5,341 matched, 0 mismatched; tdrows 0 wrong.

Discs: ~/elite-tube-play/solid-elite-tube-master-f5327bd.ssd and
solid-elite-tube-modelb-f5327bd.ssd.

## The Model B host's last fixes (branch `tubediscs`, 2026-10-30, second pass)

Then the three proposals from the gap's table below, each measured with
tube/tools/thcmd.mjs at TUBEMHZ=3 (host cycles an iteration at 2 MHz;
flight / docking / 0-3550 / beach 300-403 / beach 5355-5457):

| Fix | Bytes | Host cycles an iteration | Kept |
|---|---|---|---|
| 1. Phase B's NMOS expansions by hand (the right end's DEC A, the plant, pb_end, pb_cr; pb_ob_e moved so that the even half needs no long branches) | -40 (bank P: 129 free, 89 before) | -83 / -2,875 / -122 / -9 / -28 (C_SPANS -3,555 docking) | yes |
| 1b. r_rowset's INC A as ADC #1 (the carry clear) | -4 | -325 / -1,052 / -226 / -1,030 / -880 (C_DSPANS) | yes |
| 2. r_spc's RTS planted through absolute operands (r_rowset patching their page, the unplant through X before the right edge, one copy) | +3 | -4 / -28 / +11 / -18 / -118: C_DSPANS +206 docking, -1,248 beach 5355; it/s the same to two places in every window | no |
| 3. The rupture's timer IRQ: R4, R6, R7, R12 only (R13 is 0 for every start address), the latch's high byte only, A only saved, point 2 in main RAM without paging | +91 main RAM (&7E00 part: 71 free), bank F -46 | -560 / -974 / -542 / -1,143 / -1,218 (the rupture's IRQs) | yes |

Fix 2 saves 3 cycles a span against r_rowset's 8 more a row (two page
operands), and the spans a row are too few (C_DSPANS about 1.3 a row,
R_SPAN one): it does not pay. The split is unchanged (tube/tools/trupt.mjs,
run1 1000-1100 and 3400-3600): every field is frame A of the buffer shown
(from line 40, 192 lines, display to row 24) then frame B of the panel
(from line 232, 80 lines to the vsync, display to row 7), as before; the
writes come at lines 48-55 and 236-241 (49-54 and 236-242 before); the
rendered pictures at iterations 1050 and 1090 equal the previous build's
pixel for pixel.

Model B host, 3 MHz (it/s):

| Build | Flight | Docking | 0-3550 | Beach 300-403 | Beach 5355-5457 |
|---|---|---|---|---|---|
| ed65cbc | 17.47 | 9.87 | 17.89 | 8.51 | 8.08 |
| + 1 (phase B) | 17.48 | 10.02 | 17.91 | 8.51 | 8.08 |
| + 1b (r_rowset) | 17.53 | 10.07 | 17.95 | 8.55 | 8.11 |
| + 3 (the rupture's IRQ) | 17.54 | 10.08 | 17.96 | 8.56 | 8.13 |
| Master host, row runs (FILL=rows, unchanged) | 17.54 | 10.12 | 18.02 | 8.56 | 8.13 |
| Model B against Master rows | 0.0% | -0.4% | -0.3% | 0.0% | 0.0% |

The Master host at 4 MHz is unchanged: 21.31 / 10.68 / 20.27 / 10.34 /
10.20 (its disc is bit-identical).

**Gates** (scratch/g2, both hosts): Master port byte-identical to
full-master 91e431c's; lockstep 16002 clean, TUBEINT 602 clean; storage 88
pages, 0 differ; pixels 14606 matched, 0 mismatched (the dashboard's 51
are fbcmp's alignment, as before); tsavetest, tcrash, tstation ok. The 13
scenes (scratch/sc2): 0 drops, 0 drawn whole on both hosts, only the known flare frames differ (sunnear 416-417, sungrow and sunswap 339-340). tdrows: both hosts, 604 frames, 86,275 band rows, 0 wrong. Small-heap fallback
(HEAPN 900 smaller, Model B host): run1 0-6000 3,065 drops and frames drawn whole, pixels 5,341 matched, 0 mismatched, tdrows 0 wrong; sunswap 243 drops, pixels as the full heap's.

Discs: ~/elite-tube-play/solid-elite-tube-master-a99709e.ssd and solid-elite-tube-modelb-a99709e.ssd (the build of a99709e and later).

## The bench's stars, small speedups, the hosts compared like for like (branch `tubediscs`, 2026-10-30)

Commits on `tubediscs` from dbcdeb8: 7b3be3f (tscenes), f627bc3 (FILL=rows),
083f4ad (dirty repair), 16a0731 (Model B: r_pgfix trim, NMOS fixes, profiling
tools), 3d9a03b (Model B: a set of row runs per buffer, lines in bank F),
ed65cbc (Model B: run page from a per-row table). Not pushed.

**The missing stars: the bench, not the renderer.** The stars the Tube
lacked were real size-2 stars that STARS had just respawned (KILL1). The
respawn reads RAND, which the scene poses at the start of each iteration; but
the flight to FROM differs by build (the boot's seeds differ from iteration 0,
and so does what the pilot meets), and on the Master port it left a shuttle
in slot 2 that the Tube's flight did not. TACTICS runs a slot's ship when MCNT
AND 7 is its slot, and the shuttle's TACTICS took one more random number in
iterations 306 and 314 (MCNT 250, 242) before STARS. So the Master port's
respawned star appeared one iteration before the Tube's (in buffer 1's frame,
which stays on show for two iterations): the parasite's R_SX/R_SS showed it
directly. Fix: tscenes.mjs clears ship slots 2-11 in the planet scenes, as the
sun scenes already did. All 13 scenes now match the Master port in their
stars on both hosts; the only differences left are the known flare frames
(sunnear 416-417, sungrow and sunswap 339-340).

**Small speedups** (overlay S had 128 bytes free, plus 34 of padding before
the flare's fl_htab page; measured with dprof.mjs and tspeed, cycles an
iteration, Master host 4 MHz unless stated):

| Candidate | Bytes | Measured | Kept |
|---|---|---|---|
| (a) one-colour rows' inline unchanged test | 30 | prow runs for 4.2 rows an iteration in flight: flight +10 cycles (worse), beach 5355 -145 | no |
| (b) dirty repair steps over the band's rows | 5 | beach 300-403 -435 (0.22%), 5355 -101, flight -44; docking +5; Model B within 0.1% | yes (083f4ad) |
| (c) unchanged-row loop for the second disc | ~100 | f_disc2 finds no second disc in any window of run1 (pd_row: 0 calls): no gain measurable | not built |
| (d) cheaper line dirty extents | ~0 | ~10K parasite cycles of line marking only in docking, which is host-bound on both hosts (the parasite waits on a full ring for 94K of its 374K cycles): no it/s gain possible | not built |
| (e) heap pointer caching (10 sites, 72 bytes) | 82 | parasite +0.02% (the patching each frame costs about what the sites save); speeds within noise | no |

Overlay S: 128 bytes free as before (b used the padding).

**The Model B host's patching, then gone.** The host profile (below) showed
r_pgfix, the patching of each run page for the buffer it was first used for
in a frame, as the largest single cost on the Model B host: 13K host cycles
an iteration in flight, 23K in docking and 23-29K on the beach. Two steps:

1. 16a0731: r_pgfix seven stores a pass (ADC or SBC with the carry left as
   set, X counting): 12.3 cycles a store against 16.7; and nmos.py hand fixes
   where it saved dead registers (r_spc's store of the RTS out of the run, 13
   cycles a span; the stars' RZ_PP reads and writes).
2. 3d9a03b, ed65cbc (the coordinator's request): no patching. Bank P holds
   both buffers' row runs, a page per character row: buffer 1's at
   &A000-&B7FF as before; buffer 0's, assembled for &1000, in the pages
   between: &8300-&8FFF, &9100-&98FF and &BC00-&BEFF (24 pages, 4.6K of
   runs, each page's bytes 191-255 free). r_rpy0 (&BF00) and r_rpy1 (after
   the stars) give each buffer's run page per row (192 bytes each);
   r_rowset and phase B's next character row read it with one `LDA ,Y`
   whose operand R_SETBUF points at the buffer's table. Every fill path
   (R_SPAN, r_dspin, phase B) stays in bank P with its runs, no paging per
   span. The room: the lines fill no spans on the Model B host (pixel by
   pixel), so they moved to bank F (hb-line.asm: R_LINE, its cold part, the
   arithmetic, r_pset, their own r_xo/r_lm/r_rm and variables, 2.9K at
   &AD14-&B875; C_LINE now runs without paging, f_bufpatch patches their
   screen base); PDATA (the polygon's and lines' inputs) moved to main RAM
   (&0FB0, 80 bytes); the &9000 region's padding became an ORG so the pages
   under it are free. Bank P: 89 bytes free at &82A7, 13 at &BBF3; bank F:
   1,802 bytes free to the dashboard's variables.

Model B host, 3 MHz (it/s): flight / docking / 0-3550 / beach 300-403 /
beach 5355-5457:

| Build | Model B host |
|---|---|
| dbcdeb8 | 16.64 / 8.88 / 17.30 / 8.18 / 7.80 |
| 16a0731 (r_pgfix trimmed, NMOS fixes) | 16.67 / 9.13 / 17.36 / 8.23 / 7.90 |
| 3d9a03b (two sets, no patching) | 17.41 / 9.76 / 17.85 / 8.49 / 8.03 |
| ed65cbc (per-row page table) | 17.47 / 9.87 / 17.89 / 8.51 / 8.08 |

Against dbcdeb8: +5.0%, +11.1%, +3.4%, +4.0%, +3.6%.

**The three-way benchmark** (all at TUBEMHZ=3, the same parasite image,
ed65cbc; FILL=rows is the Master host with the Model B host's row runs, all
in bank 5 and unpatched, the code that enters them unchanged):

| Host | Flight | Docking | 0-3550 | Beach 300-403 | Beach 5355-5457 |
|---|---|---|---|---|---|
| 1. Model B host (two sets of row runs) | 17.47 | 9.87 | 17.89 | 8.51 | 8.08 |
| 2. Master host, row runs (FILL=rows) | 17.54 | 10.12 | 18.02 | 8.56 | 8.13 |
| 3. Master host, full STA runs | 17.62 | 10.22 | 18.11 | 8.75 | 8.29 |
| 1 against 2 | -0.4% | -2.5% | -0.7% | -0.6% | -0.7% |
| 2 against 3 (the STA runs' worth) | -0.4% | -1.0% | -0.5% | -2.2% | -2.0% |

(Before the patching went, at dbcdeb8: Model B 16.64 / 8.88 / 17.30 / 8.18 /
7.80, so 1 against 2 was -5.2% / -12.3% / -4.0% / -4.4% / -4.1%.)

The full STA runs are worth 0.4-2.2%: 0.5K-4.3K host cycles an iteration of
drawing (each whole byte 4 cycles, not 5), most on the beach, where the
discs' spans dominate.

**Which side waits** (tube/tools/thcmd.mjs; the parasite's time and the
host's, 3 MHz). In flight and on the beach every host is idle 36-53% of the
time and the parasite is the bottleneck: what a slower host costs is ring
traffic (the parasite's sends go through the ring's stubs and IRQ while the
host is behind). Docking is host-bound on all three: the parasite waits on a
full ring for 9% (STA), 10% (rows) and 12% (Model B) of its time.

| Window | Host idle (B / rows / STA) | Parasite: ring full | Parasite: the ring's own cost (stubs, IRQ, mode) |
|---|---|---|---|
| flight | 51% / 52% / 53% | 0.1% all | 6.4% / 6.1% / 5.7% |
| docking | 5% / 6% / 7% | 12% / 10% / 9% | 11.5% / 11.8% / 11.8% |
| beach 5355 | 36% / 37% / 39% | 1.9% / 1.8% / 1.3% | 11.5% / 11.0% / 10.5% |
| beach 300 | 44% / 46% / 47% | 3.7% / 3.7% / 3.0% | 6.7% / 6.3% / 5.9% |

**The remaining gap, Model B host against the Master host with row runs**
(host cycles an iteration at 2 MHz, B minus Master; the rows sum exactly
to the gap, by construction: the wall is the host's busy time plus its idle
time; tube/tools/thacct.mjs):

| Category | Flight | Docking | 0-3550 | Beach 300 | Beach 5355 |
|---|---|---|---|---|---|
| the rupture's timer IRQs (two a field) less the Master's IRQ1 | +1,189 | +2,127 | +1,154 | +2,454 | +2,580 |
| other IRQs (vsync and sound, requests) | +202 | +300 | +238 | +365 | +344 |
| drawing commands' code: NMOS expansions, buffer bases (C_SPANS +2.4K docking, C_DSPANS +0.5-1.6K) | +524 | +4,146 | +671 | +792 | +1,558 |
| text, panel, direct mode | +14 | +162 | +34 | +237 | +332 |
| overlay storage, disc commands | 0 | 0 | +285 | -98 | -61 |
| the loop's dispatch, other commands, MOS | +14 | +15 | +6 | -79 | -25 |
| **work, total** | **+1,943** | **+6,750** | **+2,388** | **+3,671** | **+4,728** |
| the flip's wait at C_BUF | -191 | +724 | -397 | +1,358 | +89 |
| commands waiting for the parasite's next byte | +25 | -221 | +8 | +161 | +466 |
| the loop idle | -1,267 | -2,302 | -1,208 | -3,791 | -3,687 |
| residual | 0 | 0 | 0 | 0 | +4 |
| **gap (wall)** | **+509** | **+4,950** | **+791** | **+1,399** | **+1,600** |

Not significant: the Tube register access patterns (the same HRX/HTX code on
both hosts; the reads cost the same), paging (the Model B host now pages
less: the lines need none), buffer base patching (f_bufpatch once a frame;
r_rowset's ADC for the base costs 2 cycles a row more than the Master's ORA,
under 1K an iteration), star records (C_STARS and C_STARERASE +0.2K),
overlay storage (C_OVLGET within 0.1K). Of the extra work, the parasite
feels a part: where it is the bottleneck (flight, beach) the host's extra
work shows as more of the parasite's sends through the ring (the ring's own
cost +0.3-1.7K parasite cycles an iteration); in docking it waits on a full
ring longer (+4.6K/1.5). Before the patching went the same table's biggest
row was r_pgfix: +13.0K (flight), +23.2K (docking), +23.2K / +29.2K (beach).

**Ways to close the rest on the Model B host** (ranked by cycles per byte):

| Proposal | Saving (host cycles an iteration) | Bytes | Notes |
|---|---|---|---|
| Phase B's NMOS expansions by hand (pbr_e/pbr_o's DEC A, pb_cr's saved Y, the long branch at pb_d2_e, pb_plant's STY/LDY &E6) | ~1.5-2.5K docking, ~0.3K elsewhere | ~0-20 (bank P: 89 free) | the docking window's largest code difference (C_SPANS +2.4K) |
| r_spc's RTS plant through an absolute operand (the run page and offset patched into an STA abs) instead of LDY #0 : STA (RZ_PP),Y | ~3 cycles a span: ~0.5-1K | ~10 | needs room in the shared region (13 bytes free) |
| The rupture's IRQ: point 2 writes R4, R6, R7, R12, R13 every field; most are constant per frame: write only what changes, skip the X/Y saves | ~0.5-0.9K | ~-10 to +20 | the IRQs are +1.2-2.6K of the gap |

These would leave the timer IRQs' remainder and the vsync/sound IRQ as the
residual: the rupture is inherent to a Model B with a split screen.

**Gates** (scratch/gfin3, ed65cbc, both hosts): Master port byte-identical;
lockstep 16002 clean, TUBEINT 602 clean; storage 88 pages, 0 differ; pixels
14606 matched, 0 mismatched (the dashboard's 51 are fbcmp's alignment, as
before); tsavetest, tcrash, tstation ok. The 13 scenes (scratch/scfin3):
0 drops, 0 drawn whole, stars identical, only the known flare frames differ.
tdrows: Master host (083f4ad's parasite, unchanged since) and Model B host
(ed65cbc): 604 frames, 86,275 band rows, 0 wrong. Small-heap fallback
(HEAPN 900 smaller): run1 0-6000 3,065 drops and frames drawn whole, pixels 0
mismatched, tdrows 0 wrong; sunswap 243 drops, pixels as the full heap's.

**Speed at the target clocks** (it/s; dbcdeb8 -> ed65cbc):

| Host | Flight | Docking | 0-3550 | Beach 300-403 | Beach 5355-5457 |
|---|---|---|---|---|---|
| Master, 4 MHz | 21.30 -> 21.31 | 10.68 -> 10.68 | 20.26 -> 20.27 | 10.32 -> 10.34 | 10.19 -> 10.20 |
| Model B, 3 MHz | 16.64 -> 17.47 | 8.88 -> 9.87 | 17.30 -> 17.89 | 8.18 -> 8.51 | 7.80 -> 8.08 |

Discs: ~/elite-tube-play/solid-elite-tube-master-ed65cbc.ssd and
solid-elite-tube-modelb-ed65cbc.ssd.

## full-master bb6b3cd, every disc incremental, the flare's probes (branch `tubediscs`, 2026-10-29)

**Merged** full-master bb6b3cd: disc memory (R_NDN packed: the count in bits
0-6, the left colour in bit 7), the bomb's bolt as ten points with lines only
for the enemies' beams, the ship sort (F_ORD+0), explosion clouds from the
ship line heap (dot list 12), frame-time projection (LL9 records the ships
before part 6), screen clears forgetting the frame's records. The Master
port, Tube switches off, assembles byte-identical to full-master's
(master/build.sh; the shared source's Tube changes, IF _TPART blocks, header
tags and two entry labels, assemble to nothing there).

**Every disc incremental, on the parasite** (p-disc.asm, p-rast.asm): each
buffer keeps what it shows of each disc row and a frame sends only what
changed. The disc layer (the planet or the sun in front): the row's span per
buffer; with surface detail (beach ball, craters) the row's n (twice
its boundary count plus its left colour: R_NDN rotated left, a nibble per
buffer, read and written through a 7-byte table each, no shifts) and first
two boundaries in the disc heap. One loop over the band's rows (ps_rows, as
the Master port's r_dbm): an unchanged row costs a few compares (dirty, n,
span, boundaries; 60-95 cycles); a changed row with the same n goes as the
strips its edges moved through (ps_strips: straight-line for 0, 1 or 2
boundaries, each strip cut short where a neighbour's new place has passed
into it, as the Master port's raster_strips.asm, so that the strips are
exactly the changed pixels in any order), any other (a count or colour
that changed) segment by segment, after the old span less the new in black
where the new does not hold it. The second disc (the sun round the
planet, f_disc2): its spans per buffer in the heap, only the change against
them and against what this frame wrote over it. One heap (1,374 bytes in S's
state) partitioned by size: the surface's arrays from its start, the second
disc's from its end, each window sliding, growing by half again (16 rows at
least) into the room between, shrinking back when its capacity is over
2n + 32; only when both cannot fit are both dropped and the heap partitioned
again, and a body that cannot fit alone is drawn whole that frame.

| Fallback counts | drops | frames drawn whole |
|---|---|---|
| run1 0-16000, Master and Model B hosts (the gate) | 0 | 0 |
| the 13 bench scenes (tube/tools/tscenes.sh), both hosts | 0 | 0 |
| a test build with HEAPN 900 bytes smaller: run1 0-6000 | 3,065 | 3,065 (pixels: 0 mismatched; tdrows.mjs: 0 wrong) |
| the same: sunswap | 243 | 243 (pixels as the full heap's) |

The bench scenes (tscenes.mjs: bench.sh's posed planets and msunnear.mjs's
sunrises, the stars, seeds and light posed the same on both builds) compare
the Tube's frames with the Master port's: identical in every scene but for
star pixels in 2-4 frames of six planet scenes and the lens flare in two
frames each of sunnear, sungrow and sunswap (below).

**The lens flare's probes on the parasite** (p-probe.asm): R_FLARE reads
nine pixels of the back buffer; the parasite has no screen, so after the
discs R_FLARE runs once in arming mode (the places), each pixel starts as the
discs left it, or the sights' colour where an arm of the sights drawn in this
buffer is not covered by anything written this frame (f_wcov, as f_sight2
asks), and the polygons' rows and dots drawn before the flare update it.
Identical over run1; the bench scenes' differences are where this model and
the screen part: a pixel under a line drawn before the flare (sunnear
416-417: the station's), and a sights pixel inside a row's written extent
that the row's writes went round (sungrow and sunswap 339-340). The flare
then differs by one level for those frames.

**EDGES** is resident (HLOIN2 calls it in space mode); SUN's part 3, which
runs only on the screens drawn directly, is overlay D's (overlay loads over
run1 0-16000 unchanged: 21 D, 21 S, 13 S's state).

**Room** (bytes free; 28e7e44 / now):

| Area | 28e7e44 | now |
|---|---|---|
| Resident, to the overlay region | 16 | 10 |
| Overlay S, to the ring | 1,354 (state 2,148) | 128 (state 3,328, the heap's 1,374 in it) |
| Overlay D, to the ring | 5,757 | 6,928 |
| High area | 6 | 6 |
| Page &FF | 9 | 9 |
| Frame layer's inputs (p-ws.asm) | 0 | 76 |
| &0CCF-&0D07 | 25 | 57 |
| Master host: main code to &3000 | 576 | 570 |
| Master host: overlay storage | 83 of 88 pages | 88 of 88 |

The room came from: the merge (the frame layer's resident part 1,328 bytes
smaller; bank 5's host code 768), SUN part 3 to overlay D (155), the heap's
drop, the surface's cold paths (ps_nd0, ps_whole) and the probes' helpers
to the resident tail, R_POLY's and the kept rows' scratch to p-ws.asm (23).
The surface's rows take, in S: the row loop and its paths 397 bytes and
their tables 14, the strips 248, the segments 107, the heap fit's patching
of the loop 16 more; in the resident tail 54 (its cold paths); none in
p-ws.asm (its scratch is the heap fit's zero page). The Master host's
overlay storage is now full: the next growth of overlay S's code or D needs
a host page (main RAM &2E00-&2FFF is free: 570 bytes to &3000) or D
smaller. Overlay S's 128 free came from the lens flare's screen addressing
(82 bytes: on the parasite the host ORs its spans, C_ORSPAN), the glyph
tables the host keeps (f_gy, f_nib: 17), R_INIT done through R_RESETBUF,
R_WL no longer cleared (every reader tests R_WR first) and prep's unused
extent.

**Speed** (it/s, capped: flight 1000-1400 / docking 3420-3550 / 0-3550 /
beach 300-403 / beach 5355-5457):

| Build | Master host (4 MHz) | Model B host (3 MHz) |
|---|---|---|
| 28e7e44 | 18.66 / 10.68 / 18.99 / 9.21 / 9.26 | 14.09 / 8.82 / 15.86 / 7.28 / 7.07 |
| the merge alone (not committed) | 18.71 / 10.68 / 19.04 / 9.24 / 9.28 | 14.13 / 8.88 / 15.91 / 7.29 / 7.10 |
| now | 21.30 / 10.68 / 20.26 / 10.32 / 10.19 | 16.64 / 8.88 / 17.30 / 8.18 / 7.80 |

Against the merge alone: flight +13.3% (Master host) and +16.7% (Model B),
0-3550 +6.1% and +8.2%, the beach +10.6% / +8.1% and +11.2% / +8.0%;
docking (no planet) the same. The parasite's cycles an iteration
(tube/tools/dprof.mjs, Master host; flight 1000-1400 / beach 5355-5457),
the merge alone repainting every two-colour row whole:

| | the merge alone | now |
|---|---|---|
| the strips (ps_strips) | - | 11,726 / 28,768 |
| the rows' bookkeeping (the loop, each row's state) | 44,457 / 66,064 | 23,177 / 46,907 |
| the segments | 17,759 / 36,086 | 4,879 / 11,540 |
| the spans' encoding and sends | 33,969 / 89,280 | 25,091 / 75,443 |
| the ring, the flip's wait | 10,875 / 43,186 | 15,264 / 38,708 |
| the iteration | 213,779 / 430,923 | 188,731 / 398,855 |

A changed row's strips cost about 240 cycles before their spans, each
strip cut short where a neighbour's new place has passed into it (as the
Master port's raster_strips.asm), so that none falls back to segments
(ps_strips: 10,590 / 32,447 cycles an iteration in flight / beach
5355-5457); an unchanged row 60-95. A row whose count or colour changed (a
boundary in or out at an end: 23.6 rows a frame in flight) is sent segment
by segment: the Master port's virtual boundaries for it, its strip
encoder's core assembled on the parasite, measured 0.5-2.4% slower there,
a strip costing the parasite a span as a segment does. The host, idler than
the parasite, takes the spans; the parasite now waits for the ring at times
in flight (rpg: 6,206 cycles an iteration). Not done: the heap's arrays
read through absolute operands patched each frame instead of (p),Y (a
cycle a read, about 800 an iteration in flight, for some 60 bytes of
patching that S does not have). Tried and not kept: exact tracking of the
sights' pixels through every span (2% slower in flight, and no closer to
the Master port's flare: its disc writes differ from the parasite's).

**The disc rows checked one by one** (tube/tools/tdrows.mjs): a replay
that, at each frame's disc layer, works out what every row of the band must
show from the frame's inputs and the buffer's last frame, and checks the
spans sent against it (a pixel of the new span, the old span or the dirty
extent ending wrong, or a write outside them). Run1's 300-403, 1000-1400
and 5355-5457, both hosts: 604 frames, 86,275 band rows, 0 wrong, 0 stray
writes, 0 unverified; a deliberate fault (one strip's colour) gives 1,907
wrong rows in 300-403.
`TUBEMHZ=4 node tube/tools/tdrows.mjs --log scratch/curious/run1/inputs.jsonl
--cand tube/build/elite-tube.ssd --csyms tube/build/psyms.txt --windows
300-403,1000-1400,5355-5457`; the profiles: `TUBEMHZ=4 node
tube/tools/dprof.mjs` (the same options, `--out X.json`), compared with
`node tube/tools/dprofcmp.mjs A.json B.json --window 1000-1400 [--field
cx|lab|calls]`.

**Gates** (scratch/g6n, both hosts): Master port byte-identical; lockstep
16002 clean, TUBEINT 602 clean; storage 88 pages, 0 differ; pixels 14606
matched, 0 mismatched (the dashboard's 51 "mismatched" are fbcmp's
alignment over the reference's 7 sampling gaps: per iteration, 14474 of
14474 last frames equal, frames and dashboard); tsavetest, tcrash, tstation
ok.

## Text to the hosts: the recursive tokens (branch `tubeplanets`, 2026-10-27, second pass)

**Measured first** (tube/tools/ttext.mjs: per screen, the bytes through
register 1 and the text's share, the draw time from TT66 to the next key
poll and to the host's drain, the host's idle time; per flight window, bytes
an iteration).

Text on the parasite at 4129fd4:
* resident (so in space mode): QQ18, the recursive tokens, 960 bytes; QQ18IX
  20; ex's scan 49; QQ16 (two-letter tokens, 70), PFONTW (96: CHPR's W, which
  the lockstep compares), TT27 and the printers (needed for the generated
  text: system names, the commander, numbers); the text map F_TM/F_ST, 1,536;
* overlay D (direct mode only): TKN1 (the extended tokens), RUPLA, RUGAL,
  RUTOK and DETOK's code, about 3.9K. No font: the hosts draw the glyphs.

Text bandwidth (run1, Master host): in flight 0 bytes an iteration in
1000-1400 and 2.5 of 564 over 0-3550 (C_GLYPH cells, only when a cell
changes). On the docked screens the text is 90-97% of the bytes (C_CHAR, 9
bytes a character): status 1.6K, market and buy 0.8-2.0K, equipment 3.0K, data
on a system 2.6-2.8K, the long-range chart 0.15K. But the host is busy 97-99%
of each screen's draw (idle 1-5 ms of 100-300 ms but for the data screen's
justification), drawing, so the transfer is not what limits those screens:
reading a C_CHAR is about 135 host cycles (nine polled reads), against
CHPR's drawing of the glyph and the screen's clear.

**Why not "draw token N" commands.** What the original's printing changes
and the game later reads is a function of the characters themselves: XC and
YC, QQ17's case bits, the DTW flags, and BUF, the justified line buffer of
the extended tokens (90 bytes in WP, compared by the lockstep). In space mode
the text map (the parasite's, as the host keeps no screen state) needs every
character too. So the parasite must have the characters whatever the host
draws, and tables of lengths and case effects would not cover BUF's
contents. The design is the overlays': the host stores the data, the
parasite fetches it.

**The design** (one commit):
* QQ18 is the hosts' (elite-data.asm's block tagged "Tube: host"; streams.py
  writes build/elite-data-host.asm, tube/build.sh assembles it alone into
  build/HQQ18.bin and writes where each token starts, build/htokix.asm).
  Master host: HAZEL &DA00-&DEE9 (the overlays' storage there 21 pages to 16;
  80 of 88 slots used); Model B host: bank F from &A9B9 (to &AEA2). 1,258
  bytes on each host, plus 22 bytes of code in h4body.
* C_TOKEN n through register 4: the host's IRQ (h4body) sends token n's bytes
  as stored, its null included. Data only: the host expands nothing and
  needs no game state (so it is "storage", as C_OVLGET).
* ex (elite-source.asm, IF _TUBE): fetches the token into TBUF at tbp and
  runs the original loop at TT50 on it with V(1 0) = TBUF, Y = its offset;
  a token printing a token fetches above it, tbp goes back after the loop.
  TT27, the control codes, case flags, DTW, BUF, XC and YC are the original
  code's, run on the same characters, so the game state is the same by
  construction. TBUF is 35 bytes: the deepest chain (token 126, through the
  control codes 5 and 0), which tube/build.sh checks against the table.
  C and V reach TT50's first TT27 as before; ex returns A = 0, Z set; X is the
  last TT27's; V and Y are pointers (excluded from the lockstep as before).

**Freed**: the resident run ends at &B962 (was &BD40): 990 bytes. In space
mode the free room is 157 (to &BA00) + 1,210 (overlay S to the ring) = 1,367
bytes, against 377. The bandwidth through register 1 is unchanged
(2,089,958 bytes over 0-3700 against 2,089,958); the fetches add 2,942 bytes
through register 4 over 0-3700 (64-289 a docked screen, 15-22 a launch or
jump).

**Speed** (it/s, capped: flight / docking / 0-3550 / beach / beach): Master
host 18.82 / 10.64 / 19.10 / 9.28 / 9.35 (4129fd4: 18.82 / 10.64 / 19.09 /
9.30 / 9.37); Model B host 14.10 / 8.79 / 15.93 / 7.33 / 7.19 (14.10 / 8.79 /
15.94 / 7.34 / 7.19). The 13 docked screens of run1 0-3700, to the drain:
Master 2,430 to 2,475 ms (+1.9%), Model B 3,201 to 3,280 ms (+2.5%): the
fetches' IRQs take host time, which those screens are short of.

**Gates** (scratch/gt1, both hosts): Master port byte-identical; lockstep
16002 clean, TUBEINT 602 clean; storage 80 pages, 0 differ; pixels 14607
and dashboard 3529 matched, 0 mismatched; tsavetest, tcrash, tstation ok;
tforce 0 mismatched, overlay loads equal to 4129fd4's; ttear 0 on both;
test_raster seed 1 ok.

**Not enough for the disc rule.** S_SUN (1,103 bytes on the Master port)
with R_DISC2 (799 bytes of code, and per buffer the second disc's spans,
2 x 192 x 2 bytes) needs about 1.8K with a compact span store, 2.7K with the
Master's; changed-rows-only surface redraw needs about 1.5K. 1,367 bytes are
free: about 0.4K short of the first (1.3K with the Master's spans) and 1.9K
short of both. The next sources, by speed cost, were not taken:
1. the ring 7 pages to 4 (&F100 to &F400): 768 bytes. Measured (scratch/ring4,
   on a691f91): Master host 18.66 / 10.63 / 19.00 / 9.24 / 9.35 (flight -0.9%,
   0-3550 -0.5%), Model B 14.10 / 8.79 / 15.91 / 7.30 / 7.14 (beach -0.4% and
   -0.7%). With it, 2,135 bytes: enough for S_SUN and R_DISC2 with a compact
   span store, not also for the per-row surface state;
2. F_ST (the text map's shown state, 4 bits a cell) packed two cells a byte:
   384 bytes; the text steps' cell reads and writes get a shift (estimated
   well under 1%: only rows holding text are walked);
3. K mode given up: 750 bytes, docking 16% slower;
4. the idle buffer's state paged to the host each frame: 10-20% (estimated).
Moving the extended tokens (TKN1, RUPLA, RUGAL, RUTOK: 3.9K of overlay D) to
the hosts frees nothing in space mode; it would shorten D's loads (9.3K) by
about 40%, but the Master host has no room left below &3000 or in HAZEL.

## Planets on the parasite, paging removed, the map tidied (branch `tubeplanets`, 2026-10-27)

From `dumbhost` 9fe84cb. The Master port's planet work (planetfold 96c66d4 ..
ce80ced: one circle engine for the beach ball and craters; the original's
planet maths as `Area: none`) is in master/src here,
so the in-tree Master port (the pixel oracle) and the parasite share it.

| commit | what |
|---|---|
| 89b34af | The engine and styles in overlay S; the meridian and crater tails, p_kind and SOS1's prefetch, overlays 4 and 5 gone. P4's change drawing (R_BX, pob, pdo) out: S needed the room. The in-tree Master port's bank 7 window needed 2K: 36 "Tube: ovl D" cold blocks are `Area: bank 4` there (bankcheck holds). Its pixels equal planetfold's over run1 (14603 frames, 0 mismatched); fbref, dashref and master-ref regenerated from it. |
| 341d6d3 | Pokes take SYM+n. |
| 956051b | The parasite's map tidied (page &0D packed, ZPSAVE above overlay D, CODE% &1400, the ring back to 4 pages); tube/tools/pmap.py writes the map as JSON. |
| 595e622 | EDGES, BLINE and getzp (run only on the direct screens) into overlay D: the overlay region starts at &BD00, S has 194 bytes free with the 4-page ring. ttear.mjs fixed (below). test_raster runs again, with the circle engine's tests. |

| (this) | The Master's design change mirrored (planetsun 6957750): one colour scheme (crater planets blue with green craters). The ring has 7 pages (&F100). The in-tree Master port has the same; against planetsun 6957750 its run1 pixels differ in 67 iterations, S_SUN's, as before; fbref, dashref and master-ref regenerated. |

**Speed** (it/s, capped: flight / docking / 0-3550 / beach / beach):

| | Master host, 4 MHz | Model B host, 3 MHz |
|---|---|---|
| 9fe84cb | 21.88 / 10.58 / 20.58 / 8.92 / 9.07 | 18.11 / 8.79 / 18.13 / 7.04 / 6.88 |
| 89b34af | 18.66 / 10.63 / 18.92 / 8.97 / 8.77 | 14.10 / 8.68 / 15.82 / 7.02 / 6.65 |
| 956051b | 18.66 / 10.63 / 19.01 / 9.23 / 9.33 | 14.11 / 8.80 / 15.91 / 7.28 / 7.11 |
| 595e622 | 18.66 / 10.65 / 19.00 / 9.22 / 9.31 | 14.10 / 8.79 / 15.91 / 7.28 / 7.11 |
| now (7-page ring) | 18.82 / 10.64 / 19.09 / 9.30 / 9.37 | 14.10 / 8.79 / 15.94 / 7.34 / 7.19 |

The flight window's planet is now a crater planet with the spherical caps,
which cost about as much as on the Master port (its crater windows fell
from 13-14.5 to 8.5-9.5 it/s there); about 2% of flight is the ring's 4
pages (11 before). The ring's size matters in the beach windows: 3 pages
are 3-6% slower there than 4.

**Pixels.** Against the old reference, only crater-planet frames differ
(the caps and the desert scheme, 6260 frames, and 587 where only the
disc's colour changed), plus 9 frames whose hidden back buffer still holds
one; beach-ball frames are identical. Against planetsun's Master (4b37359),
64 iterations of run1 differ: the sun near the planet
(S_SUN) and its flare, not ported (below).

**ttear.** The Model B count (6,722 at 9fe84cb, 15,705 at 956051b) was the
tool's: it took the 6845's running address as the line on show, and in
the right border of frame A's last character row that address runs past
buffer 0's end into buffer 1's range, so back-buffer writes there counted
as tearing (GFRONT showed the other buffer at every one). ttear.mjs now
counts only while the 6845 displays (both enables) and by the line's start
address: 0 on both hosts at 9fe84cb and now. With h_buf's wait for the
flip removed (a deliberate tear) it reports 153 (Master) and 446 (Model B)
in iterations 1-400.

**The disc rule.** The planet's disc layer is incremental (a one-colour
row is drawn only where it changed; a two-colour row is drawn whole when
drawn, and the surface's circles move every frame with the planet's spin
and our movement, so those rows change every frame). Not done:
* the second disc (sun and planet both on screen) is still drawn whole
  each frame (f_disc2), and the sun near the planet (S_SUN) is absent:
  planetsun's R_DISC2 and S_SUN need about 1.8K in space mode (S_SUN 1.1K,
  R_DISC2's code, its per-buffer spans or a compact variant), and the
  parasite has 194 bytes;
* only redrawing surface rows whose boundaries changed
  needs per-row boundary state (up to four boundaries, two buffers: about
  1.5K). A test of the circles' records (no per-row state) was tried: the
  records change every frame (sub-pixel drift), so it saved nothing and
  was taken out.
Room in space mode is the parasite's resident image plus overlay S plus
the ring; moving space-only code between them changes nothing, and the
code run only on the direct screens is now in overlay D. Ways to make
1.5-2K: give up K mode (750 bytes, docking 16% slower), page the idle
buffer's state to the host each frame (est. 10-20% slower), or shrink
shared data (the text map's 1.5K, the face tables' 3.3K) by redesign.

**Gates** (scratch/g4, and scratch/g6 for the design change, both hosts): lockstep 16002 clean, TUBEINT 602
clean, pixels and dashboard 0 mismatched, tsavetest, tcrash, tstation,
tstore ok, tforce 0 mismatched with base overlay loads, ttear 0. test_raster seeds 1: every test ok.

## STA runs, OVLD, 25 fps cap, 4-boundary state (branch `dumbhost`, 2026-10-24, fourth pass)

This pass continues from c841656. Every commit was gated on both hosts with
tube/tools/tgate.sh: Master port byte-identical, lockstep, pixels, dashboard,
tsavetest and tcrash. Later commits add tstation and a TUBEINT=1 lockstep.

**Commits:**

| Commit | What |
|---|---|
| cb5953b | Master host: overlay storage is page by page through a table (build/hstore.asm), in main RAM, bank 5, bank 6, ANDY and HAZEL. HAZEL moves to main RAM around each disc command, as the Master port's DOSCLI does. S's image is stored without its state pages; the parasite's ovl_sinit rebuilds them. |
| 77dd7fa | Master host: full `STA abs` runs, 192 lines × 64 + RTS, made at the host's start. The code that enters them is in HAZEL, placed by "Area: hazel" tags and streams.py passes. The erases go through them too. Measured slower: 24.68 / 9.65 against 25.22 / 10.02. |
| 0009281 | Each line's run at the start of its own page (the coordinator's layout). Entry and plant are r_j offsets with no sums. The bank is paged once per row. S's state goes in the run pages' spare bytes. Back to 25.26 / 10.02. |
| da712b2, 8607399, 9369154, b187e5b | OVLD-PLAN groups 1-4: 20 game blocks by "Tube: ovl D" tags, p_oscli and G_HANG0..G_HANGAR by "ovl D" passes. OVL_START goes from &C800 to &C300 and overlay S has 1,582 bytes free. Targeted forced-input checks (tforce.sh): f8 and f5 in flight, the chart up when the countdown ends, a mis-jump, the debrief, the mission-2 brief, H while docked. All pixel-identical to the Master port on both hosts, with no extra D or S loads. Separately, the Master host hung when storage reached HAZEL's last page, &DF00, which holds the MOS's and DFS's lasting bytes; storage now stops at &DEFF. |
| b74e5f0 | Span core trim: no empty-run test; right edge before the unplant; plant via RZ_PP's low byte; fewer per-row patches. Fixed cost per span is 47 cycles against the old row runs' 50, and stores are 4 cycles a byte, not 5. |
| e2a8818 | 25 fps cap on both hosts, as the Master port's (GVLAST, and hb_vl on the Model B). No 1-field frames. |
| f963b3b | The full 4-boundary incremental two-colour state (R_BX2b/R_BX3b, a nibble encoding for n = 4). On the Model B host, S's state moves to bank F; it had overrun bank D. |
| 25daa58 | stationfix (cherry-picked): F_PLANET keeps the planet's z high byte; tstation.mjs added to the gate. |
| 30c3a8f, 8b25dc9 | hangfix merged: the loader keeps ITU and refuses to boot without a co-processor; harness TUBEINT=1. |
| 192eee2 | Host code never writes ACCCON whole. LOIN cleared ITU; h_ovlget's save and restore could undo the IRQ's D. tgate.sh adds a TUBEINT=1 lockstep. |

**Speed (it/s: flight / docking / 0-3550 / beach / beach):**

| Build | Master host, 4 MHz | Model B host, 3 MHz |
|---|---|---|
| c841656 (start of this pass) | 25.22 / 10.02 / 24.17 / 8.47 / 8.66 | 19.19 / 8.03 / 19.24 / 6.86 / 6.76 |
| b187e5b, STA runs (trimmed) + OVLD, no cap | 25.52 / 10.20 / 24.33 / 8.60 / 8.75 | 19.19 / 8.03 / 19.23 / 6.84 / 6.73 |
| e2a8818, 25 fps cap (**the new baseline**) | 20.83 / 9.92 / 19.89 / 8.60 / 8.75 | 17.14 / 7.88 / 17.28 / 6.84 / 6.73 |
| 192eee2, + 4-boundary state, fixes (HEAD) | 20.83 / 9.92 / 19.86 / 8.49 / 8.59 | 17.14 / 7.89 / 17.26 / 6.75 / 6.61 |

The cap holds a frame for at least two fields. In flight the parasite then
waits on a full register 1 while the host holds the flip: pwait shows
r1full.hostflip at 18.9% of wall time, against 1.0% without the cap. The
parasite's game work is the same 50.4M cycles over the window.
- C_BUF goes out at F_FRAME's start, after the game code, so only the
  drawing waits, as on the Master port.
- Frames that need slightly more than two fields now take three:
  Master flip intervals over 0-3550 are 2330 × 2 fields, 572 × 3, 291 × 4
  and so on.

The 4-boundary state costs the beach windows 1.3-1.8%. S's state is now 15
pages, and both windows end in a hyperspace jump, where it goes to the host
and back. tbshare.mjs over the beach windows: 2.9% and 4.8% of rows have
3 boundaries, and none has 4.

**Host idle (Master host, 4 MHz, capped, pwait):**
- flight: busy 41.2%, idle 31.1%, waiting for vsync 27.7%;
- docking: busy 78.4%, idle 18.4%, waiting for vsync 3.2%.

**Parasite (HEAD):**
- resident run to &C2FE;
- OVL_START &C300;
- overlay S has 814 bytes free (its state 3,666 bytes; the meridian tail
  2,770);
- overlay D is 9,117 bytes, with 4,451 free;
- the high area has 6 bytes free and the page at &FF00 has 9.

**Pixels.** 51 frames in iterations 13973-14037 differ from fbref. This
is the stationfix window: the Master port has the same bug until the
planetz branch regenerates the references. Outside the window there are
0 mismatches on both hosts.

**Not done:**
- **BREAK recovery.** tube/tools/tbreak.mjs (new) presses BREAK or
  SHIFT+BREAK in flight.
  - On the Model B host, SHIFT+BREAK reboots the disc and the game runs
    again.
  - On the Master host, both the Tube build and the Master port end in a
    garbled screen with the host in a ROM, and no reboot, under jsbeeb.
  - A BREAK intercept (&0287) that puts DFS's and the MOS's HAZEL bytes
    back was called twice per BREAK but changed nothing visible, so it is
    not committed.
  - What the Master needs, and what the original 6502SP Elite does on a
    BREAK, is still to be found.
- **The ship edge lists.** Dropped on the user's direction. A trial on
  the Tube (an empty EDGE macro, as nothing on the parasite reads them)
  lowered OVL_START to &B900, freeing 2,596 bytes. It was reverted and not
  gated.
- **The text-stall question.** Parked.

## One-pass polygons, no client OS, planet-kind tails (branch `dumbhost`, 2026-10-23, third pass)

This pass starts from 9a3b541. It did four things:
- made every polygon one-pass, exactly as the two-phase path;
- moved the fast I/O to register 4;
- replaced the Tube client OS with the game's own runtime, following
  `~/elite-tubeproto/tube/proto/CLIENTOS-REPORT.md` (C1-C5, P1-P4);
- drew a beach ball's two-colour rows as changes.

The hosts still only draw, do the I/O and store the overlays. The one
approved exception is that the host keeps the star records.

**Commits** (on `dumbhost`, not pushed). Each one was gated on both hosts as it was made.

| Commit | What |
|---|---|
| a06a951 | The host keeps the star records; no round trip (C_STARGET retired). |
| bce3070 | Parasite space: TT151, TT163 and TT16 to overlay D; the quarter squares after the log tables; the overlay region a page lower. |
| b4a94a0 | Tools: test_onepass.py --tube (a differential py65 test of the parasite's R_POLY); tpolycap.mjs. |
| fe18a8f | Every polygon in one pass, exactly as the two-phase path (p-onepass.asm, p-onepass2.asm). |
| d24378b | The fast I/O requests go through register 4, answered at once by a host IRQ (both hosts). |
| 7e6dcca | C_DSPANS sends one colour byte per span (the row's). |
| de334c9 | One-pass: an 8-bit polygon's orientation from its edges' x ranges first. |
| 0640b14 | Sound and the vsync wait go through register 4 too. |
| a1d2958 | Parasite space: R_POLY's set-up into overlay S, the flare's tables resident, p-io's sends through ptx. |
| b95ef52 | One-colour rows of two-colour frames drawn as changes (R_BST). |
| d33c71b | tgate.sh measures speed at the target clocks: a 4 MHz parasite on the Master host, 3 MHz on the Model B. |
| 408fdb5 | **C1**: C_DISC. The host's MOS runs a disc command as the host's own I/O: OSCLI from the host, commbuf through HDBUF=&3F00 (savosc/lodosc name FFFF3F00), and a disc error comes back as data that p_oscli passes to NEWBRK. The client OS takes no part. |
| 7978343 | **C2**: the boot takes the parasite over. p_boot (staged above overlay D, appended to PCODE) copies in the high code, and the page at &FF00 with the vectors (NMI an RTI, RESET p_start, IRQ/BRK the crash reporter p_crash). p_swap, h_swap, C_SWAP and HSW (1,776 bytes on each host) are gone. hstart clears &027A. tcrash.mjs checks that a deliberate BRK reaches p_crash. |
| 4d03ba1 | **C3**: QSL at &0200-&03FF. gfx-flare6, p-flt and F_DSX/F_DSY in the &FF00 page. OVL_START &CE00 -> &CB00. |
| 49b3a6f | **C5**: the Model B's hbswap leaves &0400-&06FF alone after the boot. The Master's &0400-&06FF is declared free host RAM (HLOW). C4 (setzp/getzp as no-ops) was not done: it is optional and would save 49 run bytes, which gains no page. |
| a6651d5, fc03c9f | P1 as first done (the crater code split into new files), then reverted on the user's direction: code is placed by tags in place plus passes, never by moving it into new files. |
| 01cef6d | Overlay D is chosen by `\       Tube: ovl D` header tags (127 blocks) instead of the hand-made list tube/src/ovl-d.txt. Every output is byte-identical. |
| 2b2da4b | **P1+P2**: overlay S becomes a common part plus a page-aligned kind tail. The meridian tail is gfx-merid.asm. The crater tail is a streams.py pass over gfx-frame.asm, whose crater blocks carry `\       Area: ovl S crater` tag lines. F_NCV/F_NPT are resident bytes. p_kind (in G_PLANET) picks the tail by TYPE. The host stores the crater tail after overlay D's image. OVL_START -> &C800. |
| 0a53ee1 | **P3**: SOS1 prefetches the tail for the new planet's kind. tkind.mjs counts the fetches and checks them against the host's image (--flip tests the fetch in flight). |
| 150a7b4 | **P4**: a beach ball's two-colour rows drawn as changes. R_BST's nibble becomes 8 + 4p + n, the boundary x are kept in R_BXib (768 bytes of S's state), pob gives the old row's segments and pdo paints the new segments less the old same-coloured ones. |

**Gates, at every commit, both hosts** (`sh tube/tools/tgate.sh`, the last
scratch/g-pk4):
- the Master port byte-identical to 87cf524;
- lockstep `REPLAY CLEAN`, 16,002 iterations, 0 findings;
- pixels: 14,610 matched, 4 sampling gaps, 0 mismatched;
- dashboard: 3,528 matched, 0 mismatched;
- tsavetest exit 0, with E.TESTA byte-identical and the catalogue entry's name and attributes identical;
- from C2 on, tcrash (a BRK reaches p_crash).

Extra checks:
- the planet tails against the pre-tail build over run1 16,000-40,000: 22,617 frames and 7,048 dashboard frames matched, 0 mismatched;
- tkind --flip in both directions: the fetched tail is identical to the host's image;
- test_onepass --tube: 300 polygons identical.

**Speed (it/s; flight 1000-1400 / docking 3420-3550 / 0-3550 / beach 300-403 / beach 5355-5457):**

| Build | Master host | Model B host |
|---|---|---|
| 9a3b541, 3 MHz parasite (the baseline) | 18.02 / 8.65 / 18.70 / 7.04 / 6.92 | 14.78 / 7.60 / 16.42 / 6.23 / 6.01 |
| 150a7b4, 3 MHz parasite | 21.41 / 9.25 / 20.88 / 6.95 / 6.90 | 19.19 / 8.03 / 19.24 / 6.86 / 6.76 |
| a1d2958, target clocks (Master 4 MHz, Model B 3 MHz) | 22.40 / 10.03 / 22.87 / 8.19 / 8.16 | 17.16 / 8.05 / 18.20 / 6.63 / 6.44 |
| b95ef52 (R_BST), target clocks | 25.41 / 10.02 / 24.19 / 8.30 / 8.16 | 19.43 / 8.03 / 19.31 / 6.75 / 6.44 |
| C1-C5, P1-P3, target clocks | 25.36 / 10.02 / 24.19 / 8.31 / 8.18 | 19.37 / 8.03 / 19.30 / 6.76 / 6.45 |
| **150a7b4 (P4), target clocks** | **25.22 / 10.02 / 24.17 / 8.47 / 8.66** | **19.19 / 8.03 / 19.24 / 6.86 / 6.76** |

Against 9a3b541 at the same 3 MHz parasite:
- Master: flight +18.8%, docking +6.9%, 0-3550 +11.7%, beach -1.3% and -0.3%;
- Model B: flight +29.8%, docking +5.7%, 0-3550 +17.2%, beach +10.1% and +12.5%.

The client-OS work (C1-C5) changes no frame. It saves about 100 ms per
disc command (no two 1,776-byte swaps; this figure is counted, not
measured) and about 50 ms at boot.

P4 trades a little flight for the beach balls:
- with the change path on for craters too, flight lost about 1%, so craters keep the whole repaint;
- even so, the per-row bookkeeping costs flight 0.6% (Master) and 0.9% (Model B).

**Host idle** (thprof, Master host, 4 MHz parasite, 150a7b4; share of
host cycles in hloop):
- flight 36.4%;
- docking 17.5%;
- beach 300-403 40.7%.

The parasite waits as follows:
- In flight it waits 28K of its 119K cycles per iteration, mostly in
  x4_csh and ptx (the frame's end and the command FIFO). The polls inside
  the disc layer are 4.6% of its instructions (tpprof). Flight is
  parasite-bound, so the host-side items below would not help it.
- In docking it waits 190K of 299K cycles, mostly for the polygon rows
  (pem_send) and the command FIFO.
- In the beach windows it waits on register 4 (prx, 62K) and register 1.

**Parasite free bytes** (150a7b4):

| Region | Free |
|---|---|
| Resident run (&1500-&C751) | 174 bytes to OVL_START &C800 |
| Overlay S, common part + meridian tail | 302 bytes to &F800 (common &C800-&EBFF; meridian tail 2,770 bytes; the crater tail is 982 bytes, so a crater system leaves 1,788 more unused) |
| Overlay D | 4,365 bytes to &F800 (D is 7,923 bytes) |
| High area &F800-&FEEF | 6 bytes |
| Page &FF00 | 9 bytes (p_crash, gfx-flare6, p-flt, F_DSX/F_DSY, the vectors) |
| Pages 2-3 | 0 (QSL) |

Overall, OVL_START went &CE00 -> &C800 (6 pages): 3 from the client OS's
holes and 3 from the crater tail.

**Remaining buffers and why:**
- *Parasite, overlay S's state* (2,898 bytes, saved to the host when S
  goes out in space mode): each buffer's disc spans and dirty extents
  (R_DISCLb/R_DISCRb, R_DIRTYLb/R_DIRTYRb), R_BST, R_BXib, R_WL/R_WR. The
  host keeps no per-buffer state, so the parasite must know what each
  buffer holds to draw only changes.
- *Parasite workspace &0E00-&14F6* (p-ws.asm): the disc layer's inputs
  (R_NDISCL/R, R_NDN, R_NDP, R_NDX0-3), the polygon vertices, the stars,
  the text map's row counts. These are the frame layer's per-frame inputs.
  R_NDX2/R_NDX3 double as the one-pass generator's variables and the disc
  error block.
- *Parasite resident frame-layer buffers*: F_HW/F_HW2, F_DL (with
  gfx-finit inside it), F_TM/F_ST (the text map and what each buffer
  shows), and the crater's recorded points (169 bytes). The points stay
  resident so that a mid-frame overlay D call cannot lose them.
- *Host*:
  - the star records (approved);
  - f_enter's F_HW/F_HW2 and F_DSX/F_DSY (bank 6 / bank F);
  - HDBUF/HDSTR/HDERR (&3E00-&3FFF), used only during a disc command;
  - the overlays' images (D plus the crater tail in bank 4 / bank S; S
    and its state in bank 7 / bank D), stored and never run.

**Tried and not adopted this pass:**
- the host ring, versions 1-3: 10.5, 15.8 and 16.7 it/s against 20.41;
- the compact C_DSPANS encoding: 17.24 / 14.69 against 20.41 / 17.16;
- disc rows made on the fly: -3.5%;
- P4's change path for craters: flight -1%;
- a narrow-row threshold and an unchanged-row shortcut for P4: no gain.

The Model B 512-byte parasite FIFO is parked: a hang at iteration 19
with overlay D in during T_POLY, unresolved. The patches are in
scratch/ring-attempt/.

**Not done, and why:**
- *The host's per-span overhead.* r_dspin and phase B's row read are
  already one polling read per byte plus the span core. Flight is
  parasite-bound, so only docking (17.5% host idle, the parasite waiting
  on pem_send) could gain, and only by the part of the host's work that
  is overhead rather than stores.
- *Full STA abs runs.* The earlier evaluation ("Evaluation: full STA abs
  screen runs") stands: 37.6K per set, about 2% at docking and nothing in
  flight. On the Master host, banks 4 and 7 now also hold the overlays'
  images (D plus the crater tail, 35 pages; S plus its state, 59 pages),
  so no bank is free for the runs.

## full-master 87cf524, kept rows on the parasite, streamed spans (branch `dumbhost`, 2026-10-23, second pass)

Everything new in the full Master port (87cf524) is in the Tube build, the
kept solid rows run on the parasite, the polygons' and the disc layer's spans
reach the host as they are made, and the hosts draw them with less overhead.
The hosts still only draw, do the I/O and store the overlays: every change on
the host side is in how a span or a line is drawn, none keeps state.

**Commits** (on `dumbhost`, after 4233af7; not pushed), each gated on both
hosts as it was made:

| Commit | What |
|---|---|
| cfaf5a5 | Merge of full-master 87cf524 (kept rows, the smaller workspace and the low area first, the hangar tables to bank 6, elite-qs.asm, the test_raster seed fix). Master port byte-identical to a fresh build of 87cf524; scratch/master-ref.ssd, scratch/fbref and scratch/dashref regenerated from it (its pixels equal the old reference's: 14,607 frames matched, 0 mismatched). |
| cb4cde4 | Polygon rows streamed: p_emit (tube/src/p-emit.asm) sends each row's span as it is produced; the host's phase B reads it from register 1 as it fills (r_pcbs), with no tables and no dirty extents of its own. The star records' relay buffer moved to R_NDX2 (S's state 386 bytes smaller). The one-pass generator (onepass b2a6182) imported and wired to p_emit, but off (below). |
| c340204 | The disc layer's spans streamed (C_DSPANS without the parasite's row buffer). |
| bda7941 | Kept solid rows on the parasite (p-kept.asm, p-kept2.asm). |
| 160216f | Hosts: C_DSPANS drawn by one loop in the rasteriser's bank (r_dspin: each row set up once; on the Model B host no trampoline per span). |
| 96d146e | Hosts: the line loops keep no dirty extents (nothing on the dumb host read them). |
| f1ed4fb | The star records fetched before C_BUF, not behind its wait for the flip. |
| (this) | TUBE-MAP.md and this report. |

**Gates, at every commit, both hosts** (the last: scratch/g-s6): the Master
port byte-identical to 87cf524; lockstep `REPLAY CLEAN`, 16,002 iterations,
0 findings; pixels 14,610 matched, 4 sampling gaps, 0 mismatched over
iterations 0..16000 (docking 3400-3600 and both beach-ball windows inside);
dashboard 3,528 matched, 0 mismatched; tsavetest exit 0. Model B pixel
checks of single steps were also run by frame key. test_raster was not run:
this branch's file split (gfx-ws.asm, gfx-raster_pset/_polyb/_lineb.asm)
predates this work and its harness does not follow it; the Master port's
rasteriser is byte-identical to 87cf524's, where it passes.

**Speed (it/s, run1 windows, `tube/tools/tspeed.mjs`):**

| | flight 1000-1400 | docking 3420-3550 | 0-3550 | beach 300-403 | beach 5355-5457 |
|---|---:|---:|---:|---:|---:|
| Master host, `tube` (before the dumb host) | 21.14 | 8.17 | 20.70 | 6.43 | 5.06 |
| Master host, 4233af7 | 16.52 | 6.91 | 17.42 | 6.55 | 6.29 |
| merge (cfaf5a5) | 16.49 | 6.92 | 17.42 | 6.55 | 6.29 |
| + polygon rows streamed (cb4cde4) | 16.50 | 7.30 | 17.55 | 6.55 | 6.29 |
| + disc spans streamed (c340204) | 16.93 | 7.31 | 17.79 | 6.59 | 6.33 |
| + kept rows (bda7941) | 16.93 | 8.47 | 18.00 | 6.59 | 6.33 |
| + r_dspin (160216f) | 17.86 | 8.53 | 18.56 | 7.01 | 6.91 |
| + lines without dirty extents (96d146e) | 17.91 | 8.64 | 18.61 | 7.04 | 6.92 |
| + star records before C_BUF (f1ed4fb) | **18.02** | **8.65** | **18.70** | **7.04** | **6.92** |
| Model B host, `tube` | 19.13 | 6.71 | 18.84 | 5.89 | 4.50 |
| Model B host, 4233af7 | 12.61 | 5.95 | 14.53 | 5.35 | 4.97 |
| merge (cfaf5a5) | 12.60 | 5.96 | 14.53 | 5.35 | 4.97 |
| + polygon rows streamed | 12.61 | 6.25 | 14.62 | 5.35 | 4.97 |
| + disc spans streamed | 12.66 | 6.26 | 14.66 | 5.37 | 4.98 |
| + kept rows | 12.65 | 7.32 | 14.84 | 5.37 | 4.98 |
| + r_dspin | 14.17 | 7.49 | 16.02 | 6.17 | 5.98 |
| + lines without dirty extents | 14.18 | 7.59 | 16.05 | 6.18 | 5.98 |
| + star records before C_BUF | **14.78** | **7.60** | **16.42** | **6.23** | **6.01** |

Against 4233af7: Master host flight +9.1%, docking +25.2%, 0-3550 +7.3%,
the beach balls +7.5% and +10.0%; Model B host flight +17.2%, docking +27.7%,
0-3550 +13.0%, the beach balls +16.4% and +20.9%. Docking and the beach
balls are now faster than on `tube` (before the dumb host) on both hosts;
flight is still below it (18.02 against 21.14, 14.78 against 19.13).

**What each piece cost or saved:**
- *The merge*: nothing (±0.03). On the Tube, kept rows were off until
  bda7941 (KMODE stayed 0).
- *Polygon rows streamed*: docking +5.5% (Master host) / +4.9% (Model B):
  the host fills a polygon's rows while the parasite produces the next
  ones, and no longer receives tables first. Flight unchanged: polygons are
  small there.
- *One-pass polygons*: kept out. Wired to p_emit, they measured flight 16.50
  (no change) and docking 7.40 against the streamed two-phase path's 7.30
  (Master host), but they are not exact: for a bow-tie sliver (vertex x
  rounding) the one-pass walk fills both lobes, the two-phase path only the
  lobe of its middle row (2 title-screen frames differed). An exact form has
  to buffer each polygon's first half; with ~600 bytes of overlay S for
  ~1% that space went to the kept rows instead. In the tree under
  OPTUBE = FALSE (gfx-raster_onepass.asm, test_onepass.py,
  ONEPASS-REPORT.md); the Master port has ONEPASS = FALSE.
- *Disc spans streamed* (the one-pass form for disc and beach-ball spans:
  each span leaves as it is made, no row buffer): flight +2.6% on the Master
  host, beach balls +0.6%; the Model B host, the slower, gained little until
  r_dspin.
- *Kept rows*: docking +15.9% (Master host) / +16.9% (Model B); nothing
  elsewhere (K mode only runs near a station).
- *r_dspin*: flight +5.5% / +12.0%, beach balls +6.4%..+9.2% / +14.9%..+20.1%.
- *Lines without dirty extents*: docking +1.3%.
- *Star records before C_BUF*: flight +0.6% / +4.2%.
- *Stars otherwise*: no one-pass form. The parasite cannot know which star
  pixels the host found black, so the records must come from the host; a
  one-way "erase what you plotted" would have the host keep per-buffer
  records, which the rule forbids. The relay stays, only earlier.

**Kept rows on the Tube** (docs/TUBE-MAP.md): as full-master's, but the state
needs no array: a kept row is never a disc row, so its R_DISCL is 255 and
its R_DISCR free; kept = (255, the colour byte v), pending = (0, v). The
Master port reads v from the screen, which here is the host's. A pending
row's settle sends nothing when the span and colour are unchanged, black for
the old pixels outside the new span (after the polygon's stream), and of the
new span only what the row lacks. One deviation, invisible in the pixels:
rows that are disc rows of the buffer are never kept (on the Master port
they can be, and the next frame's band forgets them).

**Parasite free bytes** (were: resident 28, overlay S 248, overlay D 1,922,
high area 188): resident 13 (&D3F3-&D3FF), overlay S 73, overlay D 1,922,
high area 9, the workspace (p-ws.asm) 9. Hosts: Master main RAM 1,273 free
to &3000; Model B bank P &8000-&84AC (4,179 free), main RAM 194.

**Not done, and why:**
- An exact one-pass polygon form (see above): no overlay S left for it.
- More parasite space, if it is wanted next: TT151, TT163 and TT16 (195
  bytes) run only on direct-mode screens and could join overlay D; the
  quarter squares' and the log tables' page alignment leave 84 and 26 bytes
  of padding in the resident run; 243 bytes freed there move the overlay
  region down a page (+256 bytes for overlay S).
- Flight is limited by the parasite (the host idles ~40% of an iteration):
  the game itself plus the disc layer's bookkeeping. Faster flight now needs
  parasite cycles.
- Not run on real hardware.

## The dumb host (branch `dumbhost`, 2026-10-23)

The host now only draws (lines, points, spans, text, the panel), does the I/O
and stores the parasite's overlay images; everything that decides what to
draw is the parasite's (DUMB-HOST-AUDIT.md; maps and protocol in
docs/TUBE-MAP.md). Commits on `dumbhost` (not pushed): 7864497 (phases 1-3:
overlays, the panel on the host, the renderer's bookkeeping on the parasite),
7780c71 (phase 4: requests on register 2, HLOIN and PIXEL on the host),
37e8fc7 (phase 5: the disc layer's spans batched, no x4_ stubs), and phase 6
(the host shrink).

**Moved to the parasite:** the disc layer with its repair (two-colour rows
repainted whole), phase B's row bookkeeping and the dirty extents, the star
records' scheduling, the beach ball's meridian window (with the run's quarter
squares), the lens flare's geometry, the sights, the text map and its diff
against each buffer, the frame's buffer choice and flip. **Moved to the
host:** the panel's drawing, Master's LOINQ, HLOIN3 and PIXEL (the parasite
draws nothing: SCEOR and SCSTA are assembly errors there).

**Overlays:** D (direct-mode cold code, 7,294 bytes) or S (the renderer's
parasite part, 8,968 bytes with 2,323 of state) in &D400-&F7FF. A load is
84-89 ms of host time; 13 loads in run1's iterations 0-4000.

**Host code left:** Master host main RAM &1EDC-&2B8E (1,137 bytes free to
&3000), bank 5 &8000-&8073 and &9000-&BC6A (the row runs, R_SPAN, R_DOT, the
stars, the line code's cold part), ANDY &8000-&88C9 (phase B's fill, the
line loops), bank 6 code &8000-&9BA3; banks 4 and 7 hold the overlay images.
Removed: the disc layer, the repair and the flare (5K of bank 5), phase A
(1.8K of ANDY), the text map, text overlay, sights and their 1.6K of maps
(bank 6), the meridian window (bank 7). Model B host: bank P &8000-&863C
(3,779 free) and &9000-&BF8D, bank F code to &A698; bank D and the end of bank
S hold the overlay images; the old bank D code (disc layer, meridian) is gone.

**Parasite free bytes:** resident 28 (&D3E4-&D3FF), workspace 9, high area 188,
overlay D 1,922, overlay S 248.

**Gates (scratch/g-p7):** the Master port byte-identical to master-ref; lockstep
clean over 16,002 iterations, pixels 0 mismatched over 0..16000 (14,611
frames), the dashboard 0 mismatched, tsavetest passing, on both hosts.

**Speed (it/s), before (branch `tube`) and after:**

| | flight 1000-1400 | docking 3420-3550 | 0-3550 | beach 300-403 | beach 5355-5457 |
|---|---:|---:|---:|---:|---:|
| Master host, before | 21.14 | 8.17 | 20.70 | 6.43 | 5.06 |
| Master host, after | 16.52 | 6.91 | 17.42 | 6.55 | 6.29 |
| Model B host, before | 19.13 | 6.71 | 18.84 | 5.89 | 4.50 |
| Model B host, after | 12.61 | 5.95 | 14.53 | 5.35 | 4.97 |

Slower, except at the beach balls on both hosts' second window and the
Master host's first: the work the host used to do in parallel (the disc
layer, the repair, the dirty bookkeeping) is now the parasite's, so the two
processors mostly take turns. In flight the host waits for the parasite about
38% of the time and the parasite for the host about 14%. By phase, Master
flight: phases 1-3 15.80, phase 4 15.79, phase 5 (batched disc spans) 16.47,
phase 6 16.52. Not done: packing F_ST (the text map's shown state: no space
is short now that the overlays exist), and folding the G_ stubs (about 80
bytes).

## Summary (candid)

**Passed**
- Game state: both hosts replay the curious run (run1) in lockstep with SNG47
  for all 16002 iterations, no findings.
- Pixels: both hosts' two buffers equal the Master port's at every frame over
  run1's iterations 0..16000 (14611 distinct frames matched, 3 sampling gaps, 0
  mismatched), and with the parasite at 24 MHz over 0..4000.
- Disc menu with real key presses (save, load, the error path, the catalogue,
  a launch afterwards) on both hosts; the saved file is the original's format
  (and byte-identical saves against SNG47 in the phase 2 lockstep).
- Speed: in flight both hosts beat SNG47 (12.7 it/s) and the Master port (19.1):
  Master host 21.8, Model B host 20.0; combat 2.9-3.2x SNG47.

**Not passed / not done**
- Beach ball planets (since the beachball merge, section at the end): with a
  meridian planet on screen both hosts are now slower than SNG47 (the gate's
  combat at Lave: Master host 7.6 it/s, Model B host 7.0, SNG47 9.3; before
  the beach ball 29.9 and 28.3). The host is the limit: the meridian window's
  geometry (on the host: the parasite has no room for it) and the disc layer's
  two-colour rows. Flight without one, docking and approach are unchanged.
- Docking (3420-3550) is still slower than SNG47 (12.6 it/s): Master host 8.2,
  Model B host 6.7 (the Master port 6.6). The plan's phase 4 (each byte written
  once) was not built: it needs a per-row model of both buffers on a parasite
  with no room for it; a cheaper coverage scheme was tried and was slower.
- Phase 3 is a first cut: polygons only; lines, dots and the dirty bookkeeping
  stay on the host.
- Full STA abs runs: not adopted on either host (numbers below).
- Not run on real hardware. The Model B host's CRTC rupture is proven only in
  jsbeeb; the display rolls briefly during disc access on the Model B (DFS
  keeps interrupts off), recovering afterwards.
- Joystick and sound on the Model B host are wired (the Model B's ADC at &FEC0,
  the SN76489 as the Master port drives it) but not checked by a test.

## Speed (it/s, run1 windows; `node tube/tools/tspeed.mjs --log scratch/curious/run1/inputs.jsonl --kind ref|m|t [--host B] --cand DISC --csyms SYMS --windows 1000-1400,3420-3550,0-3550`)

| | flight 1000-1400 | docking 3420-3550 | 0-3550 |
|---|---:|---:|---:|
| SNG47 (original) | 12.69 | 12.61 | 14.38 |
| Master port | 19.09 | 6.64 | 18.23 |
| Tube, Master host, phase 1 | 21.87 | 7.23 | 21.18 |
| Tube, Master host, + pre-erase (phase 5) | 21.90 | 7.64 | 21.38 |
| Tube, Master host, + phase 3 (final) | 21.81 | 8.20 | 22.08 |
| Tube, Model B host, before phase 3 | 20.00 | 6.36 | 19.59 |
| Tube, Model B host, final | 20.00 | 6.71 | 20.20 |
| Tube, Master host, parasite at 24 MHz | 29.52 | 8.30 | 27.42 |
| Tube, Model B host, parasite at 24 MHz | 22.41 | 6.76 | 22.71 |

By pilot phase (`node harness/mcompare.mjs --iters 2000 --loose [--cand ... --csyms ... --tube Master|B]`,
flight it/s, SNG47 / candidate): 

| | combat | hyperspace | approach | all |
|---|---:|---:|---:|---:|
| SNG47 | 9.27 | 9.13 | 15.75 | 12.99 |
| Master port | 24.77 | 21.78 | 13.93 | 15.99 |
| Tube, Master host | 29.94 | 26.63 | 15.42 | 18.01 |
| Tube, Model B host | 28.30 | 25.34 | 13.37 | 15.86 |

(`MCOMPARE PASS` for all three: game state identical over the 2000 iterations with `--loose`.)

## Verification commands

- Lockstep: `TUBE=Master|B node master/tools/agentplay/replay.mjs --run scratch/curious/run1 --out DIR --until 16000 --noobserve --cand tube/build/elite-tube.ssd --csyms tube/build/psyms.txt` → `REPLAY CLEAN ... 16002 iterations compared, 29887 reads, findings 0` (both hosts, final build).
- Pixels: Master reference `node master/tools/agentplay/fbreplay.mjs --log scratch/curious/run1/inputs.jsonl --out scratch/fbref --cand master/build/elite-master-sng47.ssd --csyms master/build/symbols.txt --from 0 --to 16000`; candidate `node tube/tools/tfbreplay.mjs --log ... --out DIR --cand tube/build/elite-tube.ssd --csyms tube/build/psyms.txt [--host B] --from 0 --to 16000`; compare `node tube/tools/fbcmp.mjs scratch/fbref/fb.json DIR/fb.json --to 15999` → `14611 matched, 3 sampling gaps, 0 mismatched` (both hosts). Sampling gaps are frames one side's hash point did not see (timing), not differences.
- Faster parasite: `TUBEMHZ=24` before the tools above.
- Disc menu: `node tube/tools/tsavetest.mjs --host Master|B` (exit 0; screenshots in scratch/tsave-*/).
- Host profile: `node tube/tools/thprof.mjs ...` (Master host), parasite waits included.

## Phases

### Phase 0: spikes
Harness: `harness/tlib.mjs` (jsbeeb Model B with sideways RAM in slots 4-7 and Master, each with the Tube65C02 at 3 MHz with fractional cycles and parasite hooks). Register 1 polled: 20 host cycles a byte (97 KB/s), 17.5 with dispatch. Register 3 by the parasite's NMI: 24.7 host cycles a byte but the parasite spends 92% in the NMI: not used. The CRTC vertical rupture works on both hosts (`tube/spike/rupture.*`, `screenshots/tube/rupture-front0/1.png`).

### Phase 1: the parasite build
The Master game and frame layer relinked flat on the parasite (`tube/src/p-*.asm`, `_TUBE`/`_TPART`), the Master port's rasteriser on the host; every T_ trampoline became a command. Playable end to end on a Master host (the Model B host came later, below).

### Phase 2: host services
Keys, joystick buttons and the vsync wait as requests; sound commands; Master's own dashboard code on the parasite writing bytes (C_SCEOR/C_SCSTA); disc commands through the MOS's Tube code (C_OSCLI, hwrch). Fixed in this session: hwrch lost X and Y (the DFS catalogue never ended), now kept, with the MOS's text cursor kept in step.

### Phase 3: offload — see its section below.

### Phase 4: not built as planned
The per-row merge needs, on the parasite, both buffers' row contents (or at least a run model of each): there were 626 bytes free. Tried instead (commit 424e65e, then removed in 2b81b59): the parasite computed the ships' per-character-row coverage (conservative, 16-bit DDA) and the host's repair skipped covered bytes. Pixel-exact, but the docking window went from 276k to 303k host cycles an iteration: the coverage maths (~64k parasite cycles) ran while the host waited, for ~38k host cycles of erase saved.

### Phase 5: polish
- Pre-erase (2b81b59): the host blacks the next back buffer's old dirty rows in its idle time. Docking 7.22 → 7.64 it/s.
- Master host options: shadow-RAM double buffering and 65C12 code (the Master port's).
- Faster co-processors: pixel-exact at 24 MHz; speed above (the host is the limit at docking).
- Pipelining beyond the pre-erase was not built: at docking the parasite already waits ~80% of its time for the host.

### Phase 6: verification — see the summary and commands above.

### The Model B host
Built from the same sources (NMOS by `tube/tools/nmos.py`), four sideways banks (D, P, F, S), main RAM taken from the MOS and swapped for disc commands, buffer 0 at &1000, buffer 1 and the panel at the Master port's &4000 and &7000, the dashboard split by a CRTC rupture, a loader that finds and patches the sideways RAM banks. Details in `docs/TUBE-MAP.md`. Its single set of row runs is patched per buffer on first use, which costs ~27k cycles an iteration at docking (all 24 pages flip every frame); moving that into idle time did not help (the host is the bottleneck there).

### Screenshots
`screenshots/tube/`: `master-it1200.png`, `master-it3480.png` (Master host in flight and docking), `modelb-it1200.png`, `modelb-it3480.png`, `modelb-it5076.png` (Model B host; the short-range chart), `rupture-front0/1.png` (phase 0), `boot.png`; disc menu runs in `scratch/tsave-Master/`, `scratch/tsave-B/` (untracked).

## Risks
- Real hardware: the rupture's timing (timer 1 against the 6845's frames) and the DFS's interrupt-off periods; a Model B with sideways RAM in other slots (the loader patches the banks; tested only with slots 4-7); 8271 vs 1770 DFS (the Model B path assumes DFS 1.2's workspace at &0E00-&10FF).
- The parasite's high area: the client OS's copy is swapped out during play; a BRK outside a disc command would land in game code.
- nmos.py's liveness is conservative but not proven; the pixel and lockstep runs cover what run1 exercises.


## Evaluation: full `STA abs` screen runs on the host (user request, 2026-10-21)

**Question.** Replace today's row runs (one 256-byte page per character row, `STA abs,Y`
with Y = the line in the row, 5 cycles a store, 6K for all 24 rows) with one `STA abs`
per screen byte (4 cycles a store), on the Model B host and on the Master host (where,
following the user's follow-up, both buffers sit at the same address, main and shadow
RAM, as in the Master port, so one set of runs serves both).

**Size.** A line is 64 bytes: its run is 64 `STA abs` (192 bytes) plus an RTS (193). One
buffer: 192 lines x 193 = 37,056 bytes, plus the entry tables (run address per line, lo
and hi, and the line's bank: 576 bytes): **about 37.6K**. The panel (56 lines) is not
filled by the rasteriser and needs none. Two buffers at different addresses (the Model B
host) need two sets: **75.3K**, more than the Model B's 64K of sideways RAM before
anything else. The runs can be generated at load time (a 6502 loop writing 37K takes
about 0.4 M cycles, a fifth of a second), so the disc need not carry them.

**Placement and entry.** A run must not straddle sideways banks, and the code that
enters it cannot be in the window it pages out: 84 lines fit a 16K bank, so one set
takes about 2.3 banks (on the Master host: banks 4 and 7 whole and 24 lines of bank 6,
whose frame-layer part leaves 11K free), and the span routine that enters the runs
(phase B's row fill, the disc layer's spans, the dirty repair, the stars' and the
flare's spans) must move to main RAM (about 9K is free on the Master host) and page
the line's bank in for each span (ROMSEL and &F4: about 18 cycles a span more than
today's in-bank entry, the RTS planting is the same: a store of &60 into the run at the
span's end and its restoration).

**Measured store counts** (the Master port over the curious run's log,
scratch/runcount.mjs; screen writes per iteration, of which row-run stores, and the
number of runs entered):

| Window | screen writes | row-run stores | runs entered | saving at 1 cycle a store | extra entry cost | net |
|---|---:|---:|---:|---:|---:|---:|
| flight (iterations 1000-1399) | 401 | 174 | 9 | 174 | ~160 | ~0 |
| docking approach (3420-3549) | 15,065 | 14,060 | 437 | 14,060 | ~7,900 | **~6,200 cycles an iteration** |

Against the Master port's ~302K cycles an iteration in the docking window that is about
2%; on the Tube host, which does only the drawing, about 3-4% of its frame. In
ordinary flight the saving is nil.

**Model B host.** Two buffers at different addresses need two sets (75K): impossible.
One set for one buffer (37.6K) would fit beside the rest of the host (which needs
about 20K of sideways RAM) only if the other buffer kept row runs, giving alternate
frames different costs for a gain of ~2% on half of them; full runs for part of the
screen (say the middle 96 lines, 18.8K per buffer, 37.6K for both) save at most half
of the above. Neither is worth its 37K. **Not adopted on the Model B.**

**Recommendation and decision.** On the Master host one set fits (shadow RAM double
buffering, as the user asked), but it buys ~2% at docking and nothing in flight, at the
cost of 37K, a span routine moved to main RAM and a bank switch per span. It is not
worth retrofitting into today's rasteriser (phases 1-3 keep the row runs). It was to
be the Master host's store path in phase 4's byte writer; phase 4's byte writer was
not built (see "Phase 4" above), so **full STA runs are not adopted on either host**. The Master host keeps the
shadow-RAM layout (buffer 0 main, buffer 1 shadow, ACCCON X for the CPU, D for the
display), superseding "both buffers in main RAM" for the Master host only; the Model B
host keeps its own layout.

## Merge of full-master (2026-10-21, coordinator request)

full-master d3b2125..7170894 merged into `tube` (merge commit db62379): b796a8b
fills the Adder's back (faces 6-8; master/src/gfx-faces.asm, master/tools/faces.py)
and 7170894 fixes harness/mlight.mjs. Clean merge. The Master build on `tube`
is byte-identical to full-master 7170894's own build (built from a detached
worktree), so scratch/master-ref.ssd was renewed from it. The pixel oracle's
Master reference (fbreplay over run1) is regenerated from the merged build for
the verification below, since frames with an Adder seen from behind change.

## Phase 3: offload (coordinator priority, 2026-10-21) — commit 228c139

**Built.** R_POLY's phase A (clipping and edge walking, both the 8-bit and the
16-bit paths) runs on the parasite: the Master port's own code
(`master/src/gfx-raster_poly.asm` assembled with `_TPART = 1`), in
`tube/src/p-polya.asm` (R_POLY, r_pf8, the arithmetic, in the parasite's last
free bytes below &F800) and `tube/src/p-polyb.asm` (from r_e8, plus `p_spans`,
in the high area &F800-&FEEF, which is now used: `TUBE_HIGH`, swapped with the
client OS's copy through the host around each disc command). `C_POLY` now
carries the colours, the clip flag, the first and last rows and each row's
left/right table entries (2 bytes a row); the host stores them and enters the
rasteriser at `r_pcbd` (orientation, horizontal clip, trimming, the dirty row
range, phase B) unchanged. Both hosts. Lines, dots and the per-buffer dirty
bookkeeping stay the host's in this first cut (the bookkeeping is phase B's
own per-row update, which needs the host's state; moving it would mean the
parasite keeping both buffers' extents).

**Gate.**
- Pixels against the Master port (fbreplay over run1, reference regenerated
  after the full-master merge): Master host 0..4000 3473/3475 distinct frames
  matched, 2 sampling gaps, 0 mismatched; docking 3400..3600 151/151 matched.
  Model B host 0..4000: 3473 matched, 0 mismatched.
- Disc menu (`tube/tools/tsavetest.mjs --host Master|B`): passes on both.

**Speed** (`node tube/tools/tspeed.mjs --log scratch/curious/run1/inputs.jsonl
--kind t [--host B] --cand ... --csyms tube/build/psyms.txt --windows
1000-1400,3420-3550,0-3550`), it/s:

| | flight 1000-1400 | docking 3420-3550 | 0-3550 |
|---|---:|---:|---:|
| Master host, phase 5 (before) | 21.90 | 7.64 | 21.38 |
| Master host, phase 3 | 21.81 | **8.20** | **22.08** |
| Model B host, before | 20.00 | 6.36 | 19.59 |
| Model B host, phase 3 | 20.00 | **6.71** | **20.20** |

Docking gains 7% (the host no longer walks edges; the 2 bytes a row it
receives cost less than phase A did). Flight is 0.4% slower on the Master host
(the parasite's extra work sits on the critical path when few rows are filled)
and unchanged on the Model B; overall faster, so phase 3 is kept.

## Experiment: kept spans (single-span rows, then "largest span as a resource") — not a win, kept out of the build

Request: remember, per buffer and per pixel row, a filled span; on the next
frame for that buffer don't erase it, and paint only what the new span does
not already cover in the same colour. First as "rows holding exactly one
span", then generalised (user refinement) to "the largest span of the row,
trimmed by whatever else lands on it, gated on size".

**Measurements (Master host, run1, the phase 3 build).** Frame buffers were
dumped at each C_SYNC and compared with the same buffer's previous frame;
polygon coverage per row came from hooking the host's C_POLY.

| | docking 3420-3550 | flight 1000-1400 | 0-3418 |
|---|---|---|---|
| polygon spans drawn per frame | 353 | 0 (planet only) | 43 |
| rows with polygons in both frames | 135 | 0 | — |
| single-span rows (one polygon, one uniform run, both frames) | 33 (27 identical) | 0 (the 88 single-run rows are the disc, which has its own incremental code) | — |
| single-span: stores saved (erase + paint) | 4,130 a frame (~17k cycles) | 0 | — |
| largest span kept (pixel-level bound, KMIN 1 / 8 / 16 / 32 bytes) | 4,235 / 4,205 / 3,968 / 2,981 bytes a frame (~34k / 34k / 32k / 24k cycles at 8 cycles a byte) | 0 | — |
| replay of the actual span sequences, first-touch rules (tube/experiments/spansim.py), KMIN 8 | 4,482 bytes kept, 137 rows settled, 308 of 353 spans land on a row with a kept span | 0 | 0.2 bytes a frame |

Upper bound: the generalised version saves ~36k host cycles a docking frame of
~244k (+15%, 8.20 -> ~9.6 it/s) if the bookkeeping were free; the single-span
version about half that. Flight: nothing (1000-1400 draws no polygons; the
rest of the run has small, moving ships: 0.2 bytes a frame kept).

**Prototype (generalised, host-side bookkeeping, KMIN 8).** Built on the
Master host (tube/experiments/kept-spans.patch: h-spank.asm in HAZEL
&C300-&CA05 with its arrays at &D000-&D5FF, copied from bank 6 by hstart;
hooks in phase B, r7_rowrep, f_glyph, and C_FB/C_FE/C_DISC/C_LINE/C_DOT/
C_SPAN/C_FLARE; commands that leave space mode black every pending kept span
and forget them). The pre-erase leaves kept bytes and marks the row pending;
the frame's first write settles it (a polygon span: black only the kept
bytes outside its interior, fill only the interior bytes not already kept in
its colour; anything else: black the overlapping kept bytes); C_FE blacks
what is still pending, then trims by the stars, sights and disc rows. Model B
and the Master port unaffected (byte-identical).

Bookkeeping lives on the host because the pre-erase, the dirty extents, the
clipped span ends and the text/sight/star overlays are all host-side; the
parasite would have to mirror all of them.

Result: pixels exact over the docking window (3400-3560: 151 matched, 0
mismatched; the full 0..4000 and SNG47 gates were not run, as the build is
not kept), but **slower everywhere**:

| it/s | flight 1000-1400 | docking 3420-3550 | 0-3550 |
|---|---|---|---|
| phase 3 (kept) | 21.81 | 8.20 | 22.08 |
| kept-spans prototype | 18.41 | 5.34 | 18.92 |

Why: docking overdraws heavily (353 spans a frame on 135 rows, ~2.6 a row),
so almost every span lands on a row that has a kept span and pays the
overlap/trim test (~50-120 cycles), and r7_rowrep's split of a kept row (two
general-path row erasures) costs ~250 cycles against its ~4 cycles a byte
saving. The cost model from the replayed sequences (spansim.py) puts host
bookkeeping at ~110k cycles a frame against ~36k saved (KMIN 32: ~64k against
~28k); raising KMIN does not close the gap. Moving the per-span tests to the
parasite (idle ~70% at docking) would leave the host with the settles and the
row splits, which the same model puts at ~35k against the ~36k saved:
break-even at best, for docking only, at the cost of mirroring the host's
overlay state on the parasite. Not pursued.

Decision: not built in. The prototype is kept as a patch
(tube/experiments/kept-spans.patch, against a6eb806) with the measurement
tools (spanpix.py: pixel classification; spanbound.py: the largest-span
bound; spanrec.mjs: record each frame's spans, lines and disc rows;
spansim.py: replay them through the kept-span rules with a cycle model).
tube/tools/thprof.mjs now labels HAZEL (&C300-&CFFF) code instead of lumping
it in with the MOS.

## Beach ball planets (merge of `beachball`, 2026-10-21)

`beachball` (full-master 85b264a: BEACHBALL-REPORT.md) merged into `tube`.
Meridian planets (TYPE 128, Lave among them) are drawn as the Master port's
beach ball on both hosts, pixel for pixel.

**Merge.** One conflict: elite-gfx.asm's constants, which `tube` had moved to
gfx-ws.asm (shared with the Tube's host); MERIDBANK and MERIDHOLD went there.
The Master build on `tube` is byte-identical to beachball's own (85b264a). The
pixel oracle scratch/fbref and scratch/master-ref.ssd are renewed from it
(the plain-disc ones kept as scratch/fbref-plaindisc and
scratch/master-ref-plaindisc.ssd; scratch/ is untracked).

**Where the geometry runs: the host.** The meridian window (PM_HOOK and
PM_MERID, gfx-merid.asm) is 3.3K; the parasite has about 300 bytes free
(104 below &F800, 121 in the high area, 81 in the workspace), so it runs on
the host, in sideways RAM, as the user's fallback allowed:

* the parasite keeps H_MERID (gfx-hooks.asm; K2 and TGT as PL9 leaves them).
  Its G_MERHOOK (p-glue.asm) sends C_MERHOOK: roofv and sidev
  (INWK+15..26), K3, K4, MCNT, PM_R (19 bytes), and sets PM_OK. The host runs
  PM_HOOK at once, in the parasite's game time, when it is otherwise idle;
* f_bounds' T_MERID (p-io.asm) marks the planet's C_DISC R_NDF = &81: its
  rows carry the spans only (no boundary bytes through the Tube). The host
  runs PM_MERID on them (the rows' boundaries need the spans: PM_MERID clips
  each crossing to its row's span) and then R_DISCROWS;
* the host's window is tube/src/h-merid.asm: the quarter squares (1K: the
  host has no QSL/QSH), PM_IN, C_MERHOOK's receiver, then gfx-merid.asm
  assembled with _TPART = 2: PM_HOOK reads PM_IN for INWK, K3, K4 and MCNT
  (symbols PM_V, PM_K3, PM_K4, PM_MCNT), and with MERIDHOLD = 0 the held
  orientation's paths (kept and moved rows, radius-only and centre-only
  constants: dead at MERIDHOLD 0) are left out (PM_HELD). The Master port
  assembles exactly as before (byte-identical);
* Master host: bank 7 &8000-&8F06 (HMERID on the disc, a new FTAB entry in
  the loader), C_MERHOOK through h_merhook, the rows through gfx-tramp.asm's
  T_MERID from h_disc;
* Model B host: bank D after the shared code, &A748-&B72B (NMOS, by nmos.py
  with two --sub fixes; 212 bytes left before the disc inputs at &B800), next
  to the disc inputs it writes; C_MERHOOK through hb_merhook (main RAM) and
  bank D's jump table (D_MERHOOK), the rows from d_disc. GVARS gained PM_OK,
  PM_R and PS_VALID (hb-ws.asm). h_disc's Master body is now under ELSE for
  the Model B (bank F: 256 bytes back).
* the parasite's frame layer and the game are otherwise unchanged (the run
  grew 3 bytes; the high area and the workspace are as they were).

**Verification** (all on the final build; run1 is scratch/curious/run1):
* Lockstep against SNG47: `REPLAY CLEAN ... 16002 iterations compared,
  29887 reads, findings 0` on both hosts.
* Pixels against the Master port (the beachball build, fbreplay over run1;
  run1 shows a beach ball at iterations 301-402 and 5355-5456, Lave and a
  second meridian planet): both hosts `14611 matched, 3 sampling gaps, 0
  mismatched` over 0..16000 (`fbcmp.mjs ... --to 15999`). The two hosts'
  frames are identical over 0..16000 (14614 distinct frames), and outside
  the beach ball iterations both equal the plain-disc oracle
  (scratch/fbref-plaindisc) frame for frame. The window's constants, spans and rows at PM_MERID/R_DISCROWS
  (iterations 301-304) equal the Master port's byte for byte on both hosts
  (a recorder that hooks PM_MERID and R_DISCROWS on each build).
* Disc menu (`tube/tools/tsavetest.mjs --host Master|B`): passes on both
  (E.TESTA 256 bytes, the commander block; 4 disc commands, the error path).
* `harness/mcompare.mjs --iters 2000 --loose --tube Master|B`: MCOMPARE PASS
  on both.
* Screenshots: screenshots/tube/master-beach-it341.png (Master host, Lave
  just after launch), modelb-beach-it5421.png (Model B host, the second
  meridian planet).

**Speed.** run1 windows (`tube/tools/tspeed.mjs`), it/s; 300-403 and
5355-5457 are run1's two beach ball windows:

| | flight 1000-1400 | docking 3420-3550 | 0-3550 | beach 300-403 | beach 5355-5457 |
|---|---:|---:|---:|---:|---:|
| SNG47 | 12.69 | 12.61 | 14.38 | 8.11 | 9.09 |
| Master port (beachball, MERIDHOLD 0) | 19.07 | 6.64 | 17.46 | 6.28 | 4.80 |
| Tube, Master host, before | 21.81 | 8.20 | 22.08 | 13.50 | 11.71 |
| Tube, Master host, after | 21.75 | 8.19 | 20.97 | 6.52 | 5.12 |
| Tube, Model B host, before | 20.00 | 6.71 | 20.20 | 12.67 | 10.99 |
| Tube, Model B host, after | 19.84 | 6.72 | 19.13 | 5.96 | 4.55 |

("Before" is `tube` a3d9090, drawing Lave as a plain disc.) By pilot phase
(`harness/mcompare.mjs --iters 2000 --loose`; the gate's pilot starts at
Lave, so its combat and hyperspace phases have a beach ball on screen), flight
it/s:

| | combat | hyperspace | approach | all |
|---|---:|---:|---:|---:|
| SNG47 | 9.27 | 9.13 | 15.75 | 12.99 |
| Master port (beachball) | 7.14 | 6.56 | 13.91 | 10.75 |
| Tube, Master host, before | 29.94 | 26.63 | 15.42 | 18.01 |
| Tube, Master host, after | 7.59 | 6.85 | 15.36 | 11.65 |
| Tube, Model B host, before | 28.30 | 25.34 | 13.37 | 15.86 |
| Tube, Model B host, after | 6.96 | 6.35 | 13.34 | 10.38 |

Without a beach ball on screen nothing changed (flight, docking, approach).
With one the Tube is now slower than SNG47, as the Master port is: the Master
host 4-7% faster than the Master port there, the Model B host 5% slower; a
24 MHz parasite changes nothing (300-403: 6.67 it/s, Model B host 6.03). Why (Master host, iterations 300-403, `tube/tools/thprof.mjs`): the host is the
limit, 285K cycles an iteration (the parasite waits 85% of its time). Of
those, the meridian window takes 92K (PM_HOOK 21K, the row loop 71K) and the
disc layer's two-colour rows about 108K (r_dq, r_dpe, r_dmb: the Master port's
own cost, BEACHBALL-REPORT.md); before, the plain disc's took about a third of
that.

**Tried and not kept: the row loop on the parasite** (patch:
tube/experiments/merid-rows-parasite.patch, against 6b5a8b2). To make
room: the parasite's font goes (it draws no glyphs; H_CHAR's W comes from a
96-byte table of each glyph's first-byte nibble, placed in the font's old
alignment padding), the high area grows by &FF00-&FFF9 (C_SWAP swaps it too),
PM_MERID is split in three (the end of the frame layer, &F800 and &FF00) with
its data in the workspace and PM_BLK at &0CCF; the host keeps PM_HOOK and
answers C_MERGET (44 bytes) at the frame's start. Pixel-exact (0..800 on both
hosts) and the disc menu passed, but it bought only 6.52 -> 6.83 and
5.12 -> 5.23 it/s (Master host): the host's meridian time fell from 92K to
23K cycles, but the host then waited 46K cycles for the parasite's rows, which
come between C_FB and C_DISC with nothing else for the host to do. It left
13 bytes free below &F800, so it was not kept. Overlapping the rows with the
host's work would need them a frame early (they need the frame's spans and
constants) or the disc layer drawn after the ships; neither is the Master
port's order.
