; ------------------------------------------------------------------ the ledger
; The firm's report card, in bank 6. With the map up, the stick pushed right
; turns to it: a page for the shift, one for the firm, and the notebook, which
; has a line for each thing found out. Left turns back.
; It is drawn in the town's place, six lines of twelve letters, and leaves a
; seventh made for the text line under the picture. Bank 1 comes here each
; frame in place of drawing the map, and takes over again after the picture.
        subroutine
lpage   = lcol                  ; the page being drawn: 0 the shift, 1 the firm,
LPAGES  = 6                     ; 2 the notebook, 3 to 5 what customers have said
LTOP    = 2                     ; set by measuring
LBOT    = 1

Ledger: lda #0
        sta AUDV0
        sta AUDV1
        sta CXCLR
        sta GRP0
        sta GRP1
        sta ENAM0
        sta ENAM1
        sta ENABL
        sta PF0
        sta PF1
        sta PF2
        lda SWCHA               ; the stick, when it moves
        and #$F0
        cmp blk
        beq .same
        sta blk
        asl
        bcs .notr
        lda mapUp               ; right: the next page, if there is one. The
        ldx clues               ; last three wait until a customer has
        bne .allp               ; said something
        cmp #4
        bcs .same
.allp   cmp #LPAGES+1
        bcs .same
        inc mapUp
        bne .same
.notr   asl
        bcs .same
        dec mapUp               ; left: the page before, or the map
.same   ldx mapUp
        dex
        bne .page
        lda #$FF                ; back to the map: its roads are drawn afresh
        sta lrow
        stx msgT
        stx msgId
        inx                     ; and this frame shows the first page once more
.page   dex
        stx lpage
.wait   lda INTIM
        bne .wait
        sta WSYNC
        sta VBLANK
        sta COLUBK
        ldx #LTOP
.top    sta WSYNC
        dex
        bne .top
        stx frow
.rows   jsr LRow
        inc frow
        lda frow
        cmp #6
        bne .rows
        lda mapUp               ; the line under the picture: the page's
        cmp #1                  ; seventh, or the map's own, the cash so far
        bne .seven
        inc frow
.seven  jsr LRow
        lda #6                  ; the line is ready to show
        sta txtCol
        ldx #LBOT
.bot    sta WSYNC
        dex
        bne .bot
        jmp ToLogic

; What each row of each page says, and which number it shows.
LRowStr: .byte L_SHIFT,L_DELIV,L_LOST,L_PAY,L_BUMPS,L_FINES,L_MINS,L_CASH
        .byte L_FIRM,L_BANK,L_RANK,L_SHIFTS,L_VEH,L_DIST,L_BLANK,L_CASH
        .byte L_NOTE,L_HALE,L_RIVAL,L_WINS,L_FINCH,L_WIRE,L_BOOK,L_CASH
LRowNum: .byte 0,1,2,3,4,5,6,3
        .byte 0,7,8,9,11,12,0,3
        .byte 0,13,0,14,15,16,17,3
; Where each number is kept, and whether it has four digits.
K_MINS  = 6
K_RANK  = 8
K_VEH   = 11
K_DIST  = 12
K_FINES = 5
K_HALE  = 13
K_WINS  = 14
K_FINCH = 15
K_WIRE  = 16
K_BOOK  = 17
LSrcLo: .byte 0,<delD,<lostD,<cash,<bumps,<heat,<(shift+1),<total,<own,<shifts,<clues,<own,<own,<heat,<rival,<rival,<clues
LSrcHi: .byte 0,>delD,>lostD,>cash,>bumps,>heat,>(shift+1),>total,>own,>shifts,>clues,>own,>own,>heat,>rival,>rival,>clues
LWide:  .byte 0,0,0,1,0,0,0,1,0,0,0,0,0,0,0,0,0
LRankOf: .byte 0,1,1,2,2,3
LVehN:  .byte 1,2,2,3
; The old wire: how many of the eight things have been said, written into
; the row. Nothing if none has.
LWire:  cmp #0
        beq .lw0
        pha
        and #$0F
        tax
        lda LBits,x
        sta ptr
        pla
        lsr
        lsr
        lsr
        lsr
        tax
        lda LBits,x
        clc
        adc ptr
        tax
        lda LTimes5,x
        clc
        adc #LDIG0
        sta msgW+9
