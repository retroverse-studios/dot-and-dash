; Dot & Dash, the arcade game.
;
; Drive the firm's van round a small town. Collect a parcel from the blinking
; address and deliver it to the next, before the clock runs out. Each
; delivery scores one and makes the clock run faster. Lose three parcels and
; the shift is over.
;
; Stick: drive. Fire: start; held while driving, the map.
; Colour/B&W switch: night (colour) or day (B&W). Reset: back to the title.
;
; The town's picture is 88 steps of two TV lines each. For every step the
; tables in build/rooms.inc give the playfield and its colour, so the drawing
; loop has no rows to count. The tables hold 96 steps, as the look test drew.
; This game leaves out the top four and the bottom four, a row of buildings
; each, to make room for the clock and the score.

        processor 6502
        include "vcs.h"

YTOP    = 87            ; the first step drawn
YBOT    = 8             ; and the last: 80 steps, to leave room for the text line
VANH    = 10            ; the van's picture, in two-line steps
CARH    = 4

        seg.u vars
        org $80
room    ds 1            ; 0-3. Bit 0 is the column, bit 1 the row
vanX    ds 1            ; left edge of the upright van's picture, 2-150
vanY    ds 1            ; bottom edge in steps, counted from the tables' bottom
vanF    ds 1            ; facing: 0 up, 1 down, 2 left, 3 right
good    ds 4            ; the last room, place and facing that touched nothing
blk     ds 1            ; the stick position that last hit something
carX    ds 1
carWait ds 1            ; frames the car waits after a bump
stun    ds 1            ; frames the van sits still after one
sndT    ds 1
sndC    ds 1            ; the kind of sound: a bump or a shout
frame   ds 1
pedX    ds 3            ; three people: missile 0, missile 1 and the ball
pedY    ds 3            ; the step each is drawn on
pedDir  ds 1            ; which way the third is crossing the road
job     ds 1            ; 0 going to collect, 1 carrying the parcel
tgt     ds 1            ; which address, 0-7
time    ds 1            ; what is left of the clock, 20 down to 0
score   ds 1            ; parcels delivered, as two decimal digits
lives   ds 1            ; parcels that may still be lost
unitLen ds 1            ; frames to one step of the clock
tick    ds 1
mode    ds 1            ; 0 the title, 1 the game
last    ds 1            ; the last game's score
best    ds 1            ; the best since the console was switched on
fireUp  ds 1            ; fire has been let go since the game ended
titleX  ds 1
level   ds 1            ; 0 easy, 1 normal, 2 hard: how fast the clock runs
stickUp ds 1            ; the stick has been let go since the level changed
dg      ds 10           ; two pairs of digits as playfield, five rows each
pairH   ds 1            ; TV lines to a row of digits
rng     ds 1
sndF    ds 1
tb0     ds 1            ; the clock's bar, as playfield
tb1     ds 1
tb2     ds 1
hudCol  ds 1
bgCol   ds 1
skip    ds 1            ; the map was up last frame
; What the picture draws. In play these copy the van, car and people; with
; the map up they are the van's and the address's marks on it.
droom   ds 1
dX      ds 1
dY      ds 1
dCarX   ds 1
dCarY   ds 1
dPed    ds 3
dGfx    ds 2
dNus1   ds 1
dCarCol ds 1
vanCnt  ds 1
carCnt  ds 1
tCol    ds 1
tPF0    ds 1
tPF1    ds 1
tPF2    ds 1
pf0p    ds 2
pf1p    ds 2
pf2p    ds 2
colp    ds 2
vanP    ds 2
carP    ds 2
; The text line: six bytes across, two letters to a byte, five rows.
txt     ds 30
txtCol  ds 1            ; the next byte across to make, 0-5; 6 when the line is ready
txtRow  ds 1
txtLine ds 1
txtTmp  ds 1

; An 8K cartridge in two halves (F8 bankswitching). The first half holds
; the rooms' tables, the pictures and the loop that draws them. The second
; holds the rules. Touching $FFF8 brings in the first half and $FFF9 the
; second, so both halves carry the same few instructions at $FFE0: one half
; touches the address and the other half's copy carries on.

        seg draw
        org $E000
        rorg $F000
        include "rooms.inc"

        align 256

