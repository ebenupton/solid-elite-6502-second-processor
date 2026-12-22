\ ******************************************************************************
\
\ p-ovl.asm - the parasite's overlay region (docs/TUBE-MAP.md): one region of
\ the parasite's memory, from OVL_START to the ring, holds one of the overlays
\ whose images the host keeps (storage only):
\
\   * overlay D, the direct-mode overlay: the cold blocks that run only on
\     the screens drawn directly (tagged "Tube: ovl D" in their headers), with the extended
\     tokens they print;
\
\ Code outside an overlay reaches it only through stubs, which streams.py
\ writes at its routines' places (as the Master port's far calls into bank 7):
\
\   .TT22 JSR povd : EQUW TT22_C        call
\   .TT170 JSR povdj : EQUW TT170_C     jump (the target never returns)
\
\ povd loads the overlay if the region does not hold it, then calls the
\ target with A, X, Y and the flags as they were at the stub, and returns them
\ as the target left them; if the overlay that was in before the call has
\ routines on the stack, it is loaded back first. While a target runs, the
\ stack holds, from the top: the return address into povd, the overlay that
\ was in, then the caller's return address (one byte more than a plain JSR),
\ so no target may pull its caller's return address (as with the Master
\ port's far calls, which these routines are reached by there too).
\
\ ******************************************************************************

OVL_D = 1               \ the overlays, by number (ovl_cur, C_OVLGET)
OVL_S = 2
OVL_T = 3               \ (T: the divide cache's pages' image, tcur below)

.ovl_cur EQUB OVL_D     \ the overlay in the region (0: none; the parasite's
                        \ image starts with overlay D in)