.lw0    rts
; How many bits are set in 0 to 15.
LBits:  .byte 0,1,1,2,1,2,2,3,1,2,2,3,2,3,3,4
        .byte 1,2,2,3,2,3,3,4,2,3,3,4,3,4,4,5
LTimes5: .byte 0,5,10,15,20,25,30,35,40,45

; Two decimal digits of A into the line at letter Y.
LPut:   pha
        lsr
        lsr
        lsr
        lsr
        tax
        lda LTimes5,x
        clc
        adc #LDIG0
        sta msgW,y
        pla
        and #$0F
        tax
        lda LTimes5,x
        clc
        adc #LDIG0
        sta msgW+1,y
        rts

; One line: sixteen TV lines to make it, then ten to show it. Rows 6 and 7
; are made and not shown.
        align 256
LRow:   sta WSYNC
        lda #19
        sta TIM64T
        lda lpage               ; the words
        cmp #3
        bcc .tab
        sbc #3                  ; a page of what customers said: three of
        sta tPF0                ; them, two lines each
        asl
        adc tPF0
        sta tPF0
        lda #0
        sta tPF1
        lda frow
        cmp #6
        bcs .unsaid
        lsr
        clc
        adc tPF0
        cmp #8
        bcs .unsaid
        tax
        lda clues
        and LBit8,x
        beq .unsaid
        txa
        asl
        adc #L_CLUE
        sta tPF0
        lda frow
        and #1
        clc
        adc tPF0
        sta tPF0
        jmp .words
.unsaid lda #L_BLANK
        sta tPF0
        jmp .words
.book   lda rival               ; the copy book: where it is, once it is found
        and #$0F
        cmp #15
        bne .bwire
        lda #L_BOOK+2           ; Mr Finch has it
        bne .bset
.bwire  lda wire
        and #$28
        bne .bhas
        lda #L_BLANK
        bne .bset
.bhas   ldx #L_BOOK             ; aboard
        cmp #$20
        beq .bx
        inx                     ; in the library
        cmp #$08
        beq .bx
        ldx #L_BOOK+3           ; with Sergeant Hale
.bx     txa
.bset   sta tPF0
        jmp .words
.tab    lda lpage
        asl
        asl
        asl
        ora frow
        tax
        lda LRowNum,x
        sta tPF1
        lda LRowStr,x
        sta tPF0
        ldy tPF1
        cpy #K_RANK
        beq .rank
        cpy #K_WIRE
        bne .nwire
        lda clues               ; the old wire: nothing until something is said
        bne .words
        lda #L_BLANK
        sta tPF0
        jmp .words
.nwire  cpy #K_FINCH
        bne .nfinch
        lda rival               ; Mr Finch: not met, met, or trusting
        and #$0F
        bne .met
        lda #L_BLANK
        sta tPF0
        jmp .words
.met    cmp #4
        bcc .words
        inc tPF0
        bne .words
.nfinch cpy #K_BOOK
        bne .nbook
        jmp .book
.nbook  cpy #K_HALE
        bne .words
        lda heat                ; Hale: quiet, or watching
        and #$0F
        cmp #6
        bcc .words
        inc tPF0
        bne .words
.rank   lda wire                ; Miss Tapper has the copy book: FOUNDER
        and #$28
        cmp #$08
        bne .rbuy
        lda #L_FOUNDER
        sta tPF0
        bne .words
.rbuy   lda own                 ; the rank, by what the firm has bought
        and #$3E
        lsr
        tax
        ldy LBits,x
        lda tPF0
        clc
        adc LRankOf,y
        sta tPF0