; ---------------------------------------------------------------- the picture
; Each step works out what to show, then shows it at the start of a line, so
; nothing changes part way across the screen.
Kernel:
        ldy #YTOP
KCompute:
        lda (pf0p),y
        sta tPF0
        lda (pf1p),y
        sta tPF1
        lda (pf2p),y
        sta tPF2
        lda (colp),y
        sta tCol
        sta WSYNC               ; the step's second line starts
        ldx #ENABL              ; each php below writes "is this its step?"
        txs                     ; to the ball, then missile 1, then missile 0
        cpy dPed+2
        php
        cpy dPed+1
        php
        cpy dPed
        php
        dec carCnt
        lda carCnt
        cmp #CARH
        bcc .car
        lda #0
        .byte $2C               ; skip the next instruction
.car    lda (carP),y
        tax
        dec vanCnt
        lda vanCnt
        cmp #VANH
        bcc .van
        lda #0
        .byte $2C
.van    lda (vanP),y
        sta WSYNC               ; the next step's first line starts
        sta GRP0
        stx GRP1
        lda tCol
        sta COLUPF
        lda tPF0
        sta PF0
        lda tPF1
        sta PF1
        lda tPF2
        sta PF2
        dey
        cpy #YBOT
        bcs KCompute
        sta WSYNC
        sta WSYNC
        lda #0                  ; the picture stays on: the text line follows
        sta GRP0
        sta GRP1
        sta ENAM0
        sta ENAM1
        sta ENABL
        sta PF0
        sta PF1
        sta PF2
        ldx #$FF                ; the stack was borrowed for the people
        txs
        jmp ToLogic
        if >Kernel != >.
        echo "The kernel crosses a page"
        err
        endif

; ------------------------------------------------------------------- pictures
; Bottom row first.
VanUp:  .byte $7E,$7E,$7E,$7E,$7E,$7E,$7E,$42,$7E,$3C
VanDn:  .byte $3C,$7E,$42,$7E,$7E,$7E,$7E,$7E,$7E,$7E
; Driving left or right the van is drawn at double width, 6 dots of 8, so it
; is as long across the screen as it is tall going up or down.
VanRt:  .byte 0,0,$F8,$F4,$F4,$F4,$F8,0,0,0
VanLt:  .byte 0,0,$7C,$BC,$BC,$BC,$7C,0,0,0
CarGfx: .byte $78,$B4,$B4,$78
Parcel: .byte $7E,$5A,$5A,$7E

        org $EFE0
        rorg $FFE0
        bit $FFF8
        jmp Kernel
ToLogic:
        bit $FFF9
        jmp AfterTown
        bit $FFF9
        jmp Start
        org $EFFC
        rorg $FFFC
        .word Boot
        .word Boot

; ------------------------------------------------------------------ the frame
        seg rules
        org $F000
        include "lists.inc"

Start:
        sei
        cld
        ldx #$FF
        txs
        lda #0
.clr    sta 0,x
        dex
        bne .clr
        lda #$A7
        sta rng
        lda #1                  ; Normal, until the player says otherwise
        sta level

Frame:
        sta WSYNC               ; so every frame starts at the start of a line
        lda #2
        sta VBLANK
        sta VSYNC
        sta WSYNC
        sta WSYNC
        sta WSYNC
        lda #0
        sta VSYNC
        lda #41
        sta TIM64T

        inc frame
        lda SWCHB
        lsr
        bcs .noreset
        lda #0                  ; Reset: back to the title
        sta mode
        sta fireUp
.noreset
        lda mode
        bne .game
        jmp Title
.game

; Fire held: the map. The town stands still but the clock does not.
        lda INPT4
        bmi .nomap
        lda #1
        sta skip
        jsr MapDraw
        jmp .clock0
.nomap  lda skip                ; the frame after the map: its marks may have
        beq .play               ; touched, so do not read the collisions
        lda #0
        sta skip
        jmp .moved
.play

; Did the last picture show the van touching a building or the car?
        bit CXP0FB
        bpl .nowall
        jmp .wall