.ovl_dn  EQUB 0         \ calls into overlay D that have not returned
.ovl_sn  EQUB 0         \ (overlay S's: none yet)

.oA EQUB 0              \ A, X, the target
.oX EQUB 0
.ot EQUW 0

.povd
 PHP
 STA oA
 STX oX
 TSX                    \ &101,X = flags, &102,X / &103,X = the stub's return
 LDA &102,X             \ address (the JSR's last byte)
 STA opc+1
 LDA &103,X
 STA opc+2
 LDA &101,X             \ the stack becomes (caller's return), the overlay that
 STA &102,X             \ was in, flags
 LDA ovl_cur
 STA &103,X
 PLA
 LDX #1
.opc
 LDA &FFFF,X            \ (patched) the EQUW after the JSR
 STA ot-1,X
 INX
 CPX #3
 BNE opc
 LDA #OVL_D
 JSR ovl_need
 INC ovl_dn
 LDA oA
 LDX oX
 PLP
 JSR ojmp
.povret                 \ (the target has returned: A, X, Y and the flags are
 PHP                    \ its)
 STA oA
 STX oX
 DEC ovl_dn
 TSX                    \ &101,X = flags, &102,X = the overlay that was in
 LDA &102,X
 BEQ ovr1
 CMP ovl_cur
 BEQ ovr1
 TAX                    \ back in if its routines are on the stack (ovl_dn for
 LDA ovl_dn-1,X         \ D, ovl_sn for S)
 BEQ ovr1
 TXA
 JSR ovl_need
.ovr1
 TSX
 LDA &101,X             \ the flags over the overlay's byte
 STA &102,X
 PLA
 LDA oA
 LDX oX
 PLP
 RTS
 ASSERT ovl_sn = ovl_dn + 1

.ojmp
 JMP (ot)

\ ovl_dact: C set if overlay D's routines are on the stack (calls through
\ povd that have not returned: their frames hold povret's return address).
\ ovl_dn counts them, but the game resets the stack (BEGIN, DEATH ...), so
\ when it is not zero the stack is searched, and ovl_dn cleared if there are
\ none. Keeps Y

.ovl_dact
 CLC
 LDA ovl_dn
 BEQ oda9
 TSX
.oda1
 INX
 BEQ oda8
 LDA &100,X
 CMP #LO(povret - 1)
 BNE oda1
 LDA &101,X
 CMP #HI(povret - 1)
 BNE oda1
 SEC                    \ (found)
 RTS
.oda8
 STZ ovl_dn
 CLC
.oda9
 RTS

.povdj                  \ a jump into overlay D (the stub's return address is
 PHP                    \ dropped)
 STA oA
 STX oX
 TSX
 LDA &102,X
 STA opj+1
 LDA &103,X
 STA opj+2
 LDA &101,X
 STA &103,X
 PLA
 PLA
 LDX #1
.opj
 LDA &FFFF,X
 STA ot-1,X
 INX
 CPX #3
 BNE opj
 LDA #OVL_D
 JSR ovl_need
 LDA oA
 LDX oX
 PLP
 JMP (ot)

\ ovl_need: A = an overlay: load it into the region from the host's copy
\ (C_OVLGET: the host sends its image, OVL_START up, whole pages) if the
\ region does not hold it. Overlay S's state (its first part, to S_STATE_END:
\ the rasteriser's, with the disc heap) is never kept: S's image starts
\ after it, and when S comes in its state is rebuilt. If S went out in space
\ mode (GMODE bit 7: a call into overlay D during flight), nothing is known
\ of what either buffer holds, and r_lost (p-rast.asm) makes every row dirty
\ in both, so that each buffer's next frame repaints the play area whole;
\ if it went out in direct mode, the next space-mode frame starts buffer 0
\ afresh (GSTASH, f_enter2's f_b0new), as after a disc command.
\ Keeps Y; A and X are not kept (the callers above restore theirs)

.ovl_need
 CMP ovl_cur
 BEQ ovn9
 JSR pflush             \ (the ring sent first: p-io.asm)
 PHY
 PHA
 LDA ovl_cur            \ S going out in space mode: its state lost
 CMP #OVL_S
 BNE ovn2
 BIT GMODE
 BPL ovn2
 LDA #&FF
 STA ovl_ssv
.ovn2
 PLA
 STA ovl_cur
 JSR ovl_get            \ the overlay in
 LDA ovl_cur
 CMP #OVL_S
 BNE ovn8
 BIT ovl_ssv            \ S: everything unknown, or its state as
 BPL ovn7               \ its image has it and buffer 0 afresh
 STZ ovl_ssv
 JSR tneed              \ (r_lost is overlay T's)
 JSR r_lost
 BRA ovn8
.ovn7
 JSR ovl_sinit
 LDA #&80
 STA GSTASH
.ovn8
 PLY
.ovn9
 RTS

.ovl_ssv EQUB 0         \ bit 7: S went out in space mode


\       Area: page FE

\ ovl_sinit: overlay S's state (OVL_START to S_STATE_END) as S's image has it
\ (tube/build.sh checks: zeros, but for the five bytes set here), for S
\ coming in after it went out in direct mode (the host's image of S starts
\ at S_STATE_END's page). Clobbers A, X, Y. In the page at &FE00, in the
\ room below the Tube's registers that pirq's sends and p_crash leave: it
\ runs only once the boot has copied that page in, and is there whichever
\ overlay is in

.ovl_sinit
 LDA #HI(OVL_START)
 STA osi1+2
 LDA #0
 TAY
.osi1
 STA OVL_START,Y        \ (patched: the page)
 INY
 BNE osi1
 INC osi1+2
 LDX osi1+2
 CPX #HI(S_STATE_END)
 BNE osi1
.osi2                   \ (the last page, to S_STATE_END: none if that ends a
 CPY #LO(S_STATE_END)   \ page)
 BEQ osi3
 STA S_STATE_END AND &FF00,Y
 INY
 BNE osi2
.osi3
 LDA #&FF
 STA r_dyt
 STA r_dyt+1
 STA r_dst
 STA r_dst+1
 STA r_wt
 RTS

\       Area: frame

\ ovl_get: A = an overlay: C_OVLGET, then its pages from the
\ host into the region. Clobbers A, X, Y

.ovl_get
 JSR pflush             \ (the ring sent first, then the request directly)
 TAX
 LDA #C_OVLGET
 JSR ptx
 TXA
 JSR ptx
 LDA ovlen-1,X          \ its end, as a page (whole pages are sent)
 STA ovn_n+1
 LDA ovst-1,X           \ its start
 STA ovn_d+2
 LDY #0
.ovn1
 BIT PR4S               \ (prx inlined)
 BPL ovn1
 LDA PR4D
.ovn_d
 STA OVL_START,Y        \ (patched: the page)
 INY
 BNE ovn1
 INC ovn_d+2
 LDA ovn_d+2
.ovn_n
 CMP #0                 \ (patched: the last page + 1)
 BNE ovn1
 RTS
 ASSERT LO(OVL_START) = 0

.ovlen                  \ each overlay's end, as a page (OVL_START is page aligned)
 EQUB HI(OVL_D_END + 255), HI(OVL_S_END + 255), HI(STLZT + 512)
.ovst                   \ and its start
 EQUB HI(OVL_START), HI(S_STATE_END), HI(STLZT)

\ Overlay T, a transient in the space view: STL1's divide cache's two pages
\ (STLZT, STLZV: p-layout.asm) hold either the cache or T's image, the
\ "Area: cache" passes: the boot's last code (f_init1, R_INIT) and the
\ renderer's code that the space view can reach but rarely runs, none of
\ which runs STARS1 or is on the stack when STARS1 runs: r_lost (S's state
\ rebuilt after it went out in space mode), the disc heap's drop (hp_drop)
\ and the surface drawn whole for want of room (ps_whole), the first frame
\ after a screen drawn directly (f_enter2, f_unstar, f_b0new), and the
\ hangar's background (f_hback, fh_rect: STARS1 does not run while
\ docked). Each call into T is preceded by JSR tneed, which loads T's image
\ from the host's copy (C_OVLGET 3) if the pages hold the cache. STARS1
\ (elite-source.asm) gives the pages back to STL1 at its start if T is
\ in (t_evict: its offset quarter squares SQTL and SQTH made again); BEGIN
\ does the same. The image starts in the pages (PCODE: the boot runs
\ f_init1 there), so tcur starts with bit 7 set

.tcur EQUB &FF          \ 0: the pages hold SQTL and SQTH; &FF: T's image

.tneed                  \ T in; keeps A, X, Y and the flags
 PHP
 BIT tcur
 BMI tnd9
 PHA
 PHX
 PHY
 LDA #OVL_T
 JSR ovl_get
 LDA #&FF
 STA tcur
 PLY
 PLX
 PLA
.tnd9
 PLP
 RTS

.t_evict                \ the pages back to STL1: SQTL and SQTH made again from
 PHY                    \ QSL and QSH, QS(|i - 64|) for i = 0-255 (keeps Y)
 LDX #0
 STX tcur
.tev1
 TXA
 SEC
 SBC #64
 BCS tev2
 EOR #&FF               \ (i < 64: 64 - i)
 ADC #1
.tev2
 TAY
 LDA QSL,Y
 STA SQTL,X
 LDA QSH,Y
 STA SQTH,X
 INX
 BNE tev1
 PLY
 RTS

\ savc0: savosc's first byte (elite-source.asm's DELT: SNG47's DELT bug can
\ change it, and overlay D, which holds savosc, is restored from the host's
\ image at each load)

.savc0 EQUB 'S'