.words  ldx tPF0
        lda LStrLo,x
        sta ptr
        lda LStrHi,x
        sta ptr+1
        ldy #11
.copy   lda (ptr),y
        sta msgW,y
        dey
        bpl .copy
        lda #$0C
        ldx frow
        bne .dim
        ldx lpage
        cpx #3
        bcs .dim
        lda #$1C                ; the page's name, in yellow
.dim    sta tCol
        ldx tPF1                ; the number
        beq .made
        cpx #K_RANK
        beq .made
        cpx #K_HALE
        beq .made
        cpx #K_FINCH
        beq .made
        cpx #K_BOOK
        beq .made
        lda LSrcLo,x
        sta ptr
        lda LSrcHi,x
        sta ptr+1
        ldy #0
        lda (ptr),y
        cpx #K_MINS
        bne .nmins
        ldx #0                  ; a minute is 14 times 256 frames
.mins   cmp #14
        bcc .mgot
        sbc #14
        inx
        bne .mins
.mgot   txa
        jmp .two
.nmins  cpx #K_VEH
        bne .nveh
        lsr
        lsr
        lsr
        lsr
        and #3
        tax
        lda LVehN,x
        bne .two
.nveh   cpx #K_FINES
        beq .nib
        cpx #K_WINS
        bne .nfine
.nib    lsr                     ; a count kept in a byte's high four bits
        lsr
        lsr
        lsr
        cmp #10
        bcc .two
        adc #5                  ; ten to fifteen, as two decimal digits
        bne .two
.nfine  cpx #K_DIST
        bne .nfine2
        and #$0F
        tax
        lda LBits,x
        bne .two
.nfine2 cpx #K_WIRE
        bne .plain
        jsr LWire
        jmp .made
.plain  ldy LWide,x
        beq .two
        ldy #8
        jsr LPut
        ldy #1
        lda (ptr),y
.two    ldy #10
        jsr LPut
.made
COL     set 0
        repeat 6
        ldy msgR+COL*2
        ldx msgR+COL*2+1
ROW     set 0
        repeat 5
        lda LGlyph+ROW,y
        ora LGlyphR+ROW,x
        sta txt+COL*5+ROW
ROW     set ROW+1
        repend
COL     set COL+1
        repend
        lda frow
        cmp #6
        bcc .show
.w6     lda INTIM
        bne .w6
        sta WSYNC
        rts
.show   lda #TEXTX
        ldx #0
        jsr LPos
        lda #TEXTX+8
        ldx #1
        jsr LPos
        sta WSYNC
        sta HMOVE
        lda #3                  ; three close copies
        sta NUSIZ0
        sta NUSIZ1
        lda #1
        sta VDELP0
        sta VDELP1
        lda tCol
        sta COLUP0
        sta COLUP1
        lda #4
        sta txtRow
        lda #9
        sta txtLine
.rw     lda INTIM
        bne .rw
        jmp .fl

        align 256
.fl     sta WSYNC
        ldy txtRow
        lda txt,y
        sta GRP0
        lda txt+5,y
        sta GRP1
        lda txt+10,y
        sta GRP0
        lda txt+25,y
        sta txtTmp
        ldx txt+20,y
        lda txt+15,y
        ldy txtTmp
        sta GRP1
        stx GRP0
        sty GRP1
        sta GRP0
        dec txtLine
        bmi .fld
        lda txtLine
        lsr
        sta txtRow
        bpl .fl
.fld    sta WSYNC
        lda #0
        sta GRP0
        sta GRP1
        sta GRP0
        sta VDELP0
        sta VDELP1
        rts

; Put object X with its left edge at screen dot A.
LPos:   clc
        adc #3
        cmp #160
        bcc .in
        sbc #160
.in     sec
        sta WSYNC
.div    sbc #15
        bcs .div
        eor #7
        asl
        asl
        asl
        asl
        sta HMP0,x
        sta RESP0,x
        rts
        if >.fl != >.
        echo "The ledger's text crosses a page"
        err
        endif