.nowall bvs .ball
        bit CXM0P
        bvs .ped
        bit CXM1P
        bmi .ped
        bit CXPPMM
        bmi .carhit
        jmp .clean
.carhit
        lda #60                 ; the car backs off and waits
        sta carWait
        lda #20                 ; and the van sits still a moment
        sta stun
        lda #15
        sta sndT
        ldx room
        lda carX
        clc
        adc CarBack,x
        jsr WrapX
        sta carX
        lda #8
        sta sndC
        lda #20
        sta sndF
        jsr Restore
        jmp .moved
.ball   ldx tgt                 ; the ball is the address in its room,
        lda AddrRoom,x          ; and a person crossing in the others
        cmp room
        bne .ped
        lda job
        bne .deliver
        jsr Deliver             ; collected: now take it somewhere else
        lda #10
        bne .jobsnd
.deliver
        sed                     ; one more delivered, up to 99
        lda score
        clc
        adc #1
        bcc .sc
        lda #$99
.sc     sta score
        cld
        ldx level               ; and the clock runs a little faster,
        lda unitLen             ; down to the level's fastest
        cmp LevFloor,x
        bcc .fast
        sbc #8
        sta unitLen
.fast   jsr Collect
        lda #5
.jobsnd sta sndF
        lda #4
        sta sndC
        lda #15
        sta sndT
        jsr ResetCross
        jmp .clean
.ped    lda stun                ; the van gives way: it cannot move while
        bne .still              ; it touches a person
        lda #10
        sta sndT
        lda #4
        sta sndC
        lda #20
        sta sndF
.still  lda #6
        sta stun
        jsr Restore
        jmp .moved
.wall   jsr Restore
        lda SWCHA
        and #$F0
        sta blk                 ; ignore the stick until it moves
        jmp .moved

.clean  jsr Commit
        lda stun
        beq .drive
        dec stun
        jmp .moved
.drive  lda SWCHA
        and #$F0
        cmp blk
        bne .steer
        jmp .moved
.steer  ldx #0
        stx blk
        asl
        bcc .right
        asl
        bcc .left
        asl
        bcc .down
        asl
        bcc .up
        jmp .moved

.up     lda #0
        sta vanF
        inc vanY
        lda vanY
        cmp #YTOP+2-VANH
        bne .moved
        lda #YBOT               ; the town wraps round: off the top of the
                                ; top row is the bottom row again
        sta vanY
        lda #2
        bne .flip
.down   lda #1
        sta vanF
        dec vanY
        lda vanY
        cmp #YBOT-1
        bne .moved
        lda #YTOP+1-VANH
        sta vanY
        lda #2
        bne .flip
.left   lda #2
        sta vanF
        dec vanX
        lda vanX
        cmp #1
        bne .moved
        lda #150
        sta vanX
        lda #1
        bne .flip
.right  lda #3
        sta vanF
        inc vanX
        lda vanX
        cmp #151
        bne .moved
        lda #2
        sta vanX
        lda #1
.flip   eor room                ; into the next room
        sta room
        jsr NewRoom
        jsr Commit

.moved  bit CXP1FB              ; the car waits for the person crossing
        bvc .nowait
        lda carWait
        bne .nowait
        lda #8
        sta carWait
.nowait
; People. Two walk the pavements of the main road, one each way, and the
; third crosses it and comes back.
        lda frame
        and #3
        bne .pdone
        inc pedX
        lda pedX
        cmp #160
        bcc .p1
        lda #0
        sta pedX
.p1     dec pedX+1
        lda pedX+1
        cmp #$FF
        bne .p2
        lda #159
        sta pedX+1
.p2     ldx tgt
        lda AddrRoom,x
        cmp room
        beq .pdone
        lda frame
        and #7
        bne .pdone
        lda pedY+2
        clc
        adc pedDir
        sta pedY+2
        cmp #54
        beq .turn
        cmp #40
        bne .pdone
.turn   lda pedDir
        eor #$FE                ; 1 becomes -1 and back
        sta pedDir
.pdone
; The address: in its room the ball stands there and blinks, and a soft
; ping says this is the room.
        ldx tgt
        lda AddrRoom,x
        cmp room
        bne .noaddr
        lda AddrX,x
        sta pedX+2
        lda frame
        and #8
        beq .hide
        lda AddrY,x
        .byte $2C
.hide   lda #$FF
        sta pedY+2
        lda frame
        and #$3C
        bne .noaddr
        lda #5
        .byte $2C
.noaddr lda #0
        sta AUDV1
        lda #4
        sta AUDC1
        lda #7
        sta AUDF1

; The clock. When it runs out the job is lost and another is offered.
.clock0 dec tick
        bne .clock
        lda unitLen
        sta tick
        dec time
        bne .clock
        dec lives               ; the parcel is lost
        bne .more
        jsr EndGame
        jmp .lost
.more   jsr Collect
        jsr ResetCross
.lost   lda #6
        sta sndC
        lda #33
        sta sndF
        lda #20
        sta sndT
.clock

; The two bars above the picture.
        lda time
        cmp #8
        bcc .t2
        lda #8
.t2     tay
        lda HiBits,y
        sta tb2
        lda time
        sec
        sbc #8
        bcs .t1a
        lda #0
.t1a    cmp #8
        bcc .t1
        lda #8
.t1     tay
        lda LoBits,y
        sta tb1
        lda time
        sec
        sbc #16
        bcs .t0
        lda #0
.t0     tay
        lda HiBits,y
        sta tb0
        lda score               ; the score's digits, and a pip a life
        ldx #0
        jsr MakeDigits
        ldy lives
        lda LifeBits,y
        ldx #4
.lv     sta dg+5,x
        dex
        bpl .lv
        ldy job
        lda JobCol,y
        ldy time
        cpy #5
        bcs .hc
        lda #$44                ; red when time is short
.hc     sta hudCol

        lda skip
        bne .drawn
        lda carWait
        beq .go
        dec carWait
        jmp .cardone
.go     ldx room
        lda carX
        clc
        adc CarDX,x
        jsr WrapX
        sta carX
.cardone
        jsr PlayDraw
.drawn

; Point at this room's tables, or the map's.
        ldx droom
        lda Pf0Lo,x
        sta pf0p
        lda Pf0Hi,x
        sta pf0p+1
        lda Pf1Lo,x
        sta pf1p
        lda Pf1Hi,x
        sta pf1p+1
        lda Pf2Lo,x
        sta pf2p
        lda Pf2Hi,x
        sta pf2p+1
        lda SWCHB
        and #8
        ifconst FORCEDAY        ; a test build that shows the day colours
        bne .day
        else
        beq .day
        endif
        lda ColNLo,x
        sta colp
        lda ColNHi,x
        sta colp+1
        lda #0
        beq .sky
.day    lda ColDLo,x
        sta colp
        lda ColDHi,x
        sta colp+1
        lda #$04
.sky    cpx #4
        bne .bg
        lda #0                  ; the map is on black
.bg     sta bgCol

; The van's picture for its facing, placed so that step Y reads the right row.
        ldy vanF
        sec
        lda VanLo,y
        sbc dY
        sta vanP
        lda VanHi,y
        sbc #0
        sta vanP+1
        lda VanSize,y
        ora #$10                ; missiles 2 dots wide
        sta NUSIZ0
        sec
        lda #YTOP+1
        sbc dY
        sta vanCnt

        sec
        lda dGfx
        sbc dCarY
        sta carP
        lda dGfx+1
        sbc #0
        sta carP+1
        lda dNus1
        sta NUSIZ1
        sec
        lda #YTOP+1
        sbc dCarY
        sta carCnt

        lda #$1E                ; a yellow van
        sta COLUP0
        lda dCarCol
        sta COLUP1
        lda #$31                ; mirror the playfield; a ball 8 dots wide
        sta CTRLPF

        lda sndT
        beq .quiet
        dec sndT
.quiet  sta AUDV0
        lda sndC
        sta AUDC0
        lda sndF
        sta AUDF0

        lda dX
        ldx #0
        jsr PosObj
        lda dCarX
        ldx #1
        jsr PosObj
        lda pedX
        ldx #2
        jsr PosObj
        lda pedX+1
        ldx #3
        jsr PosObj
        lda pedX+2
        ldx #4
        jsr PosObj
        sta WSYNC
        sta HMOVE
        sta CXCLR

.wait   lda INTIM
        bne .wait

; On black above the picture: the clock as a bar, shrinking to the middle,
; then the score on the left and the lives on the right.
        lda #0
        sta COLUBK
        lda hudCol
        sta COLUPF
        lda tb0
        sta PF0
        lda tb1
        sta PF1
        lda tb2
        sta PF2
        sta WSYNC
        lda #0
        sta VBLANK
        sta WSYNC
        sta WSYNC
        sta WSYNC
        lda #0                  ; a gap
        sta PF0
        sta PF1
        sta PF2
        sta CTRLPF              ; the playfield repeats, not mirrors
        lda #$0E
        sta COLUPF
        lda #3
        sta pairH
        jsr DrawPair
        lda #$31
        sta CTRLPF
        lda bgCol
        sta COLUBK
        jmp ToKernel

Overscan:
        lda #32
        sta TIM64T
.owait  lda INTIM
        bne .owait
        jmp Frame

; ---------------------------------------------------------------- the text line
; Twelve letters under the town. The two players are each drawn three times,
; 16 dots apart, and placed 8 dots from each other, so their six pictures
; stand side by side: 48 dots. Each picture must be given its byte while the
; beam is still on the picture before it, so the timing below is exact.
TEXTX   = 58                    ; the line's left edge
        if <. > 130             ; keep the loop below inside one page. The
        align 256               ; padding goes here, before the routine,
        endif                   ; where nothing runs into it
AfterTown:
        sta WSYNC
        lda #TEXTX
        ldx #0
        jsr PosObj
        lda #TEXTX+8
        ldx #1
        jsr PosObj
        sta WSYNC
        sta HMOVE
        lda #3                  ; three close copies
        sta NUSIZ0
        sta NUSIZ1
        lda #1                  ; each player waits for the other's byte
        sta VDELP0
        sta VDELP1
        ldx #$0E
        lda txtCol              ; dark while a new line is being made
        cmp #6
        bcs .lit
        ldx #0
.lit    stx COLUP0
        stx COLUP1
        lda #4
        sta txtRow
        lda #9                  ; five rows of two TV lines
        sta txtLine
.tl     sta WSYNC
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
        bmi .tdone
        lda txtLine
        lsr
        sta txtRow
        bpl .tl
.tdone
        if >.tl != >.
        echo "The text line crosses a page"
        err
        endif
        sta WSYNC
        lda #2
        sta VBLANK
        lda #0
        sta GRP0
        sta GRP1
        sta GRP0
        sta VDELP0
        sta VDELP1
        lda #TOVER
        sta TIM64T
        jsr Compose
        jmp .owait
TOVER   = 33                    ; set by measuring

; Make one byte across of the text line, two letters, if the line has
; changed. One a frame, so a new line takes six frames to appear.
Compose:
        ldx txtCol
        cpx #6
        bcs .cdone
        lda job                 ; which message: 8 for each half of the job
        asl
        asl
        asl
        ora tgt
        tay
        lda MsgLo,y
        sta pf0p
        lda MsgHi,y
        sta pf0p+1
        txa
        asl
        tay
        lda (pf0p),y            ; the two letters' places in Glyph
        sta tPF0
        iny
        lda (pf0p),y
        sta tPF1
        lda #5
        sta tPF2
        ldx txtCol
        lda ColBase,x
        tax
.crow   ldy tPF1
        lda Glyph,y
        lsr
        lsr
        lsr
        lsr
        sta txtTmp
        ldy tPF0
        lda Glyph,y
        ora txtTmp
        sta txt,x
        inc tPF0
        inc tPF1
        inx
        dec tPF2
        bne .crow
        inc txtCol
.cdone  rts
ColBase: .byte 0,5,10,15,20,25
        include "text.inc"

; ------------------------------------------------------------------- routines
Commit: ldx #3
.c      lda room,x
        sta good,x
        dex
        bpl .c
        rts

Wait12: rts

; ------------------------------------------------------------------ the title
; The name in big letters, the van driving past under it, and two scores:
; the last game's on the left and the best on the right.
Title:  lda #0
        sta AUDV0
        sta AUDV1
        sta COLUBK
        sta CTRLPF
        sta REFP0
        bit INPT4               ; fire starts a game, once it has been let go
        bpl .held
        lda #1
        sta fireUp
        bne .nostart
.held   lda fireUp
        beq .nostart
        jsr NewGame
.nostart
; Left and right choose the level, and so does the Select switch, one step
; for each push.
        lda SWCHB
        and #2
        beq .next               ; Select is down
        lda SWCHA
        asl
        bcc .next               ; right
        asl
        bcc .prev               ; left
        lda #1
        sta stickUp
        bne .lvdone
.next   lda stickUp
        beq .lvdone
        lda #0
        sta stickUp
        inc level
        lda level
        cmp #3
        bcc .lvdone
        lda #0
        sta level
        beq .lvdone
.prev   lda stickUp
        beq .lvdone
        lda #0
        sta stickUp
        dec level
        bpl .lvdone
        lda #2
        sta level
.lvdone
        inc titleX
        lda titleX
        cmp #160
        bcc .tx
        lda #0
        sta titleX
.tx     lda last
        ldx #0
        jsr MakeDigits
        lda best
        ldx #5
        jsr MakeDigits
        lda #5                  ; the van, double width
        sta NUSIZ0
        lda #$1E
        sta COLUP0
        lda titleX
        ldx #0
        jsr PosObj
        sta WSYNC
        sta HMOVE
.twait  lda INTIM
        bne .twait
        sta WSYNC
        lda #0
        sta VBLANK
        ldx #34
        jsr Lines

        lda #8                  ; the name: five rows of letters, 8 lines each
        sta pairH
        lda #$FF
        sta tPF0
        ldx #4
        jsr Letters

        ldx #23
        jsr Lines
        ldx #4                  ; the van
.tvan   sta WSYNC
        lda TVan,x
        sta GRP0
        sta WSYNC
        dex
        bpl .tvan
        sta WSYNC
        lda #0
        sta GRP0

        ldx #29
        jsr Lines
        lda #$0E
        sta COLUPF
        lda #4
        sta pairH
        jsr DrawPair

        ldx #12
        jsr Lines
        lda #3                  ; the level, in small letters
        sta pairH
        ldy level
        lda LevStop,y
        sta tPF0
        ldx LevTop,y
        jsr Letters
        ldx #TREST
        jsr Lines
        lda #2
        sta VBLANK
        jmp Overscan

TREST   = 11                    ; lines under the level, set by measuring

; Rows of letters from the title's tables: from row X down to the row above
; tPF0, each pairH lines tall. The playfield is set for the left half and
; set again for the right, on every line.
        if <. > 200             ; keep the loop inside one page: a branch
        align 256               ; across a page takes a cycle longer
        endif
Letters:
.trow   ldy pairH
.tline  sta WSYNC
        lda TitleCol,x
        sta COLUPF
        lda T0L,x
        sta PF0
        lda T1L,x
        sta PF1
        lda T2L,x
        sta PF2
        lda T0R,x
        sta PF0
        lda T1R,x
        nop
        sta PF1
        lda T2R,x
        nop
        sta PF2
        dey
        bne .tline
        dex
        cpx tPF0
        bne .trow
        sta WSYNC
        lda #0
        sta PF0
        sta PF1
        sta PF2
        rts
        if >.trow != >.
        echo "The title's letters cross a page"
        err
        endif

; X blank lines.
Lines:  sta WSYNC
        dex
        bne Lines
        rts

; Two pairs of digits side by side: dg on the left, dg+5 on the right, each
; row two lines tall. The playfield must be repeating, not mirrored. The
; left pair is set at the start of the line and the right pair in the gap.
DrawPair:
        ldx #0
.prow   ldy pairH
.pline  sta WSYNC
        lda dg,x
        sta PF1
        jsr Wait12
        jsr Wait12
        jsr Wait12
        lda dg+5,x
        sta PF1
        dey
        bne .pline
        inx
        cpx #5
        bne .prow
        sta WSYNC
        lda #0
        sta PF1
        rts

; Turn the two decimal digits in A into playfield at dg+X (X is 0 or 5).
MakeDigits:
        pha
        and #$0F
        tay
        lda Times5,y
        sta tPF1                ; the units' place in the font
        pla
        lsr
        lsr
        lsr
        lsr
        tay
        lda Times5,y
        sta tPF0                ; the tens'
        lda #5
        sta tCol
.md     ldy tPF0
        lda Font,y
        asl
        asl
        asl
        asl
        sta tPF2
        ldy tPF1
        lda Font,y
        ora tPF2
        sta dg,x
        inc tPF0
        inc tPF1
        inx
        dec tCol
        bne .md
        rts

; A new game: the van at the depot, nothing delivered, three lives.
NewGame:
        lda #1
        sta mode
        lda #0
        sta room
        sta blk
        sta stun
        sta skip
        sta score
        sta sndT
        lda #76
        sta vanX
        lda #43
        sta vanY
        lda #3
        sta vanF
        sta lives
        ldx level
        lda LevLen,x
        sta unitLen
        jsr NewRoom
        jsr Commit
        jmp Collect

; The shift is over: keep the score, and the best.
EndGame:
        lda #0
        sta mode
        sta fireUp
        lda score
        sta last
        cmp best
        bcc .nb
        sta best
.nb     rts

        include "title.inc"
Times5: .byte 0,5,10,15,20,25,30,35,40,45
TitleCol: .byte $1A,$1C,$1E,$2E,$3E  ; bottom row first
        .byte $C6,$C8,$CA,$CC,$CE  ; easy, in green
        .byte $16,$18,$1A,$1C,$1E  ; normal, in yellow
        .byte $36,$38,$3A,$3C,$3E  ; hard, in red
LevTop: .byte 9,14,19             ; each level's word in the title's tables
LevStop: .byte 4,9,14
LevLen: .byte 160,128,96          ; frames to a step of the clock at the start:
LevFloor: .byte 104,56,48         ; 53, 42 and 32 seconds a leg, down to 32, 16 and 13
TVan:   .byte $F8,$F4,$F4,$F4,$F8
LifeBits: .byte $00,$80,$A0,$A8

; In play, the picture draws the van, the car and the people where they are.
PlayDraw:
        ldx room
        stx droom
        ldy vanF
        lda vanX
        clc
        adc VanOff,y
        sta dX
        lda vanY
        sta dY
        lda carX
        sec
        sbc #1                  ; a double-width picture starts a dot late
        sta dCarX
        lda CarY,x
        sta dCarY
        lda CarCol,x
        sta dCarCol
        lda #<CarGfx
        sta dGfx
        lda #>CarGfx
        sta dGfx+1
        lda #$15                ; double width, and a missile 2 dots wide
        sta dNus1
        ldx #2
.pd     lda pedY,x
        sta dPed,x
        dex
        bpl .pd
        rts

; With the map up, it draws the four rooms as blocks, the van where it is
; among them, and a blinking parcel at the address.
MapDraw:
        lda #4
        sta droom
        lda #$FF
        sta dPed
        sta dPed+1
        sta dPed+2
        lda #0
        sta AUDV1
        ldx room
        lda vanX
        jsr Scale
        clc
        adc CellX,x
        sta dX
        lda vanY
        jsr Scale
        clc
        adc CellY,x
        sta dY
        ldx tgt
        ldy AddrRoom,x
        lda AddrX,x
        jsr Scale
        clc
        adc CellX,y
        sta dCarX
        lda AddrY,x
        jsr Scale
        clc
        adc CellY,y
        sta dCarY
        lda frame
        and #8
        bne .on
        lda #200                ; off the picture
        sta dCarY
.on     lda #<Parcel
        sta dGfx
        lda #>Parcel
        sta dGfx+1
        lda #$10
        sta dNus1
        lda #$0E
        sta dCarCol
        rts

; A room is 160 dots by 96 steps and its block on the map is 64 by 40,
; so a place in the room is scaled by three eighths.
Scale:  lsr
        lsr
        sta tCol
        lsr
        clc
        adc tCol
        rts

; Offer a new job: collect from an address other than the last one.
Collect:
        jsr Random
        and #7
        cmp tgt
        beq Collect
        sta tgt
        lda #0
        sta txtCol              ; a new line of text
        sta job
        lda #20
        sta time
        lda unitLen
        sta tick
        rts

; The parcel is aboard: deliver it to an address in another room.
Deliver:
        jsr Random
        and #7
        tax
        lda AddrRoom,x
        cmp room
        beq Deliver
        stx tgt
        lda #0
        sta txtCol
        lda #1
        sta job
        lda #20
        sta time
        lda unitLen
        sta tick
        rts

Random: lda rng
        eor frame               ; the player's timing stirs it
        bne .nz
        lda #$A7
.nz     lsr
        bcc .no
        eor #$B8
.no     sta rng
        rts

; Send the third person back to cross the road.
ResetCross:
        ldx room
        lda CrossX,x
        sta pedX+2
        lda #54
        sta pedY+2
        lda #$FF
        sta pedDir
        rts

; Put the van back where it last touched nothing.
Restore:
        ldx #3
.r      lda good,x
        sta room,x
        dex
        bpl .r
        rts

; A new room's car starts half a screen from the van, never at its edge.
; Its people start in the same places every time.
NewRoom:
        lda #24
        sta pedX
        lda #132
        sta pedX+1
        lda #54                 ; the top pavement
        sta pedY
        lda #40                 ; the bottom pavement
        sta pedY+1
        jsr ResetCross
        lda vanX
        clc
        adc #80
        jsr WrapX
        sta carX
        lda #0
        sta carWait
        rts

; Bring A back into 0-159 after adding or taking away a little.
WrapX:  cmp #160
        bcc .ok
        cmp #208
        bcs .neg
        sbc #159
        rts
.neg    adc #159
.ok     rts

; Put object X (0 the van, 1 the car) with its left edge at screen dot A.
        if <. > 224             ; keep the loop inside one page
        align 256
        endif
PosObj: clc
        adc PosFix,x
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
        if >.div != >.
        echo "The positioning loop crosses a page"
        err
        endif

; ------------------------------------------------------------------- pictures
; The positioning routine's offset, measured: players, then missiles and ball.
PosFix: .byte 3,3,4,4,4

VanLo:  .byte <VanUp,<VanDn,<VanLt,<VanRt
VanHi:  .byte >VanUp,>VanDn,>VanLt,>VanRt
VanSize: .byte 0,0,5,5
VanOff: .byte 0,0,$FD,$FD         ; keeps the van's middle still as it turns

; By room. Cars keep left: eastbound in the upper lane.
CarDX:  .byte 1,$FF,$FF,1
CarBack: .byte $F8,8,8,$F8
CarY:   .byte 50,42,42,50
CarCol: .byte $46,$AC,$0E,$C8
; The eight addresses, two to a room, each on road at the end of a side
; street or in a lane. Y is the step, 0 at the bottom.
AddrRoom: .byte 0,0,1,1,2,2,3,3
AddrX:  .byte 34,26,14,78,42,14,66,14
AddrY:  .byte 82,13,22,74,74,13,66,22  ; the first is a row lower than the arcade game's: its lane is shorter here
JobCol: .byte $1E,$C8             ; yellow to collect, green to deliver
HiBits: .byte $00,$80,$C0,$E0,$F0,$F8,$FC,$FE,$FF
LoBits: .byte $00,$01,$03,$07,$0F,$1F,$3F,$7F,$FF

; Where each room's block starts on the map. Rooms 2 and 3 are the top row.
CellX:  .byte 8,88,8,88
CellY:  .byte 4,4,52,52

CrossX: .byte 56,100,120,64       ; where the third person crosses

        org $FFE0
ToKernel:
        bit $FFF8
        jmp Kernel
        bit $FFF9
        jmp AfterTown
Boot:   bit $FFF9
        jmp Start
        org $FFFC
        .word Boot
        .word Boot
