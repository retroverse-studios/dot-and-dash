; Dot & Dash, the open-world game. Milestone 2: jobs in the town.
;
; Drive for the firm in a town of 10 rooms by 6. The line under the picture
; names an address to collect from, then one to deliver to. The bar along
; the top is the clock. A delivery pays by its distance and the time left.
; Hold fire for the map: the rooms found, the van's room blinking slowly and
; the address's room blinking fast, and the cash so far.
;
; Stick: drive. Fire, held: the map. Colour/B&W: night or day. Reset: start
; again.
;
; A room is kept as 60 bytes, three playfield bytes for each of its 20 rows.
; On entering a room the game copies them into the cartridge's 128 bytes of
; extra memory, and the drawing loop reads them from there. So one drawing
; loop serves every room, wherever in the cartridge the room is kept.

        processor 6502
        include "vcs.h"

        ifconst TESTSHIFT
SHIFT   = 400           ; a test build: a shift of seven seconds
        else
SHIFT   = $7000         ; a shift is eight minutes, in four parts of $1C00 frames
        endif
HALE    = 6             ; how many steps of notice before Sergeant Hale watches
FINE    = 5             ; what being pulled over costs
YTOP    = 87            ; the first step drawn
YBOT    = 8             ; and the last: 80 steps of two TV lines
VANH    = 10            ; the van's picture, in steps
CARH    = 4

; The cartridge's extra memory: written at one address, read at another.
RW      = $F000
RR      = $F080
rPF0    = RR            ; this room: 20 rows of each playfield byte
rPF1    = RR+20
rPF2    = RR+40
hmW     = RW            ; while the map is up the room's 60 bytes and 12 more
hmR     = RR            ; hold the map's roads: 36 for the roads across
vlW     = RW+36         ; and 36 for the roads down
vlR     = RR+36
mapW    = RW+72         ; the map: 6 rows of 6 playfield bytes, a block lit
mapR    = RR+72         ; for each room found
msgW    = RW+108        ; the text line's 12 letters, as places in Glyph
msgR    = RR+108
; Eight things kept in the extra memory's last bytes, to leave the console's
; own memory for the stack. They are read at these addresses and written
; 128 lower, so none of them can be changed with inc or dec.
shift   = RR+120        ; frames left of the shift, two bytes
delD    = RR+122        ; parcels delivered this shift, two decimal digits
lostD   = RR+123        ; and lost
fireW   = RR+124        ; bit 7 set: the button was up last frame. Bit 6: a plain parcel is aboard. Bits 4 and 5: how much of the key has been tapped. Low four bits: the jobs Pronto took this shift
jobD    = RR+125        ; rooms from where the leg began to its address
pay     = RR+126        ; the last delivery's pay, two decimal digits
src     = RR+127        ; the room the parcel was collected in
; Six more, where the map would keep roads down from the bottom row of the
; town. There are none, and the map no longer looks there.
bumps   = RR+66         ; cars and people bumped this shift, two decimal digits
heat    = RR+67         ; the police: low four bits how closely Hale watches, high four the fines
rival   = RR+68         ; high four bits: the shifts that beat Pronto. Low four: Mr Finch's trust
shifts  = RR+69         ; shifts worked, two decimal digits
clues   = RR+70         ; the old wire: a bit for each of eight things customers have said
wire    = RR+71         ; kept: bit 4 the office is open; bits 5 and 3 the copy book: 5 alone, aboard; 3 alone, given to Miss Tapper; both, to Sergeant Hale (given to Mr Finch, his trust is 15). Not kept: bit 7: this room has a door of the old wire; bit 6: not yet looked; bits 1 and 2: which; bit 0: the van has just come up by it, and it stays shut until the van leaves

        seg.u vars
        org $80
room    ds 1            ; 0-59: 10 times its row, plus its column
vanX    ds 1            ; left edge of the upright van's picture, 2-150
vanY    ds 1            ; bottom edge, in steps
vanF    ds 1            ; facing: 0 up, 1 down, 2 left, 3 right
good    ds 4            ; the last room, place and facing that touched nothing
blk     ds 1            ; the stick position that last hit something
rx      ds 1            ; the room's column, 0-9
ry      ds 1            ; and row, 0-5 from the top
dist    ds 1            ; its district, 0-3
todNow  ds 1            ; the colours to draw with: a part of the shift, 0-3
job     ds 1            ; parcels aboard: 0 going to collect, 1, or up to 3 in the lorry
tgt     ds 1            ; which address, 0-39
time    ds 1            ; what is left of the clock, 20 down to 0
tick    ds 1
unitLen ds 1            ; frames to one step of the clock
cash    ds 2            ; four decimal digits
rng     ds 1
tb0     ds 1            ; the clock's bar, as playfield
tb1     ds 1
tb2     ds 1
hudCol  ds 1
mapUp   ds 1            ; the map was up last frame
pend    ds 1            ; a new address is to be chosen: 1 to deliver to, 2 or 3 to collect from
lrow    ds 1            ; the map's roads are worked out a row a frame; $FF to start again
lcol    ds 1
sayQ    = lcol          ; while driving: a message to show after the picture
blV     ds 1            ; the map has the van's room's block turned over
blT     ds 1            ; and this address's room's block; $FF for none
msgId   ds 1            ; which message the line shows
msgT    ds 1            ; frames until it goes back to the count
carX    ds 1
carWait ds 1
stun    ds 1
sndT    ds 1
sndC    ds 1
sndF    ds 1
frame   ds 1
wX      ds 4            ; four people on the pavements. The two missiles show
wY      ds 4            ; two of them one frame and the other two the next
ballX   ds 1            ; the person crossing, or the address: the ball
ballY   ds 1
mp0     ds 2            ; where the picture looks up each missile's steps
mp1     ds 2
mpB     ds 2            ; and the ball's
pedDir  ds 1
bgCol   ds 1
dCarX   ds 1
vanCnt  ds 1
carCnt  ds 1
tCol    ds 1
dX      = tCol          ; before the picture: where to draw the van
tPF0    ds 1
tPF1    ds 1
tPF2    ds 1
colp    ds 2
vanP    ds 2
carP    ds 2
ptr     ds 2
txt     ds 30           ; the text line: six bytes across, five rows
txtCol  ds 1            ; the next byte across to make; 6 when the line is ready
txtRow  = tPF0          ; the text line borrows these while it is drawn
txtLine = tPF1
txtTmp  = tPF2
tod     ds 1            ; the part of the shift shown: 0 morning, 1 day, 2 dusk, 3 night
blend   ds 1            ; frames of the fade left, 0-63; its top two bits are the part before
wet     ds 1            ; 1 it is raining
slide   ds 1            ; dots the van will still slide on a wet road
lastJoy ds 1            ; the way the stick last pointed
alley   ds 1            ; bit 0, 1: that pavement's person is coming out of a lane
leave   ds 1            ; 1 this is the last job, 2 the shift is over, 3 Reset
keep                    ; from here on a new shift leaves memory alone
opt                     ; the options, in the order of their screen
optGame ds 1            ; 0 easy, 1 normal, 2 hard, 3 custom
optClock ds 1           ; 0 long, 1 normal, 2 short, 3 off
optMark ds 1            ; 0 the map marks the address's room, 1 it does not
optWx   ds 1            ; 0 dry, 1 changing, 2 wet
optTown ds 1            ; bit 0 set: no police. Bit 1 set: no Pronto
optLight ds 1           ; 0 the four parts of the shift, 1 day, 2 night
optSound ds 1           ; 0 on, 1 off
total   ds 2            ; pay over every shift since switching on, four digits
own     ds 1            ; what the firm has: bit 0-3 a district's permit, 4 the
                        ; scooter, 5 the lorry; bits 6-7 the vehicle taken out
        if . > $F9              ; the deepest calls use seven bytes of stack
        echo "Too many variables: the stack needs room"
        err
        endif

; Every bank carries the same few instructions at the same address. Touching
; $FFF4 to $FFFB brings in bank 0 to 7, and the new bank's copy carries on.
FarWalk   = $FF9C
ToMap     = $FFA6
ColdBoot  = $FFAC
ToTitle   = $FFB2
ToEnd     = $FFB8
GetName   = $FFBE
GetRoad   = $FFC7
ToKernel  = $FFD0
ToLogic   = $FFD6
Boot      = $FFDC
CopyRoom  = $FFE2
FarPay    = $FF92
Far6      = $FF82
ToLedger  = $FF8C
Far7      = $FF78

        mac STUB
        org {1}*$1000+$F78
        rorg $FF78
        bit $FFFB               ; Far7: bank 7 has the old wire's doors
        jsr Seven               ; and the rooms below the town
        bit $FFF5
        rts
        bit $FFFA               ; Far6: bank 6 works out the map's roads
        jsr Six
        bit $FFF5
        rts
        bit $FFFA               ; ToLedger: bank 6 draws the ledger
        jmp Ledger
        bit $FFF7               ; FarPay: bank 3 has the road distances and
        jsr Pay                 ; works out the pay
        bit $FFF5
        rts
        bit $FFFA               ; FarWalk: bank 6 moves the people on the
        jsr Walkers             ; pavements, and comes back
        bit $FFF5
        rts
        bit $FFF4               ; ToMap: bank 0 draws the map too
        jmp MapDraw
        bit $FFF9               ; ColdBoot: bank 5 has the title, the options
        jmp Cold                ; and the end of the shift
        bit $FFF9               ; ToTitle
        jmp Title
        bit $FFF9               ; ToEnd
        jmp EndShift
        bit $FFF8               ; GetName: bank 4 has the addresses' names.
        lda (ptr),y             ; Fetch one byte
        bit $FFF5
        rts
        bit $FFF7               ; GetRoad: bank 3 has the road distances
        lda (ptr),y
        bit $FFF5
        rts
        bit $FFF4               ; ToKernel: bank 0 draws the town
        jmp Kernel
        bit $FFF5               ; ToLogic: bank 1 has the rules
        jmp AfterTown
        bit $FFF5               ; Boot: bank 1 starts a shift
        jmp Start
        bit $FFF6               ; CopyRoom: bank 2 has the rooms. Copy
        lda (ptr),y             ; bytes Y down to 0 into the extra memory
        sta RW,y
        dey
        bpl .-6
        bit $FFF5
        rts
        org {1}*$1000+$FFC
        rorg $FFFC
        .word ColdBoot
        .word ColdBoot
        endm

; Is the job's address in this room? Leaves X as the address. A test build
; made with TESTJOB says yes in every room and stands the address on the
; main road, so a scripted drive can collect and deliver.
        mac INROOM
        ldx tgt
        ifconst TESTJOB
        lda room                ; any room of the town, but not below it
        and #$40
        else
        lda AddrRoom,x
        cmp room
        endif
        endm

        mac BANK
        seg bank{1}
        org {1}*$1000
        rorg $F000
        ds 256,$FF              ; the extra memory answers here, not the ROM
        endm

; ===================================================================== bank 0
        BANK 0
        include "colours.inc"
; Below the town: rock, the old wire in copper along the roof of the
; passage, and a white ladder. Looked up by step, 8 to 87, from the bottom.
        align 256
TunData:
        repeat 4
        .byte $04,$04,$04,$04,$02,$02,$02,$02
        repend
        ds 16,$02               ; where the unseen car runs: one colour
        ds 20,$0E               ; the passage: nothing is drawn but the ladder
        ds 4,$26                ; the wire
        .byte $02,$02,$02,$02,$04,$04,$04,$04
TunCol  = TunData-8

        align 256
; Each step works out what to show, then shows it at the start of a line, so
; nothing changes part way across the screen.
Kernel:
        ldy #YTOP
KCompute:
        ldx RowOf,y             ; the room's row for this step
        lda rPF0,x
        sta tPF0
        lda rPF1,x
        sta tPF1
        lda rPF2,x
        sta tPF2
        lda (colp),y
        sta tCol
        sta WSYNC               ; the step's second line starts
        ldx #ENABL              ; each php below writes "is this its step?"
        txs                     ; to the ball, then missile 1, then missile 0
        lda (mpB),y
        php
        lda (mp1),y             ; a table has a nought at each step a
        php                     ; missile shows on
        lda (mp0),y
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
        lda #0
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

; Bottom row first.
VanUp:  .byte $7E,$7E,$7E,$7E,$7E,$7E,$7E,$42,$7E,$3C
VanDn:  .byte $3C,$7E,$42,$7E,$7E,$7E,$7E,$7E,$7E,$7E
VanRt:  .byte 0,0,$F8,$F4,$F4,$F4,$F8,0,0,0
VanLt:  .byte 0,0,$7C,$BC,$BC,$BC,$7C,0,0,0
CarGfx: .byte $78,$B4,$B4,$78
ScUp:   .byte $18,$3C,$3C,$18,$7E,$18,0,0,0,0
ScDn:   .byte $18,$7E,$18,$3C,$3C,$18,0,0,0,0
ScRt:   .byte 0,0,$68,$FC,$68,0,0,0,0,0
ScLt:   .byte 0,0,$58,$FC,$58,0,0,0,0,0
LoUp:   .byte $FF,$FF,$FF,$FF,$FF,$FF,$7E,$FF,$BD,$7E
LoDn:   .byte $7E,$BD,$FF,$7E,$FF,$FF,$FF,$FF,$FF,$FF
LoRt:   .byte 0,$F6,$F7,$F5,$F5,$F5,$F7,$F6,0,0
LoLt:   .byte 0,$6F,$EF,$AF,$AF,$AF,$EF,$6F,0,0
; The steps a missile shows on, looked up by the picture. For a person the
; pointer is set so that the two noughts fall on the person's two steps. For
; rain the noughts come round every eight steps, and the pointer creeps.
        align 256
PeopleT:
        ds 96,1
        .byte 0,0
        ds 96,1
        align 256
RainT:
        repeat 14
        .byte 0,0,1,1,1,1,1,1
        repend

; -------------------------------------------------------------------- the map
; Bank 1 works out the blocks and the roads; this draws them.
MapDraw:
.mwait  lda INTIM
        bne .mwait
        sta WSYNC
        lda #0
        sta VBLANK
        sta COLUBK
        lda #2                  ; no mirror; halves in the players' colours
        sta CTRLPF
        ldx #MAPTOP
.mt     sta WSYNC
        dex
        bne .mt
        jsr MapEdge             ; a line along the top of the town
        ldx #0
.mrow   ldy #0
        cpx #18
        bcc .mcol
        ldy #2
.mcol   lda DistCol,y
        sta COLUP0
        lda DistCol+1,y
        sta COLUP1
; Each room is eight TV lines: the middle two also show the road to the
; rooms beside it. Then five lines of the roads down, and one of nothing.
        ldy #3
.ml1 sta WSYNC
        lda mapR,x
        sta PF0
        lda mapR+1,x
        sta PF1
        lda mapR+2,x
        sta PF2
        nop
        nop
        nop
        lda mapR+3,x            ; the right half, once the left has gone by
        sta PF0
        lda mapR+4,x
        sta PF1
        nop
        nop
        lda mapR+5,x
        sta PF2
        dey
        bne .ml1
        ldy #2
.ml2 sta WSYNC
        lda hmR,x
        sta PF0
        lda hmR+1,x
        sta PF1
        lda hmR+2,x
        sta PF2
        nop
        nop
        nop
        lda hmR+3,x            ; the right half, once the left has gone by
        sta PF0
        lda hmR+4,x
        sta PF1
        nop
        nop
        lda hmR+5,x
        sta PF2
        dey
        bne .ml2
        ldy #3
.ml3 sta WSYNC
        lda mapR,x
        sta PF0
        lda mapR+1,x
        sta PF1
        lda mapR+2,x
        sta PF2
        nop
        nop
        nop
        lda mapR+3,x            ; the right half, once the left has gone by
        sta PF0
        lda mapR+4,x
        sta PF1
        nop
        nop
        lda mapR+5,x
        sta PF2
        dey
        bne .ml3
        cpx #30                 ; no roads lead down from the bottom row
        beq .mlast
        ldy #5
.ml4 sta WSYNC
        lda vlR,x
        sta PF0
        lda vlR+1,x
        sta PF1
        lda vlR+2,x
        sta PF2
        nop
        nop
        nop
        lda vlR+3,x            ; the right half, once the left has gone by
        sta PF0
        lda vlR+4,x
        sta PF1
        nop
        nop
        lda vlR+5,x
        sta PF2
        dey
        bne .ml4
        sta WSYNC
        lda #0
        sta PF0
        sta PF1
        sta PF2
        txa
        clc
        adc #6
        tax
        cpx #36
        beq .mend
        jmp .mrow
.mlast  sta WSYNC
        lda #0
        sta PF0
        sta PF1
        sta PF2
        ldy #5
.ml5    sta WSYNC
        dey
        bne .ml5
.mend
        jsr MapEdge             ; a line along the bottom
        lda #$31
        sta CTRLPF
        ldx #MAPBOT
.mb     sta WSYNC
        dex
        bne .mb
        jmp ToLogic
MAPTOP  = 34                    ; set by measuring
MAPBOT  = 52

; A grey line the width of the town, then a gap: six TV lines.
MapEdge:
        sta WSYNC
        lda #$04
        sta COLUP0
        sta COLUP1
        lda #$F0
        sta PF0
        lda #$FF
        sta PF1
        sta PF2
        sta WSYNC
        sta WSYNC
        lda #0
        sta PF0
        sta PF1
        sta PF2
        sta WSYNC
        sta WSYNC
        sta WSYNC
        rts

DistCol: .byte $5A,$9A,$2A,$CA    ; the districts on the map
        STUB 0

; ===================================================================== bank 1
        BANK 1
; The two routines whose loops must each stay inside one page of memory
; come first, where they need no padding.
        subroutine
TEXTX   = 58                    ; the line's left edge
        if <. > 130             ; keep the loop below inside one page. The
        align 256               ; padding goes here, before the routine,
        endif                   ; where nothing runs into it
AfterTown:
        sta WSYNC
        lda #0
        sta COLUBK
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
        jmp Late                ; and back to LateDone: a jump, to spare the stack
LateDone:
        jsr NextJob
        ldx #6                  ; the line's letters are made in bank 6
        jsr Far6
        jmp Overscan
TOVER   = 33                    ; set by measuring

; Put object X with its left edge at screen dot A.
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

        subroutine
        include "lists.inc"

Start:
        sei
        cld
        ldx #$FF
        txs
        lda #2                  ; getting ready takes a while, so it is given
        sta WSYNC               ; a dark frame of its own
        sta VBLANK
        sta VSYNC
        sta WSYNC
        sta WSYNC
        sta WSYNC
        lda #0
        sta VSYNC
        lda #19
        sta T1024T
        lda #0
        ldx #keep-1-$80         ; the options and the total are kept
.clr    sta $80,x
        dex
        bpl .clr
        lda #<SHIFT
        sta shift-128
        lda #>SHIFT
        sta shift+1-128
        lda #0
        sta delD-128
        sta lostD-128
        lda #$FF                ; no part of the day shown yet
        sta tod
        jsr TimeOfDay
        sta todNow
        lda optWx               ; WET: raining from the start
        lsr
        sta wet
        ldx #35                 ; no room found yet
.cm     sta mapW,x
        dex
        bpl .cm
        ifconst TESTWIRE
        lda #$FF                ; a test build: every clue heard
        sta clues-128
        endif
        ifconst TESTFULL
        ldx #35                 ; a test build: every room found
.cf     lda #$70
        sta mapW-2,x
        sta mapW-5,x
        lda #$EE
        sta mapW-1,x
        sta mapW-4,x
        lda #$77
        sta mapW,x
        sta mapW-3,x
        txa
        sec
        sbc #6
        tax
        bpl .cf
        lda #0
        endif
        lda #STARTX
        sta rx
        lda #STARTY
        sta ry
        lda #STARTY*10+STARTX
        sta room
        ifconst TESTBOOK
        lda #$30                ; a test build: the office open, the book aboard
        sta wire-128
        lda #TESTBOOK           ; and Mr Finch's trust
        sta rival-128
        endif
        lda wire                ; the depot's room has no door
        and #$38
        sta wire-128
        lda #0
        sta carWait
        lda #$FF                ; so the first room names its district
        sta dist
        lda #76
        sta vanX
        lda #43
        sta vanY
        lda #3
        sta vanF
        lda #$A7
        sta rng
        lda #$FF
        sta blT
        jsr NewRoom
        jsr Commit
        jsr PickGet
        jsr SayJob
        lda #$FF                ; the district's name comes first
        sta dist
        jsr NewRoom
.sw     lda INTIM               ; the rest of the dark frame
        bne .sw
        ldx #SGAP
.sg     sta WSYNC
        dex
        bne .sg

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
        ldx #3                  ; Reset: back to the title
        stx leave
.noreset
        lsr
        bcs .nosel
        ldx leave               ; Select: knock off early
        cpx #2
        bcs .nosel
        ldx #2
        stx leave
.nosel
        lda INPT4               ; a press of the button opens the map, and
        eor fireW               ; another closes it
        and #$80
        beq .nofire
        eor fireW               ; the button's bit turned over, the rest kept
        sta fireW-128
        ldx #4                  ; at the office door below, the button is
        jsr Far7                ; a telegraph key: bank 7 says if it was
        cmp #0
        bne .nofire
        bit fireW
        bmi .nofire             ; the button was let go
        lda mapUp
        bne .shut
        inc mapUp
        lda #$FF                ; the roads are drawn afresh
        sta lrow
        ldx #0
        stx msgT
        jsr Say
.nofire lda mapUp
        beq .play2
        cmp #2                  ; the ledger's pages come after the map
        bcc .mapgo
        jmp ToLedger
.mapgo  jmp MapFrame
.shut   lda #0
        sta mapUp
        sta msgT
        jsr Unblink
        bit room                ; the map used the room's memory: fetch
        bvc .rtown              ; the room again, or make it if it is below
        ldx #2
        jsr Far7
        jmp .rdone
.rtown  ldx room
        lda RoomLo,x
        sta ptr
        lda RoomHi,x
        sta ptr+1
        ldy #59
        jsr CopyRoom
.rdone  lda #0
        sta sayQ
        lda #1                  ; the job's line comes back next frame:
        sta msgT                ; there is no time left in this one
        sta CXCLR
        jmp .pdone              ; nor for driving or the people
.play2

        jmp .touch
; A bump: bank 6 counts it and tells the police.
Bump:   ldx #1
        jmp Far6
.touch
; Did the last picture show the van touching something?
        bit CXP0FB
        bpl .nowall
        jmp .wall
.nowall bvs .ball
        ifconst TESTWIRE
        jmp .clean              ; a test build: cars and people are not felt
        endif
        lda wet                 ; in the rain the missiles are raindrops
        bne .nomis
        bit CXM0P
        bvs .ped2
        bit CXM1P
        bmi .ped2
.nomis  bit CXPPMM
        bmi .carhit
        jmp .clean
.carhit
        lda #60                 ; the car backs off and waits
        sta carWait
        lda #20                 ; and the van sits still a moment
        sta stun
        lda #15
        sta sndT
        lda room
        and #3
        tax
        lda carX
        clc
        adc CarBack,x
        jsr WrapX
        sta carX
        lda #8
        sta sndC
        lda #20
        sta sndF
        jsr Bump
        jsr Restore
        jmp .moved
.ball
        INROOM
        bne .ped
        jsr JobDone
        jmp .pdone              ; that takes the frame's time: no driving,
                                ; and the people wait
.ped    lda pedDir              ; a door or a ladder: bank 7 moves the van
        bne .ped2               ; down or up, and the new room is fetched
        ldx #1
        jsr Far7
        jsr NewRoom
        jsr Commit
        jmp .pdone
.ped2   lda stun                ; the van gives way: it cannot move while
        bne .still              ; it touches a person
        lda #10
        sta sndT
        lda #4
        sta sndC
        lda #20
        sta sndF
        lda #6
        sta stun
        jsr Bump
        jmp .pback
.still  cmp #6                  ; pulled over, the wait is not cut short
        bcs .pback
        lda #6
        sta stun
.pback  jsr Restore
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
        ldx wet                 ; on a wet road the van slides on a little
        beq .grip
        cmp #$F0
        bne .held
        ldx slide
        beq .grip
        dec slide
        lda lastJoy
        bne .grip
.held   sta lastJoy
        ldx #5
        stx slide
.grip   cmp blk
        bne .steer
        jmp .moved
.steer  sta tPF1
        ldx #0
        stx tPF2                ; extra dots to move this frame
        bit own                 ; bit 6 the scooter, bit 7 the lorry
        bvc .notsc
        lda frame               ; the scooter moves twice every other frame
        lsr
        bcc .vgo
        inc tPF2
        bne .vgo
.notsc  bpl .vgo
        lda frame               ; the lorry rests one frame in four
        and #3
        bne .vgo
        jmp .moved
.vgo    lda tPF1
.again  ldx #0
        stx blk
        asl
        bcs .notr
        jmp .right
.notr   asl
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
        bne .mv
        lda ry
        beq .limU
        dec ry
        lda room
        sec
        sbc #10
        sta room
        lda #YBOT
        sta vanY
        jmp .entered
.limU   dec vanY
        jmp .limit
.down   lda #1
        sta vanF
        dec vanY
        lda vanY
        cmp #YBOT-1
        bne .mv
        lda ry
        cmp #5
        beq .limD
        inc ry
        lda room
        clc
        adc #10
        sta room
        lda #YTOP+1-VANH
        sta vanY
        jmp .entered
.limD   inc vanY
        jmp .limit
.mv     lda tPF2
        beq .mv2
        dec tPF2
        lda vanX                ; not at a room's edge: a new room takes a
        cmp #2                  ; frame's time to itself
        beq .mv2
        cmp #150
        beq .mv2
        lda vanY
        cmp #YBOT
        beq .mv2
        cmp #YTOP+1-VANH
        beq .mv2
        lda tPF1
        jmp .again
.mv2    jmp .moved
.left   lda #2
        sta vanF
        dec vanX
        lda vanX
        cmp #1
        bne .mv
        lda room                ; the passage's end
        cmp #TUN0
        beq .limL
        bit room                ; below, the map keeps the door's room
        bvs .ltun
        lda rx
        beq .limL
        dec rx
.ltun   dec room
        lda #150
        sta vanX
        jmp .entered
.limL   inc vanX
        jmp .limit
.right  lda #3
        sta vanF
        inc vanX
        lda vanX
        cmp #151
        bne .mv
        lda room
        cmp #OFFICE
        beq .limR
        cmp #TUNZ               ; the passage's east end: the office door
        bne .east
        lda wire
        and #$10
        beq .limR
.east   bit room
        bvs .rtun
        lda rx
        cmp #9
        beq .limR
        inc rx
.rtun   inc room
        lda #2
        sta vanX
        jmp .entered
.limR   dec vanX
.limit  lda #120                ; the edge of town: the road goes on, the
        sta msgT                ; van does not. Below, the roof has fallen
        ldx #1
        bit room
        bvc .lim1
        ldx #37                 ; CAVED IN
        lda room
        eor #TUNZ
        bne .lim1
        lda vanX
        bpl .lim1               ; the west side of that room
        ldx #38                 ; A SHUT DOOR
.lim1   cpx msgId
        beq .moved
        jsr Say
        jmp .moved
.entered
        lda wire                ; has this room a door of the old wire?
        and #$38                ; Asked next frame: this one is full. And a
        ora #$40                ; door the van came up by opens again
        sta wire-128
        jsr NewRoom
        jsr Commit
        lda #1                  ; the car waits a frame too
        sta carWait
        jmp .pdone              ; a new room takes the frame's time: the people wait

.moved  bit CXP1FB              ; the car waits for the person crossing
        bvc .nowait
        lda carWait
        bne .nowait
        lda #8
        sta carWait
.nowait
        bit room                ; below the town there are no people, and
        bvs .door               ; the ball is a ladder; in a room with a
        bit wire                ; door it is the door, which the third
        bvc .asked              ; person gives way to. Bank 7 places it.
        ldx #3                  ; a new room: has it a door?
        jsr Far7
        jmp .pdone
.asked  bpl .people
        ldx #0
        jsr Far7
        jmp .people
.door   ldx #0
        jsr Far7
        jmp .pdone
.people
; People. Two walk the pavements of the main road, one each way, and the
; third crosses it and comes back.
        lda frame               ; the pair of people, or drops, shown this frame
        and #1
        asl
        tax
        lda wet
        beq .dryp
        jsr Rnd                 ; rain: each time a pair of drops is shown it
        and #$7F                ; has moved along
        adc #16
        sta wX,x
        jsr Rnd
        and #$7F
        adc #16
        sta wX+1,x
        bne .p2
.dryp   lda frame               ; one of the four people walks each frame
        and #3
        tax
        jsr FarWalk
.p2
        INROOM
        beq .pdone
        lda frame
        and #7
        bne .pdone
        lda ballY
        clc
        adc pedDir
        sta ballY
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
        lda pend
        bne .noaddr
        INROOM
        bne .noaddr
        ifconst TESTJOB
        lda #110
        else
        lda AddrX,x
        endif
        sta ballX
        lda frame
        and #8
        beq .hide
        ifconst TESTJOB
        lda #46
        else
        lda AddrY,x
        endif
        .byte $2C
.hide   lda #$FF
        sta ballY
        lda frame
        and #$3C
        bne .noaddr
        lda #5
        .byte $2C
.noaddr lda #0
        ldx #4
        ldy #7
        cmp #0
        bne .pset
        ldy wet                 ; no ping: the rain's hiss, if it is raining
        beq .pset
        lda #2
        ldx #8
        ldy #$1F
.pset   stx AUDC1
        sty AUDF1
        ldy optSound
        beq .snd1
        lda #0
.snd1   sta AUDV1

        lda carWait
        beq .go
        dec carWait
        jmp .cardone
.go     lda room
        and #3
        tax
        lda carX
        clc
        adc CarDX,x
        jsr WrapX
        sta carX
.cardone

; This district's colours, by night or by day.
        lda todNow              ; the part of the shift to show
        tax
        asl
        asl
        ora dist
        tay
        lda ColLo,y
        sta colp
        lda ColHi,y
        sta colp+1
        lda SkyCol,x
.sky    sta bgCol
        bit room                ; below the town: its own colours
        bvc .ctown
        lda #<TunCol
        sta colp
        lda #>TunCol
        sta colp+1
        lda #0
        sta bgCol
.ctown

; The van's picture for its facing, placed so that step Y reads the right row.
        lda own                 ; four times the vehicle, and its facing
        lsr
        lsr
        lsr
        lsr
        and #$0C
        ora vanF
        tay
        sec
        lda VanLo,y
        sbc vanY
        sta vanP
        lda VanHi,y
        sbc #0
        sta vanP+1
        lda VanSize,y
        ora #$10                ; missiles 2 dots wide
        sta NUSIZ0
        sec
        lda #YTOP+1
        sbc vanY
        sta vanCnt
        lda vanX
        clc
        adc VanOff,y
        sta dX

        lda room
        and #3
        tax
        sec
        lda #<CarGfx
        sbc CarY,x
        sta carP
        lda #>CarGfx
        sbc #0
        sta carP+1
        sec
        lda #YTOP+1
        sbc CarY,x
        sta carCnt
        lda #$15                ; double width, and a missile 2 dots wide
        sta NUSIZ1
        lda carX
        sec
        sbc #1                  ; a double-width picture starts a dot late
        sta dCarX

        lda #$1E                ; a yellow van
        sta COLUP0
        INROOM                  ; mirror the playfield. The ball is 8 dots
        beq .wide               ; wide as an address or a door and 2 as a
        lda pedDir              ; person. A door does not walk.
        beq .wide
        lda #$11
        .byte $2C
.wide   lda #$31
        sta CTRLPF

        lda sndT
        beq .quiet
        dec sndT
.quiet  ldy optSound
        beq .snd0
        lda #0
.snd0   sta AUDV0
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
        lda frame               ; this frame's pair on the missiles
        and #1
        asl
        tay
        lda wet
        bne .rainp
        lda #96
        sec
        sbc wY,y
        sta mp0
        lda #96
        sec
        sbc wY+1,y
        sta mp1
        lda #>PeopleT
        bne .mph
.rainp  lda frame
        asl
        adc frame
        and #7
        sta mp0
        eor #4
        sta mp1
        lda #>RainT
.mph    sta mp0+1
        sta mp1+1
        lda #96                 ; the person crossing, or the address, is
        sec                     ; two steps tall like the rest
        sbc ballY
        sta mpB
        lda #>PeopleT
        sta mpB+1
        lda wX,y
        ldx #2
        jsr PosObj
        lda wX+1,y
        ldx #3
        jsr PosObj
        lda ballX
        ldx #4
        jsr PosObj
        sta WSYNC
        sta HMOVE
        sta CXCLR

.wait   lda INTIM
        bne .wait
        sta WSYNC
        lda #0
        sta VBLANK
        sta COLUBK
        lda hudCol              ; the clock, three TV lines deep
        sta COLUPF
        lda tb0
        sta PF0
        lda tb1
        sta PF1
        lda tb2
        sta PF2
        sta WSYNC
        sta WSYNC
        sta WSYNC
        lda #0
        sta PF0
        sta PF1
        sta PF2
        lda shift+1             ; the shift's bar, two TV lines deep: what is
        lsr                     ; left of the eight minutes, in the colour of
        lsr                     ; how closely the police are watching
        lsr
        sta tPF0
        lsr
        lsr
        sec
        adc tPF0
        tay
        lda heat
        and #$0F
        tax
        lda HeatCol,x
        sta WSYNC
        sta COLUPF
        lda Bar0,y
        sta PF0
        lda Bar1,y
        sta PF1
        lda Bar2,y
        sta PF2
        sta WSYNC
        sta WSYNC
        lda #0
        sta PF0
        sta PF1
        sta PF2
        ldx #TOPGAP-6
.tg     sta WSYNC
        dex
        bne .tg
        lda bgCol
        sta COLUBK
        jmp ToKernel
SGAP    = 16                    ; set by measuring
TOPGAP  = 20                    ; set by measuring

Overscan:
.owait  lda INTIM
        bne .owait
        lda leave
        cmp #2
        bcs .out
        jmp Frame
.out    bne .outT
        jmp ToEnd
.outT   jmp ToTitle

; -------------------------------------------------------------------- the map
; A block for each room found, 10 across and 6 down. The left half of the
; screen takes player 0's colour and the right half player 1's, so the four
; districts show in their own colours. The van's room blinks.
MapFrame:
        lda #0
        sta AUDV0
        sta AUDV1
        sta CXCLR
        jsr Blink
        jmp ToMap               ; bank 0 draws it

; Turn the van's room's block over on every other third of a second, and
; the address's room twice as fast, found or not: the firm knows where the
; address is even if the driver has never been there. Done before the
; picture starts; Unblink puts the blocks back as they were.
Blink:  jsr Unblink
        ldx #0
        jsr Far6                ; the roads, and the stick: bank 6
        lda frame
        and #16
        beq .nb1
        inc blV
        ldx ry
        ldy rx
        jsr Flip
.nb1    lda optMark
        bne .nb2
        lda frame
        and #8
        beq .nb2
        ldx tgt
        stx blT
        ldy AddrCol,x
        lda AddrRow,x
        tax
        jsr Flip
.nb2    rts
Unblink:
        lda blV
        beq .ub1
        lda #0
        sta blV
        ldx ry
        ldy rx
        jsr Flip
.ub1    ldx blT
        bmi .ub2
        lda #$FF
        sta blT
        ldy AddrCol,x
        lda AddrRow,x
        tax
        jsr Flip
.ub2    rts
; The block of the room in row X, column Y.
Flip:   lda Times6,x
        clc
        adc MapByte,y
        tax
        lda mapR,x
        eor MapMask,y
        sta mapW,x
        lda hmR,x
        eor MapMask,y
        sta hmW,x
        rts

; ----------------------------------------------------------------------- jobs
; The clock. When it runs out the parcel is lost and another job is offered.
Clock:  ldy optClock
        cpy #3                  ; OFF
        beq .ck
        cpy #0                  ; LONG: one frame in four does not count
        bne .cgo
        lda frame
        and #3
        beq .ck
.cgo    dec tick
        bne .ck
        lda unitLen
        sta tick
        dec time
        bne .ck
        ldx #7                  ; TOO LATE with a parcel aboard. With none,
        lda job                 ; the rival firm collected it: PRONTO FIRST
        bne .late
        lda optTown             ; unless Pronto is switched off, or Sergeant
        and #2                  ; Hale has shut it: then the parcel waits
        bne .pwait
        lda wire
        and #$28
        cmp #$28
        bne .pron
.pwait   lda #20
        sta time
        rts
.pron   ldx #18
.late   jsr Say
        lda #120
        sta msgT
        ldx #6                  ; bank 7 counts it and makes the sound
        jsr Far7
        lda #3                  ; the next job is chosen after the picture
        sta pend
.ck     rts

; The van has run onto the address. Choosing the next one takes a while,
; so it waits until the picture has been drawn (see NextJob).
JobDone:
        lda rng                 ; the player's timing stirs the dice
        eor frame
        bne .jd0
        lda #$A7
.jd0    sta rng
        lda #$FF                ; the address is gone at once
        sta ballY
        lda job
        bne .deliv
        ldx #4                  ; was it one of Mr Finch's? Bank 6
        jsr Far6
        lda #1
        sta pend
        lda #10
        bne .jsnd
.deliv  ldx tgt
        ldy AddrRoom,x
        jsr FarPay
        ldx #5                  ; Mr Finch pays double: bank 6
        jsr Far6
        sed
        clc
        lda delD
        adc #1
        sta delD-128
        cld
        ldx tPF0                ; PAID, or what the customer said: bank 6 chose
        jsr Say
        lda #120
        sta msgT
        dec job                 ; the lorry has more aboard: the next drop
        beq .empty
        lda #1
        .byte $2C
.empty  lda #2
        sta pend
        lda #5
.jsnd   sta sndF
        lda #4
        sta sndC
        lda #15
        sta sndT
        ldx #5                  ; has the copy book come to someone who wants it?
        jmp Far7                ; Bank 7.

; After the picture: choose the address that was asked for.
NextJob:
        lda txtCol              ; not while the line's letters are being
        cmp #6                  ; made: that takes its own time
        bcc .nj
        lda pend
        beq .nj
        cmp #1
        bne .njg
        jsr PickDrop            ; collected: say where it goes, next frame.
        lda msgId               ; After a lorry's drop PAID stays up first,
        cmp #6                  ; and so do PLAIN PARCEL and the police's
        beq .njd                ; lines, which are numbers 16 and up
        cmp #16
        bcs .njd
        lda #1
        sta msgT
        jmp .njd
.njg    lda leave               ; that was the last job
        beq .njp
        lda #2
        sta leave
.njp    jsr PickGet             ; the line says so when its message is over
.njd    lda mapUp               ; the map is up: its roads are drawn afresh
        beq .njm
        lda #$FF
        sta lrow
.njm    lda #0
        sta pend
        jsr ResetCross
.nj     rts

; Choose the next address. It is never in the van's room, and at first it
; is near: within 2 rooms, then one more for every two deliveries. It is in
; a district the firm holds a permit for. Six throws of the dice at most; if
; none will do, the next address in that district.
PickGet:
        lda #0
        beq Pick
PickDrop:
        lda job
        bne .pick               ; the lorry's next drop
        lda #1
        bit own                 ; bit 7: the lorry collects three parcels
        bpl Pick
        lda #3
Pick:   sta job
.pick   lda room
        sta src-128
        lda #7                  ; six throws
        sta tPF0
        lda frame               ; a district the firm holds a permit for:
        eor rng                 ; this one, or the next that it does hold
        and #3
        tay
.hd     lda DBit,y
        and own
        bne .try
        iny
        tya
        and #3
        tay
        bpl .hd
.try    dec tPF0
        beq .list
        lda rng
        lsr
        bcc .rn
        eor #$B8
.rn     sta rng
        and #15                 ; one of the district's ten addresses
        cmp #10
        bcc .ten
        sbc #6
.ten    clc
        adc Times10,y
        tax
        cpx tgt
        beq .try
        jsr Dist
        beq .try
        sta jobD-128
        lda delD                ; longer drives as the shift goes on
        lsr
        clc
        adc #2
        cmp jobD
        bcc .try
        bcs .take
.next   inx                     ; the next address in that district
        txa
        cmp Times10+1,y
        bcc .n40
        ldx Times10,y
.n40    cpx tgt
        beq .next
.list   jsr Dist
        beq .next
        sta jobD-128
.take   lda job                 ; with the Docks open, one collection in four
        bne .tk                 ; is from Pier 3, where Mr Finch does business
        lda own
        and #2
        beq .tk
        lda rng
        and #3
        bne .tk
        lda room
        cmp #PIER3R
        beq .tk
        ldx #PIER3
        jsr Dist
        sta jobD-128
.tk     stx tgt
        lda jobD                ; the clock: longer for a longer trip
        cmp #9
        bcc .len
        lda #8
.len    tay
        lda ClockLen,y
        ldx optClock
        cpx #2                  ; SHORT: a quarter off
        bne .lset
        sta tPF1
        lsr
        lsr
        eor #$FF
        sec
        adc tPF1
.lset   sta unitLen
        sta tick
        lda #20
        sta time
        rts

DBit:   .byte 1,2,4,8

; How many rooms across and down, added, from the van to address X.
Dist:   lda AddrCol,x
        sec
        sbc rx
        bcs .dx
        eor #$FF
        adc #1
.dx     sta tPF1
        lda AddrRow,x
        sec
        sbc ry
        bcs .dy
        eor #$FF
        adc #1
.dy     clc
        adc tPF1
        rts

; Work that can wait until the picture has been drawn, so the time before
; the picture is left for driving and for fetching a new room: the shift's
; time, the line's message, the clock, the weather and the time of day.
Late:
        lda mapUp               ; the map borrows this byte while it is up
        bne .noq
        ldx sayQ                ; a district's name is waiting to be shown
        beq .noq
        lda #0
        sta sayQ
        jsr Say
        lda #150
        sta msgT
.noq
        lda shift               ; the shift runs down
        ora shift+1
        beq .shx
        ldx shift
        bne .shl
        ldy shift+1
        dey
        sty shift+1-128
.shl    dex
        stx shift-128
        txa
        ora shift+1
        bne .shx
        lda job                 ; time: a parcel aboard is still delivered
        bne .last
        lda #2
        sta leave
        bne .shx
.last   lda #1
        sta leave
        ldx #10                 ; LAST JOB
        jsr Say
        lda #120
        sta msgT
.shx
        lda msgT                ; a message goes back to the count
        beq .nomsg
        dec msgT
        bne .nomsg
        lda msgId               ; the first half of something a customer
        cmp #20                 ; said: now the second half
        bcc .sj
        cmp #36
        bcs .sj
        lsr
        bcs .sj
        ldx msgId
        inx
        jsr Say
        lda #120
        sta msgT
        bne .nomsg
.sj     jsr SayJob
.nomsg  jsr Clock
        jsr Weather
        jsr TimeOfDay
        sta todNow
; The clock's bar: it shrinks to the middle.
        ldy time
        lda Bar2,y
        sta tb2
        lda Bar1,y
        sta tb1
        lda Bar0,y
        sta tb0
        lda frame               ; a clean drive: Hale looks away, a step
        bne .cool               ; every four seconds. Never, once Mr Finch
        lda rival               ; has the copy book
        and #$0F
        cmp #15
        beq .cool
        lda heat
        and #$0F
        beq .cool
        ldx heat
        dex
        stx heat-128
.cool
        ldy job
        lda JobCol,y
        ldy time
        cpy #5
        bcs .hc
        lda #$44                ; red when time is short
.hc     sta hudCol
        ldx #2                  ; whose car is on the road: bank 6 sets its
        jsr Far6                ; colour, for the next picture

        jmp LateDone

        subroutine
; The two people back on their pavements.
Pavements:
        lda #54                 ; the top pavement
        sta wY
        sta wY+2
        lda #40                 ; the bottom pavement
        sta wY+1
        sta wY+3
        lda #0
        sta alley
        rts

; A random number.
Rnd:    lda rng
        lsr
        bcc .rnd
        eor #$B8
.rnd    sta rng
        rts

; Which part of the shift to show: 0 morning, 1 day, 2 dusk, 3 night. The
; LIGHT option can hold it at day or night, and the Colour/B&W switch turns
; any of them to its opposite. A change fades in over a second, by showing
; the old colours on fewer and fewer frames, and the line names it.
TimeOfDay:
        ldy optLight
        lda LightT,y
        bpl .tset
        ifconst TESTCYCLE
        lda shift               ; a test build: a part every second or so
        else
        lda shift+1
        endif
        ldy #0
        cmp #$54
        bcs .tpart
        iny
        cmp #$38
        bcs .tpart
        iny
        cmp #$1C
        bcs .tpart
        iny
.tpart  tya
.tset   sta tPF0
        lda SWCHB
        and #8
        bne .tsw
        lda tPF0
        eor #2
        sta tPF0
.tsw    lda tPF0
        cmp tod
        beq .tsame
        ldx tod
        sta tod
        cpx #$FF                ; the shift's first frame: nothing to fade from
        beq .tsame
        txa                     ; the part before, into the top two bits
        lsr
        ror
        ror
        ora #63
        sta blend
        ldx tod
        beq .tsame              ; morning comes only by the switch: no words
        txa
        clc
        adc #10                 ; MIDDAY, DUSK, NIGHT
        tax
        jsr Say
        lda #120
        sta msgT
.tsame  lda blend
        and #$3F
        beq .tnew
        dec blend
        lsr
        lsr
        lsr
        lsr
        sta tPF0                ; 3 down to 0: how many frames in four are old
        lda frame
        and #3
        cmp tPF0
        bcs .tnew
        lda blend
        asl
        rol
        rol
        and #3
        rts
.tnew   lda tod
        rts
LightT: .byte $FF,1,3

; The weather. On CHANGING it may turn every half minute or so.
Weather:
        lda optWx
        cmp #1
        bne .wrts
        lda shift
        bne .wrts
        lda shift+1
        and #7
        bne .wrts
        jsr Rnd
        and #7
        ldx wet
        bne .wstop
        cmp #3                  ; dry: three chances in eight of rain
        bcs .wrts
        inc wet
        ldx #14                 ; RAIN
        bne .wsay
.wstop  cmp #4                  ; wet: an even chance it stops
        bcs .wrts
        lda #0
        sta wet
        jsr Pavements
        ldx #15                 ; RAIN STOPS
.wsay   jsr Say
        lda #120
        sta msgT
.wrts   rts

; The job's line: GET or TO, and the address's name.
SayJob: ldx #8
        lda job
        beq .sj
        inx
.sj     jmp Say

; Send the third person back to cross the road.
ResetCross:
        lda room
        and #3
        tax
        lda CrossX,x
        sta ballX
        lda #54
        sta ballY
        lda #$FF
        sta pedDir
        rts

; ---------------------------------------------------------------- the text line
; Twelve letters under the town. The two players are each drawn three times,
; 16 dots apart, and placed 8 dots from each other, so their six pictures
; stand side by side: 48 dots. Each picture must be given its byte while the
; beam is still on the picture before it, so the timing below is exact.

; Make one byte across of the text line, two letters, if the line has
; changed. One a frame, so a new line takes six frames to appear.
; Show message X. Message 0 has the cash written in, 6 the pay, and 8 and 9
; the address's name.
Say:    stx msgId
        lda #0                  ; the messages are 12 bytes each, one after
        sta ptr+1               ; another: twelve times the number
        txa
        asl
        adc msgId
        asl
        rol ptr+1
        asl
        rol ptr+1
        clc
        adc #<Msg0
        sta ptr
        lda ptr+1
        adc #>Msg0
        sta ptr+1
        ldy #11
.say    jsr GetName             ; the messages are in bank 4, with the names
        sta msgW,y
        dey
        bpl .say
        cpx #0
        beq .cash
        cpx #6
        beq .paid
        cpx #8
        bcc .said
        cpx #10
        bcc .name
.said   lda #0
        sta txtCol
        rts
.cash   lda cash
        jsr HiDigit
        sta msgW+8
        lda cash
        jsr LoDigit
        sta msgW+9
        lda cash+1
        jsr HiDigit
        sta msgW+10
        lda cash+1
        jsr LoDigit
        sta msgW+11
        jmp .said
.paid   lda pay
        jsr HiDigit
        sta msgW+10
        lda pay
        jsr LoDigit
        sta msgW+11
        jmp .said
.name   lda tgt                 ; the name is 8 letters at Names + 8 x tgt
        lsr
        lsr
        lsr
        lsr
        lsr
        sta ptr+1
        lda tgt
        asl
        asl
        asl
        clc
        adc #<Names
        sta ptr
        lda ptr+1
        adc #>Names
        sta ptr+1
        ldy #7
.nm     jsr GetName
        sta msgW+4,y
        dey
        bpl .nm
        bmi .said
; A decimal digit of A as a place in Glyph.
HiDigit:
        lsr
        lsr
        lsr
        lsr
LoDigit:
        and #$0F
        tay
        lda Times5,y
        clc
        adc #DIGIT0
        rts

; ------------------------------------------------------------------- routines
Commit: ldx #3
.c      lda room,x
        sta good,x
        dex
        bpl .c
        rts

; Put the van back where it last touched nothing. It never crosses rooms.
Restore:
        ldx #3
.r      lda good,x
        sta room,x
        dex
        bpl .r
        rts

; The van has come into a room: fetch its rows, start its car and people,
; mark it found, and say so.
NewRoom:
        lda #24
        sta wX
        lda #132
        sta wX+1
        lda #104
        sta wX+2
        lda #60
        sta wX+3
        jsr Pavements
        jsr ResetCross
        lda vanX                ; the car starts half a screen from the van
        clc
        adc #80
        jsr WrapX
        sta carX

        bit room                ; below the town: bank 7 makes the room
        bvc .ntown
        ldx #2
        jmp Far7
.ntown  ldx room
        lda RoomLo,x
        sta ptr
        lda RoomHi,x
        sta ptr+1
        ldy #59
        jsr CopyRoom

        ldx ry                  ; its block on the map
        lda Times6,x
        ldx rx
        clc
        adc MapByte,x
        tay
        lda mapR,y
        and MapMask,x
        bne .known
        lda mapR,y
        ora MapMask,x
        sta mapW,y
.known  ldx room
        lda RoomDist,x
        cmp dist
        beq .same
        sta dist                ; a new district: name it for a while,
        clc                     ; once the picture has been drawn
        adc #2
        sta sayQ
.same   rts

; Bring A back into 0-159 after adding or taking away a little.
WrapX:  cmp #160
        bcc .ok
        cmp #208
        bcs .neg
        sbc #159
        rts
.neg    adc #159
.ok     rts


; The positioning routine's offset, measured: players, then missiles and ball.
PosFix: .byte 3,3,4,4,4
; By vehicle, then facing.
VanLo:  .byte <VanUp,<VanDn,<VanLt,<VanRt,<ScUp,<ScDn,<ScLt,<ScRt,<LoUp,<LoDn,<LoLt,<LoRt
VanHi:  .byte >VanUp,>VanDn,>VanLt,>VanRt,>ScUp,>ScDn,>ScLt,>ScRt,>LoUp,>LoDn,>LoLt,>LoRt
VanSize: .byte $10,$10,$15,$15,$10,$10,$15,$15,$10,$10,$15,$15  ; and a missile 2 dots wide
VanOff: .byte 0,0,$FD,$FD,0,0,$FD,$FD,0,0,$FD,$FD  ; keeps the middle still as it turns
; Four kinds of traffic, taken in turn across the town. Cars keep left.
CarDX:  .byte 1,$FF,$FF,1
CarBack: .byte $F8,8,8,$F8
CarY:   .byte 50,42,42,50
CrossX: .byte 56,100,120,64       ; where the third person crosses
Times5: .byte 0,5,10,15,20,25,30,35,40,45
Times6: .byte 0,6,12,18,24,30
; A room's three blocks on the map: which of its row's six bytes, and which
; bits. Rooms are 4 blocks apart, so 10 fill the playfield's 40.
MapByte: .byte 0,1,1,2,2,3,4,4,5,5
MapMask: .byte $70,$E0,$0E,$07,$70,$70,$E0,$0E,$07,$70
GapMask: .byte $80,$10,$01,$08,$80,$80,$10,$01,$08,$00   ; the block to a room's right
MapMid: .byte $20,$40,$04,$02,$20,$20,$40,$04,$02,$20    ; a room's middle block
Times10: .byte 0,10,20,30,40,50
JobCol: .byte $1E,$C8,$C8,$C8 ; yellow to collect, green to deliver
; A bar of 0 to 20 blocks that shrinks to the middle, as playfield.
Bar0:   .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$80,$C0,$E0,$F0
Bar1:   .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$03,$07,$0F,$1F,$3F,$7F,$FF,$FF,$FF,$FF,$FF
Bar2:   .byte $00,$80,$C0,$E0,$F0,$F8,$FC,$FE,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
HeatCol: .byte $08,$08,$08,$08,$08,$08,$2A,$2A,$2A,$38,$38,$38,$44,$44,$44,$44
; Frames to a step of the clock, by rooms to go: 23 seconds for the room next
; door, 8 more for each room further, up to 79.
ClockLen: .byte 45,69,93,117,141,165,189,213,237
        include "text.inc"
        STUB 1

; ===================================================================== bank 2
        BANK 2
        include "town.inc"
        STUB 2

; ============================================================ banks 3 to 7
        BANK 3
        include "road.inc"

        subroutine
; Pay: 2, and 2 for each room of the trip by road, and 1 for each fifth of
; the clock left. Kept as decimal digits. The trip is looked up in a table
; the town's tool made: Road + 60 x the room collected in + the room
; delivered to. It lives in the table's bank.
Pay:    lda #0
        sta ptr+1
        lda src
        asl
        asl
        sta tPF0                ; 4 x
        asl
        rol ptr+1
        asl
        rol ptr+1
        asl
        rol ptr+1
        asl
        rol ptr+1               ; 64 x
        sec
        sbc tPF0
        sta ptr
        lda ptr+1
        sbc #0
        clc
        adc #>Road
        sta ptr+1
        lda (ptr),y             ; Y is the room delivered to
        asl
        clc
        adc #2
        sta pay-128
        lda time
        lsr
        lsr
        clc
        adc pay
        ldx #0
.p10    cmp #10
        bcc .p1s
        sbc #10
        inx
        bne .p10
.p1s    sta pay-128
        txa
        asl
        asl
        asl
        asl
        ora pay
        sta pay-128
        sed
        clc
        adc cash+1
        sta cash+1
        lda cash
        adc #0
        sta cash
        cld
        rts

        STUB 3
        BANK 4
        include "names.inc"
        STUB 4
; ===================================================================== bank 5
; The front of the game: the title, the options, the courier leaving the
; depot, and the end of the shift. These screens run their own frames here
; and hand over to bank 1 for the driving.
        BANK 5
        subroutine              ; this bank's short labels are its own
        include "front.inc"

scr     = wX                    ; 0 title, 1 options, 2 leaving, 3 end of shift
cur     = wX+1                  ; the options line the stick is on
fvx     = wX+2                 ; the van in the title's street
fmx     = wX+3                  ; and the courier
fireP   = wY                    ; the button as it was last frame
joyP    = wY+1                 ; and the stick
go      = pedDir                ; 1 to start the shift
frow    = txtCol                ; the row of text being made
ppay    = wY+2                  ; at the end of a shift: Pronto's pay, four digits

MANSTOP = 98
VANX    = 104

Cold:   sei
        cld
        ldx #$FF
        txs
        lda #0
.fc     sta 0,x
        dex
        bne .fc
        ldx #5                  ; and the counts kept in the extra memory
.fz     sta bumps-128,x
        dex
        bpl .fz
        jsr Defaults
        bit INPT4               ; the button held at switch-on: start afresh,
        bpl .nold               ; whatever the SaveKey holds
        jsr Load
.nold
        ifconst TESTRICH
        lda #$99                ; a test build: money for everything
        sta total
        endif
        ifconst TESTWINS
        lda #$30                ; a test build: three shifts have beaten Pronto
        sta rival-128
        endif
Title:  ldx #$FF
        txs
        lda #0
        sta scr
        jsr FInit
        jmp FFrame
EndShift:
        ldx #$FF
        txs
        sed                     ; the shift's pay joins the total
        clc
        lda cash+1
        adc total+1
        sta total+1
        lda cash
        adc total
        sta total
        lda shifts              ; one more shift worked
        clc
        adc #1
        bcs .s99
        sta shifts-128
.s99    cld
        lda #>SHIFT             ; Pronto's pay: one for each 256 frames of the
        sec                     ; shift worked, and twelve for each job it took
        sbc shift+1
        ldx #0
        stx ppay
        cmp #100
        bcc .pten
        sbc #100
        inc ppay
.pten   cmp #10
        bcc .pone
        sbc #10
        inx
        bne .pten
.pone   sta ppay+1
        txa
        asl
        asl
        asl
        asl
        ora ppay+1
        sta ppay+1
        lda fireW
        and #$0F
        tax
        beq .pgot
        sed
.ptook  clc
        lda ppay+1
        adc #$12
        sta ppay+1
        lda ppay
        adc #0
        sta ppay
        dex
        bne .ptook
        cld
.pgot   jsr Gone                ; a shift that beat Pronto is counted,
        bcs .pwon               ; if there is a Pronto
        jsr Beat
        bcc .pwon
        lda rival
        cmp #$F0
        bcs .pwon
        adc #$10
        sta rival-128
.pwon
        lda ppay                ; FInit and the save leave these alone
        pha
        lda ppay+1
        pha
        jsr DarkSave
        jsr FInit
        pla
        sta ppay+1
        pla
        sta ppay
        lda #3
        sta scr

FFrame: sta WSYNC
        lda #2
        sta VBLANK
        sta VSYNC
        sta WSYNC
        sta WSYNC
        sta WSYNC
        lda #0
        sta VSYNC
        lda #40                 ; as long as the game's, so the picture
        sta TIM64T              ; does not jump when one hands over
        inc frame
        lda #0
        sta AUDV0
        sta AUDV1
        sta ENAM0
        sta ENAM1
        sta ENABL
        sta COLUBK
        sta REFP0
        sta REFP1
        sta PF0
        sta PF1
        sta PF2
        sta GRP0
        sta GRP1
        sta VDELP0
        sta VDELP1
        jsr FLogic
        lda scr
        lsr
        bcs .fwait              ; a screen of text places nothing here
        lda #7                  ; the van, four times as wide
        sta NUSIZ0
        lda #0
        sta NUSIZ1
        lda fvx
        ldx #0
        jsr FPos
        lda fmx
        ldx #1
        jsr FPos
        sta WSYNC
        sta HMOVE
.fwait  lda INTIM
        bne .fwait
        sta WSYNC
        lda #0
        sta VBLANK
        lda scr
        lsr
        bcc .ftitle
        jmp TextScreen
.ftitle jmp TitleScreen

FOver:  sta WSYNC
        lda #2
        sta VBLANK
        lda #35
        sta TIM64T
.fo     lda INTIM
        bne .fo
        lda go
        bne .fgo
        jmp FFrame
.fgo    lda #0                  ; the button is down now; nothing bumped yet
        sta fireW-128
        sta bumps-128
        sta heat-128
        jsr DarkSave            ; what was bought and chosen is kept
        jmp Boot                ; bank 1 starts the shift

; Is there no Pronto? Carry set if it is switched off, or Hale has shut it.
Gone:   lda optTown
        lsr
        lsr
        bcs .gone
        lda wire
        and #$28
        cmp #$28
.gone   rts

; Did the shift's cash match or beat Pronto's pay? Carry set if so.
Beat:   lda cash
        cmp ppay
        bne .brts
        lda cash+1
        cmp ppay+1
.brts   rts

; The firm as it is when the console is first switched on.
Defaults:
        lda #0
        ldx #own-keep
.df     sta keep,x
        dex
        bpl .df
        lda #1                  ; NORMAL
        sta optGame
        sta optClock
        sta optWx
        sta own                 ; Old Town's permit, and the van
        rts

; ------------------------------------------------------------------ SaveKey
; A SaveKey or an AtariVox in the right-hand port keeps the options, the
; bank and what the firm owns: the nine bytes from keep. It is a small memory
; chip spoken to over two wires, which are two of that port's stick lines:
; a clock, which the console drives, and a data line, which either end may
; pull low. With nothing plugged in, the first byte gets no answer and the
; game carries on without.
SAVEAT  = $3000                 ; where in the SaveKey. See the README
SAVEN   = own-keep+1
KCLK    = $08                   ; the clock's line; the data line is $04

; A dark frame in which to save.
DarkSave:
        lda #0
        sta AUDV0
        sta AUDV1
        lda #2
        sta WSYNC
        sta VBLANK
        sta VSYNC
        sta WSYNC
        sta WSYNC
        sta WSYNC
        lda #0
        sta VSYNC
        lda #18
        sta T1024T
        jsr Save
.dsw    lda INTIM
        bne .dsw
        ldx #DSGAP
.dsg    sta WSYNC
        dex
        bne .dsg
        rts
DSGAP   = 29                    ; set by measuring

Save:   jsr KStart
        lda #$A0                ; the chip's name, to write
        jsr KPut
        bcs .sx                 ; nothing answered
        lda #>SAVEAT
        jsr KPut
        lda #<SAVEAT
        jsr KPut
        lda #$44                ; two bytes to know our own save by
        jsr KPut
        lda #$2A
        jsr KPut
        ldy #0
        sty tPF2                ; the bytes added up, to check them by
.sv     lda keep,y
        clc
        adc tPF2
        sta tPF2
        lda keep,y
        jsr KPut
        iny
        cpy #SAVEN
        bne .sv
        ldy #0                  ; then Pronto and Finch, the shifts worked, and the old wire
.sv2    lda rival,y
        clc
        adc tPF2
        sta tPF2
        lda rival,y
        jsr KPut
        iny
        cpy #4
        bne .sv2
        lda tPF2
        jsr KPut
.sx     jmp KStop

Load:   jsr KStart
        lda #$A0
        jsr KPut
        bcs .lx
        lda #>SAVEAT
        jsr KPut
        lda #<SAVEAT
        jsr KPut
        jsr KStart              ; start again, to read from there
        lda #$A1
        jsr KPut
        clc
        jsr KGet
        cmp #$44
        bne .lbad
        clc
        jsr KGet
        cmp #$2A
        bne .lbad
        ldy #0
        sty tCol
.lv     clc
        jsr KGet
        sta keep,y
        clc
        adc tCol
        sta tCol
        iny
        cpy #SAVEN
        bne .lv
        ldy #0
.lv2    clc
        jsr KGet
        sta rival-128,y
        clc
        adc tCol
        sta tCol
        iny
        cpy #4
        bne .lv2
        sec                     ; the last byte: no more, thank you
        jsr KGet
        cmp tCol
        beq .lx
        jsr Defaults            ; the save is damaged
        lda #0
        sta rival-128
        sta shifts-128
        sta clues-128
        sta wire-128
        jmp KStop
.lbad   sec
        jsr KGet
.lx     jmp KStop

; Start: the data line falls while the clock is high.
KStart: lda #0
        sta SWCHA
        lda #KCLK
        sta SWACNT
        sta SWCHA
        lda #KCLK|$04
        sta SWACNT
        rts
; Stop: the data line rises while the clock is high. Then the port is let go.
KStop:  lda #0
        sta SWCHA
        lda #KCLK|$04
        sta SWACNT
        lda #KCLK
        sta SWCHA
        sta SWACNT
        lda #0
        sta SWACNT
        rts
; Send A, top bit first. Carry is set afterwards if nothing answered.
KPut:   sta tPF1
        ldx #8
.kp     lda #0
        sta SWCHA               ; clock low: the data line may change
        asl tPF1
        lda #KCLK|$04           ; a nought: pull it low
        bcc .kp0
        lda #KCLK               ; a one: let it go
.kp0    sta SWACNT
        lda #KCLK
        sta SWCHA               ; clock high: the chip reads it
        dex
        bne .kp
        lda #0
        sta SWCHA
        lda #KCLK
        sta SWACNT
        sta SWCHA
        lda SWCHA               ; the chip pulls the line low to say yes
        lsr
        lsr
        lsr
        rts
; Fetch a byte into A. Carry clear on the way in asks for another after it.
KGet:   lda #KCLK|$04
        bcc .kg0
        lda #KCLK
.kg0    sta tPF2
        ldx #8
.kg     lda #0
        sta SWCHA
        lda #KCLK
        sta SWACNT
        sta SWCHA
        lda SWCHA
        lsr
        lsr
        lsr
        rol tPF1
        dex
        bne .kg
        lda #0
        sta SWCHA
        lda tPF2
        sta SWACNT
        lda #KCLK
        sta SWCHA
        lda tPF1
        rts

FInit:  lda #VANX
        sta fvx
        lda #40
        sta fmx
        lda #0
        sta go
        sta fireP
        sta cur
        lda SWCHA
        sta joyP
        rts

; What the button and the stick ask for.
FLogic: lda #0
        sta tPF0                ; 1 on the frame the button goes down
        lda INPT4
        and #$80
        tay
        bne .fl1
        lda fireP
        beq .fl1
        inc tPF0
.fl1    sty fireP
        ldx scr
        beq .ltitle
        dex
        beq .lopts
        dex
        beq .lleave
        dex
        beq .lend
        jmp Depot
.lend   lda tPF0                ; the end of the shift: fire for the title
        beq .lrts
        jsr FInit
        lda #0
        sta scr
.lrts   rts
.ltitle lda tPF0
        beq .lrts
        inc scr
        rts
.lleave lda tPF0                ; fire skips the walk
        bne .lgo
        lda fmx
        cmp #MANSTOP
        bcs .ldrive
        lda frame
        lsr
        bcc .lrts
        inc fmx
        rts
.ldrive inc fvx
        inc fvx
        lda fvx
        cmp #150
        bcc .lrts
.lgo    lda #1
        sta go
        rts
.lopts  lda tPF0
        beq .lstick
        lda #5                  ; fire: on to the depot
        sta scr
        lda #0
        sta cur
        rts
.lstick lda SWCHA
        tay
        eor joyP
        and joyP                ; the ways the stick has just been pushed
        sty joyP
        ldx cur
        asl
        bcs .oright
        asl
        bcs .oleft
        asl
        bcs .odown
        asl
        bcc .lrts
        dex                     ; up
        bpl .ocur
        ldx #0
.ocur   stx cur
        rts
.odown  inx
        cpx #7
        bcc .ocur
        rts
.oright inc opt,x
        lda opt,x
        cmp OptN,x
        bcc .oset
        lda #0
        sta opt,x
        beq .oset
.oleft  dec opt,x
        bpl .oset
        ldy OptN,x
        dey
        sty opt,x
.oset   cpx #0
        bne .ocust
        ldy optGame             ; a level sets the lines below it
        lda PreClock,y
        sta optClock
        lda PreMark,y
        sta optMark
        lda PreWx,y
        sta optWx
        lda PreTown,y
        sta optTown
        rts
.ocust  cpx #5                  ; the clock or the mark changed by hand
        bcs .lrts2
        lda #3
        sta optGame
.lrts2  rts
; The depot: take a vehicle out, or buy a vehicle or a district's permit.
Depot:  lda SWCHA
        tay
        eor joyP
        and joyP
        sty joyP
        sta tPF1
        ldx cur
        lda tPF0
        beq .dstick
        txa
        bne .dbuy
        lda #2                  ; TAKE: the courier walks out
        sta scr
        rts
.dbuy   dex
        lda own
        and ItemBit,x
        bne .drts
        jsr CanBuy
        bcc .drts
        sed
        sec
        lda total+1
        sbc PriceLo,y
        sta total+1
        lda total
        sbc PriceHi,y
        sta total
        cld
        lda own
        ora ItemBit,x
        sta own
.drts   rts
.dstick lda tPF1
        asl
        bcs .dveh
        asl
        bcs .dveh
        asl
        bcs .ddown
        asl
        bcc .drts
        dex
        bpl .dcur
        ldx #0
.dcur   stx cur
        rts
.ddown  inx
        cpx #6
        bcc .dcur
        rts
.dveh   txa                     ; left or right on TAKE: the next vehicle owned
        bne .drts
        jsr FVeh
        tay
.dv     iny
        cpy #3
        bcc .dv1
        ldy #0
.dv1    lda VehBit,y
        and own
        beq .dv
        lda own
        and #$3F
        ora VehTop,y
        sta own
        rts
; Can the firm pay for thing X? Carry set if so.
CanBuy: txa                     ; Y is the price's place in the list: the
        tay                     ; thing itself, or for the Heights, once
        cpx #4                  ; three shifts have beaten Pronto, the
        bne .cp                 ; half price it sells its permit for
        lda rival
        cmp #$30
        bcc .cp
        iny
.cp     lda total
        cmp PriceHi,y
        bne .cb
        lda total+1
        cmp PriceLo,y
.cb     rts
FVeh:   lda own
        asl
        rol
        rol
        and #3
        rts
ItemBit: .byte $10,$20,$02,$04,$08  ; scooter, lorry, Docks, Works, Heights
PriceHi: .byte $01,$01,$00,$01,$01,$00
PriceLo: .byte $00,$50,$60,$20,$80,$90
VehBit: .byte $01,$10,$20
VehTop: .byte $00,$40,$80
RankOf: .byte 0,1,1,2,2,3

; The depot's line for row X.
FillDep:
        lda #$1C
        sta tCol
        txa
        bne .dline
        ldx #S_BANK
        jsr .fcopy
        lda total
        ldy #8
        jsr PutBCD
        lda total+1
        ldy #10
        jmp PutBCD
.dline  lda #$08
        sta tCol
        dex
        bne .ditem
        jsr FVeh
        clc
        adc #S_TAKE
        tax
        lda cur
        bne .dcp
        lda #$0E
        sta tCol
.dcp    jmp .fcopy
.ditem  dex                     ; thing 0-4
        lda own
        and ItemBit,x
        beq .dnot
        ldy #$0E
        txa
        clc
        adc #S_OWN
        bne .dshow
.dnot   jsr CanBuy
        tya                     ; the price's place in the list
        pha
        ldy #$C8                ; green if the bank will stretch to it
        bcs .dn2
        ldy #$44                ; red if not
.dn2    pla                     ; the price shown is the price asked
        clc
        adc #S_BUY
.dshow  inx
        cpx cur
        bne .dd
        sty tCol
.dd     tax
        jmp .fcopy

OptN:   .byte 3,4,2,3,4,3,2
OptBase: .byte S_GAME,S_CLOCK,S_MARK,S_WEATHER,S_TOWN,S_LIGHT,S_SOUND
PreTown: .byte 1,0,0             ; EASY has no police
PreWx:  .byte 0,1,1
PreClock: .byte 0,1,2
PreMark: .byte 0,0,1

; ------------------------------------------------------------------ the title
; The name in big letters, then the depot's street from the side: the depot
; on the left, the van waiting, and the courier walking out to it.
TitleScreen:
        ldx #20
.t1     sta WSYNC
        dex
        bne .t1
        stx CTRLPF
        ldx #4
.nrow   lda NameCol,x
        sta COLUPF
        ldy #8
.nl     sta WSYNC
        lda Name0,x
        sta PF0
        lda Name1,x
        sta PF1
        lda Name2,x
        sta PF2
        nop
        nop
        nop
        lda Name3,x
        sta PF0
        lda Name4,x
        sta PF1
        nop
        nop
        lda Name5,x
        sta PF2
        dey
        bne .nl
        dex
        bpl .nrow
        sta WSYNC
        lda #0
        sta PF0
        sta PF1
        sta PF2
        ldx #28
.t2     sta WSYNC
        dex
        bne .t2
        lda #4                  ; the depot hides what is behind it
        sta CTRLPF
        lda #$94
        sta COLUPF
        lda #$9E
        sta COLUP1
        lda #<Blank
        sta ptr
        lda #>Blank
        sta ptr+1
        lda scr                 ; the courier shows only on the walk
        beq .nomen
        lda fmx
        cmp #MANSTOP
        bcs .nomen
        lda #<Man0
        sta ptr
        lda #>Man0
        sta ptr+1
        lda fmx
        and #4
        beq .nomen
        lda #<Man1
        sta ptr
        lda #>Man1              ; the two shapes may be on different pages
        sta ptr+1
.nomen  ldx #39
.st     sta WSYNC
        lda #$F0
        sta PF0
        lda #$FF
        sta PF1
        txa
        lsr
        tay
        lda VanG,y
        sta GRP0
        lda (ptr),y
        sta GRP1
        lda VanC,y
        sta COLUP0
        lda #0
        sta PF0
        sta PF1
        dex
        bpl .st
        sta WSYNC
        lda #$FF                ; the road
        sta PF0
        sta PF1
        sta PF2
        lda #$06
        sta COLUPF
        lda #1
        sta CTRLPF
        lda #0
        sta GRP0
        sta GRP1
        sta GRP0                ; and the copy kept behind it
        sta WSYNC
        sta WSYNC
        sta WSYNC
        lda #0
        sta PF0
        sta PF1
        sta PF2
        ldx #S_BLANK            ; nothing, or PRESS FIRE coming and going
        lda scr
        bne .tsay
        lda frame
        and #32
        bne .tsay
        ldx #S_PRESS
.tsay   stx frow
        lda #$0E
        sta tCol
        jsr TextRow
        ldx #TBOT
.t3     sta WSYNC
        dex
        bne .t3
        jmp FOver
TBOT    = 34                    ; set by measuring

NameCol: .byte $1A,$1C,$1E,$2E,$3E
; Twenty rows of two TV lines, bottom row first.
VanG:   .byte $66,$66,$FF,$FF,$FF,$FF,$FF,$FF,$F9,$F9,$F9,$FF,$FE,0,0,0,0,0,0,0
VanC:   .byte $06,$06,$1E,$1E,$1E,$1E,$1E,$1E,$1E,$1E,$1E,$1E,$1E,0,0,0,0,0,0,0
Man0:   .byte $24,$24,$18,$18,$1B,$3B,$3C,$18,$18,0,0,0,0,0,0,0,0,0,0,0
Man1:   .byte $18,$18,$18,$18,$1B,$3B,$3C,$18,$18,0,0,0,0,0,0,0,0,0,0,0
Blank:  .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

; ------------------------------------------------------------ a screen of text
; Seven lines of twelve letters: the options, or the end of the shift.
TextScreen:
        ldx #STOP
.s1     sta WSYNC
        dex
        bne .s1
        stx frow
.srow   jsr TextRow
        inc frow
        lda frow
        cmp #7
        bne .srow
        ldx #SBOT
.s2     sta WSYNC
        dex
        bne .s2
        jmp FOver
STOP    = 4
SBOT    = 1                     ; set by measuring

; The words for row frow of the screen, into the line's twelve letters.
Fill:   ldx frow
        lda scr
        cmp #1
        beq .fopt
        cmp #3
        beq .fend
        cmp #5
        bne .fcopy              ; the title: frow is the words
        jmp FillDep
.fopt   lda #$08
        sta tCol
        cpx cur
        bne .fdim
        lda #$0E                ; the line the stick is on
        sta tCol
.fdim   lda OptBase,x
        clc
        adc opt,x
        tax
        bne .fcopy
.fend   lda #$0C
        sta tCol
        lda EndStr,x
        tax
        cpx #S_PRONTO           ; Pronto's pay: nothing if there is no Pronto
        bne .fbeat
        jsr Gone
        bcc .fcopy
        ldx #S_BLANK
        bne .fcopy
.fbeat  cpx #S_BEAT             ; the top line: who earned more
        bne .fcopy
        jsr Gone
        bcc .fwho
        ldx #S_OVER             ; or only that the shift is over
        beq .fcopy
.fwho   jsr Beat
        bcs .fcopy
        inx                     ; PRONTO WON
.fcopy  stx ptr                 ; the words are twelve bytes each, in order
        txa
        asl
        adc ptr                 ; three times
        ldx #0
        stx ptr+1
        asl
        rol ptr+1
        asl
        rol ptr+1               ; twelve times
        adc #<FStr0
        sta ptr
        lda ptr+1
        adc #>FStr0
        sta ptr+1
        ldy #11
.fc2    lda (ptr),y
        sta msgW,y
        dey
        bpl .fc2
        lda scr
        cmp #3
        bne .fdone
        ldx frow                ; the end's numbers
        dex
        beq .fdel
        dex
        beq .flost
        dex
        beq .fbump
        dex
        beq .fpay
        dex
        beq .fpro
        dex
        bne .fdone
        lda total
        ldy #8
        jsr PutBCD
        lda total+1
        jmp .flow
.fpro   lda msgR                ; the line was left blank: there is no Pronto
        beq .fdone
        lda ppay
        ldy #8
        jsr PutBCD
        lda ppay+1
        jmp .flow
.fpay   lda cash
        ldy #8
        jsr PutBCD
        lda cash+1
        jmp .flow
.fbump  lda bumps
        jmp .flow
.fdel   lda delD
        jmp .flow
.flost  lda lostD
.flow   ldy #10
        jsr PutBCD
.fdone  rts
EndStr: .byte S_BEAT,S_DELIV,S_LOST,S_BUMPS,S_PAY,S_PRONTO,S_TOTAL

; Two decimal digits of A into the line at letter Y.
PutBCD: pha
        lsr
        lsr
        lsr
        lsr
        tax
        lda FTimes5,x
        clc
        adc #FDIG0
        sta msgW,y
        pla
        and #$0F
        tax
        lda FTimes5,x
        clc
        adc #FDIG0
        sta msgW+1,y
        rts
FTimes5: .byte 0,5,10,15,20,25,30,35,40,45

; One line of text: sixteen TV lines to make it, then ten to show it.
        align 256
TextRow:
        sta WSYNC
        lda #19                 ; the busiest line (Pronto's pay) needs most
        sta TIM64T              ; of this; one less and it runs over
        jsr Fill
COL     set 0
        repeat 6
        ldy msgR+COL*2
        ldx msgR+COL*2+1
ROW     set 0
        repeat 5
        lda FGlyph+ROW,y
        ora FGlyphR+ROW,x
        sta txt+COL*5+ROW
ROW     set ROW+1
        repend
COL     set COL+1
        repend
        lda #TEXTX
        ldx #0
        jsr FPos
        lda #TEXTX+8
        ldx #1
        jsr FPos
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
        jmp TextDraw

        align 256
TextDraw:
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
FPos:   clc
        adc #3
        cmp #160
        bcc .fin
        sbc #160
.fin    sec
        sta WSYNC
.fdiv   sbc #15
        bcs .fdiv
        eor #7
        asl
        asl
        asl
        asl
        sta HMP0,x
        sta RESP0,x
        rts
        if >.fl != >.
        echo "The front's text crosses a page"
        err
        endif
        STUB 5
        BANK 6
        subroutine
        include "six.inc"
; The map's roads. A thin line joins a room to each room it has a road to,
; for the rooms found and for the address's room, found or not. One row of
; the town is worked out each frame, so the lines take a tenth of a second
; to appear.
Six:    dex                     ; bank 1 asks for one of seven things
        bmi .roads
        bne .six2
        jmp Bump6
.six2   dex
        bne .six3
        jmp CarLook
.six3   dex
        bne .six4
        rts                     ; (was the clock running out: now in bank 7)
.six4   dex
        bne .six5
        jmp FinchGet
.six5   dex
        bne .six6
        jmp FinchDrop
.six6   jmp Compose6
.roads  lda SWCHA
        and #$F0
        ldx lrow
        bpl .rstick
        sta blk                 ; the map has just opened: the stick as it is
        lda #0
        ldx #65
.rclr   sta hmW,x
        dex
        bpl .rclr
        sta lrow
        rts
.rstick cmp blk                 ; the stick pushed right turns to the ledger
        beq .rrow
        sta blk
        asl
        bcs .rrow
        lda #2
        sta mapUp
.rrow   ldx lrow
        ldy RTimes6,x
        ldx #6                  ; the row's blocks
.rcp    lda mapR,y
        sta hmW,y
        iny
        dex
        bne .rcp
        lda #9
        sta lcol
.rcol   ldx lrow
        ldy lcol
        lda RTimes6,x
        clc
        adc RMapByte,y
        sta tPF0                ; where this room's block is kept
        tax
        lda mapR,x
        and RMapMask,y
        bne .ryes
        lda optMark
        bne .rnext
        ldx tgt
        lda RAddrCol,x
        cmp lcol
        bne .rnext
        lda RAddrRow,x
        cmp lrow
        bne .rnext
.ryes   ldx tPF0                ; the main road, to the right
        lda hmR,x
        ora RGapMask,y
        sta hmW,x
        cpy #0
        beq .rnl
        ldx lrow                ; and to the left
        lda RTimes6,x
        clc
        adc RMapByte-1,y
        tax
        lda hmR,x
        ora RGapMask-1,y
        sta hmW,x
.rnl    ldx lrow
        lda RTimes10,x
        clc
        adc lcol
        sta tPF1                ; the room's number
        tax
        lda RLinkDn,x            ; a road down
        beq .rnd
        ldx tPF0
        lda vlR,x
        ora RMapMid,y
        sta vlW,x
.rnd    ldx tPF1                ; a road up
        cpx #10
        bcc .rnext
        lda RLinkDn-10,x
        beq .rnext
        ldx tPF0
        lda vlR-6,x
        ora RMapMid,y
        sta vlW-6,x
.rnext  dec lcol
        bmi .rend
        jmp .rcol
.rend
        ldx lrow
        inx
        cpx #6
        bcc .rset
        ldx #0
.rset   stx lrow
        rts

RTimes6: .byte 0,6,12,18,24,30
RMapByte: .byte 0,1,1,2,2,3,4,4,5,5
RMapMask: .byte $70,$E0,$0E,$07,$70,$70,$E0,$0E,$07,$70
RGapMask: .byte $80,$10,$01,$08,$80,$80,$10,$01,$08,$00
RMapMid: .byte $20,$40,$04,$02,$20,$20,$40,$04,$02,$20
RTimes10: .byte 0,10,20,30,40,50

        subroutine
; A bump is counted, up to 99, and Sergeant Hale takes notice: each bump is
; three steps towards being pulled over. At six he is watching, and the
; traffic car is his. At fifteen he stops the van: it waits four seconds
; with the clock running, and a fine comes out of the shift's cash. On EASY
; the police take no notice.
Bump6:  sed
        clc
        lda bumps
        adc #1
        bcs .b99
        sta bumps-128
.b99    cld
Notice: lda optTown
        lsr
        bcs .brts
        lda heat
        tax
        and #$0F
        cmp #12                 ; three more would make fifteen
        bcs .pull
        tay
        txa
        adc #3                  ; carry is clear
        sta heat-128
        cpy #HALE
        bcs .brts               ; he was watching already
        cpy #HALE-3
        bcc .brts
        lda #16                 ; HALE WATCHES
        sta sayQ
.brts   rts
.pull   txa
        and #$F0
        cmp #$F0
        beq .pmax
        adc #$10                ; one more fine: carry is clear
.pmax   ora #HALE
        sta heat-128
        lda #240
        sta stun
        lda #17                 ; PULL OVER
        sta sayQ
        lda #30
        sta sndT
        lda #12
        sta sndC
        lda #9
        sta sndF
        sed                     ; the fine, or all there is
        sec
        lda cash+1
        sbc #FINE
        tay
        lda cash
        sbc #0
        bcs .fined
        lda #0
        tay
.fined  sta cash
        sty cash+1
        cld
        rts

        subroutine
; Make one byte across of the text line each frame, from its letters.
Compose6:
        ldx txtCol
        cpx #6
        bcs .cdone
        txa
        asl
        tay
        lda msgR,y              ; the two letters' places in Glyph
        sta tPF0
        lda msgR+1,y
        sta tPF1
        lda #5
        sta tPF2
        lda ColBase,x
        tax
.crow   ldy tPF1
        lda LGlyph,y
        lsr
        lsr
        lsr
        lsr
        sta tCol                ; a spare byte: the picture is not using it now
        ldy tPF0
        lda LGlyph,y
        ora tCol
        sta txt,x
        inc tPF0
        inc tPF1
        inx
        dec tPF2
        bne .crow
        inc txtCol
.cdone  rts

ColBase: .byte 0,5,10,15,20,25
LBit8:  .byte 1,2,4,8,16,32,64,128

        subroutine
        subroutine
; Whose car is on the road. Sergeant Hale's when he is watching: blue and
; white by turns. Pronto's red van when the clock to collect is short and
; this is the address's room: the rival is nearly there. Otherwise a car
; in one of four colours.
PRONTOT = 8
CarLook:
        bit room                ; below the town the car is still there, in
        bvc .cl0                ; the rock and the rock's colour: unseen
        lda #$02
        sta COLUP1
        rts
.cl0    lda heat
        and #$0F
        cmp #HALE
        bcc .nothale
        lda frame
        and #8
        beq .blue
        lda #$0E
        bne .cset
.blue   lda #$84
        bne .cset
.nothale
        lda job
        bne .civil
        lda time
        cmp #PRONTOT
        bcs .civil
        ldx tgt
        lda RAdRoom,x
        cmp room
        bne .civil
        lda optTown             ; no red van with Pronto switched off, or shut
        and #2
        bne .civil
        lda wire
        and #$28
        cmp #$28
        beq .civil
        lda #$44
        bne .cset
.civil  lda room
        and #3
        tax
        lda RCarCol,x
.cset   sta COLUP1
        rts
RCarCol: .byte $58,$AC,$0E,$C8

; Mr Finch, at Pier 3. Every parcel collected there is one of his: a plain
; parcel. Collecting it is noticed by the police. Delivered, it pays double
; and Mr Finch trusts the firm a little more; and if Sergeant Hale is
; watching at the time, that is noticed too.
FinchGet:
        lda fireW
        and #$BF
        ldx tgt
        cpx #PIER3
        bne .fgset
        tay
        lda wire                ; Sergeant Hale has the copy book: Mr Finch
        and #$28                ; is not at Pier 3 any more
        cmp #$28
        beq .fgone
        tya
        ora #$40                ; a plain parcel is aboard
        sta fireW-128
        lda #19                 ; PLAIN PARCEL
        sta sayQ
        jmp Notice
.fgone  tya
.fgset  sta fireW-128
.fgx    rts
; A delivery. First, the old wire: eight customers each know a line of the
; story, and tell it the first time the firm delivers to them, once it is
; more than a trainee's firm. The line under the picture shows it in place
; of PAID. Then Mr Finch's part.
FinchDrop:
        ldx #7
.cl     lda ClueAt,x
        cmp tgt
        beq .chit
        dex
        bpl .cl
.cnone  lda #6                  ; PAID
        bne .cput
.chit   lda own
        and #$3E
        beq .cnone
        lda clues
        and LBit8,x
        bne .cnone              ; heard before
        lda clues
        ora LBit8,x
        sta clues-128
        txa
        asl
        adc #20                 ; the clue's first half
.cput   sta tPF0
        bit fireW
        bvc .fgx
        lda job                 ; the last of them: none aboard after this
        cmp #1
        bne .fdpay
        lda fireW
        and #$BF
        sta fireW-128
.fdpay  sed
        clc
        lda cash+1              ; the pay again
        adc pay
        sta cash+1
        lda cash
        adc #0
        sta cash
        clc
        lda pay                 ; and the line shows both
        adc pay
        bcc .fd99
        lda #$99
.fd99   sta pay-128
        cld
        lda rival
        tax
        and #$0F
        cmp #14                 ; fifteen means he has the copy book
        bcs .fdt
        inx
        stx rival-128
.fdt    lda heat
        and #$0F
        cmp #HALE
        bcc .fgx
        jmp Notice

        subroutine
; ------------------------------------------------------------------ the people
; Kept in this bank because the rules' bank is full. Bank 1 calls Walkers.
FRnd:   lda rng
        lsr
        bcc .frnd
        eor #$B8
.frnd   sta rng
        rts
; One of the four people on the pavements, X: 0 and 3 walk right, 1 and 2
; left; 0 and 2 along the top, 1 and 3 along the bottom. Now and then one turns up a lane and is gone, and
; later comes out of a lane somewhere along the road.
Walkers:
Walker: lda wY,x
        cmp #$FF
        bne .wseen
        dec wX,x              ; out of sight: wait, then look for a lane
        bne .wrts2
        jsr FRnd
        and #15
        clc
        adc #2
        tay
        jsr LaneOpen
        bne .wagain
        tya
        asl
        asl
        adc #1
        sta wX,x
        lda Deep,x
        sta wY,x
        lda alley
        ora PBit,x
        sta alley
        rts
.wagain lda #1
        sta wX,x
        rts
.wseen  cmp Home,x
        beq .wwalk
        lda alley
        and PBit,x
        beq .win
        lda wY,x              ; coming out
        sec
        sbc PStep,x
        sta wY,x
        cmp Home,x
        bne .wrts2
        lda alley
        eor PBit,x
        sta alley
        rts
.win    lda wY,x              ; going in
        clc
        adc PStep,x
        sta wY,x
        cmp Deep,x
        bne .wrts2
        lda #$FF
        sta wY,x
        jsr FRnd
        and #63
        ora #32
        sta wX,x
.wrts2  rts
.wwalk  lda wX,x
        clc
        adc PWalk,x
        cmp #160
        bcc .wx
        lda PWrap,x
.wx     sta wX,x
        and #3
        cmp #1
        bne .wrts2
        jsr FRnd
        and #3
        bne .wrts2
        lda wX,x
        lsr
        lsr
        cmp #20
        bcc .wc
        eor #$FF
        adc #39
.wc     tay
        jsr LaneOpen
        bne .wrts2
        lda wY,x
        clc
        adc PStep,x
        sta wY,x
        lda alley
        ora PBit,x
        eor PBit,x
        sta alley
        rts
; Is there a lane off person X's pavement at column Y, 0-19? Z set if so.
LaneOpen:
        stx tPF2
        lda BlkOff,y
        clc
        adc PRow1,x
        tax
        lda RR,x
        and BlkMask,y
        bne .lo
        ldx tPF2
        lda BlkOff,y
        clc
        adc PRow2,x
        tax
        lda RR,x
        and BlkMask,y
.lo     sta tPF1                ; keep the answer while X is put back
        ldx tPF2
        lda tPF1
        rts
Home:   .byte 54,40,54,40
Deep:   .byte 62,32,62,32
PStep:  .byte 1,$FF,1,$FF        ; up a lane, or down one
PWalk:  .byte 1,$FF,$FF,1        ; along the pavement
PWrap:  .byte 0,159,159,0
PBit:   .byte 1,2,4,8
PRow1:  .byte 7,12,7,12
PRow2:  .byte 6,13,6,13
; A column's playfield byte, as a place in the room's memory, and its bit.
BlkOff: .byte 0,0,0,0,20,20,20,20,20,20,20,20,40,40,40,40,40,40,40,40
BlkMask: .byte $10,$20,$40,$80,$80,$40,$20,$10,$08,$04,$02,$01,$01,$02,$04,$08,$10,$20,$40,$80


        include "ledger.asm"
        STUB 6
        BANK 7
; ===================================================================== bank 7
; The old wire: its doors, and the rooms below the town.
Seven:  dex                     ; bank 1 asks for one of seven things
        bmi DoorBall
        bne .sv2
        jmp UseDoor
.sv2    dex
        bne .sv3
        jmp TunRoom
.sv3    dex
        bne .sv4
        jmp DoorHere
.sv4    dex
        bne .sv5
        jmp Key
.sv5    dex
        bne .sv6
        jmp Ending
.sv6    jmp Missed

; The old wire's doors: four, one in each district, each where an address
; stands, and each open once a customer has said where it is. Below them
; one passage of seven rooms runs under the town, with a ladder beneath
; each door and the wire along its roof. Rooms below are numbered from 64.
TUN0    = 64
TUNZ    = 70
OFFICE  = 71                    ; beyond the east end, behind its door
BOOKX   = 76                    ; the copy book, on the office floor
BOOKY   = 66
LADX    = 76                    ; a ladder
LADY    = 57                    ; low in the passage: keep high to drive past
; The chapel, the icehouse, the orchard, Kiln Row.
DRoom:  .byte DOOR0R,DOOR1R,DOOR2R,DOOR3R
DCol:   .byte DOOR0R%10,DOOR1R%10,DOOR2R%10,DOOR3R%10
DRow:   .byte DOOR0R/10,DOOR1R/10,DOOR2R/10,DOOR3R/10
DX:     .byte DOOR0X,DOOR1X,DOOR2X,DOOR3X
DY:     .byte DOOR0Y,DOOR1Y,DOOR2Y,DOOR3Y
DClue:  .byte $02,$08,$80,$10   ; the market, the ropewalk, the manor, the gasworks
DTun:   .byte 64,66,68,70
; Where the van comes up, and its facing: a place clear of the walls for
; all three vehicles, worked out from the rooms.
DSX:    .byte 23,27,32,27
DSY:    .byte 23,71,24,20
DSF:    .byte 2,2,1,2

; The van has come into a room of the town: note whether it has a door.
DoorHere:
        ldx #3
.dh     lda DRoom,x
        cmp room
        beq .dhy
        dex
        bpl .dh
        lda #0
        beq .dhs
.dhy    txa
        asl
        ora #$80
.dhs    sta tPF0
        lda wire
        and #$39
        ora tPF0
        sta wire-128
        rts

; Each frame in a room with a door, or below: the ball is the door, the
; ladder, or nothing.
DoorBall:
        lda #0
        sta pedDir
        bit room
        bvs .dbt
        lda wire
        lsr
        bcs .dbh                ; the van has just come up by it
        and #3
        tax
        lda clues
        and DClue,x
        beq .dbh
        lda DX,x
        sta ballX
        lda DY,x
        sta ballY
        rts
.dbt    lda room
        cmp #OFFICE
        bne .dbl
        lda wire                ; the office: the copy book, until taken
        and #$28
        bne .dbh
        lda rival
        and #$0F
        cmp #15
        beq .dbh
        lda #BOOKX
        sta ballX
        lda #BOOKY
        sta ballY
        rts
.dbl    jsr Ladder
        bne .dbh
        lda clues
        and DClue,x
        beq .dbh
        lda #LADX
        sta ballX
        lda #LADY
        sta ballY
        rts
.dbh    lda #$FF
        sta ballY
        rts

; Which door's ladder is in this room below? X, and equal if there is one.
Ladder: ldx #3
.lad    lda DTun,x
        cmp room
        beq .ladx
        dex
        bpl .lad
.ladx   rts

; The van has driven onto the door, or the ladder.
UseDoor:
        bit room
        bvs .up
        lda wire
        lsr
        and #3
        tax
        lda DTun,x
        sta room
        lda #100
        sta vanX
        lda #60
        sta vanY
        lda #36                 ; THE OLD WIRE
        sta sayQ
        bne .dsnd
.up     lda room
        cmp #OFFICE
        bne .climb
        lda wire                ; the copy book goes aboard
        ora #$20
        sta wire-128
        lda #40                 ; THE COPYBOOK
        sta sayQ
        lda #40
        sta sndT
        lda #12
        sta sndC
        lda #9
        sta sndF
        rts
.climb  jsr Ladder
        lda DRoom,x
        sta room
        lda DCol,x
        sta rx
        lda DRow,x
        sta ry
        lda DSX,x
        sta vanX
        lda DSY,x
        sta vanY
        lda DSF,x
        sta vanF
        lda wire                ; shut until the van leaves the room
        and #$38
        ora #$41
        sta wire-128
.dsnd   lda #20
        sta sndT
        lda #6
        sta sndC
        lda #12
        sta sndF
        rts

; A room below the town: rock above and below, the passage between, and
; the wire along its roof: a dot and a dash, and by the mirror a dash and
; a dot. That is the key. No people. The office is the same with a higher
; roof and a desk.
TunRoom:
        ldy #19
.tr     lda #$FF
        cpy #8
        bcs .trw
        cpy #3
        bcc .trw
        lda #0
.trw    sta RW,y
        sta RW+20,y
        sta RW+40,y
        dey
        bpl .tr
        lda room
        cmp #OFFICE
        beq .troff
        lda #$C0                ; the dot
        sta RW+2
        lda #$1F                ; the dash
        sta RW+22
        sta RW+42
        bne .trp
.troff  lda #0
        sta RW+1
        sta RW+21
        sta RW+41
        sta RW+2
        sta RW+22
        lda #$E0                ; the desk
        sta RW+42
.trp    lda #$FF
        sta wY
        sta wY+1
        sta wY+2
        sta wY+3
        sta ballY
        rts

; The button has gone down or come up. At the shut office door it is a
; telegraph key: a short press is a dot and a long one a dash, and the door
; opens to dot, dash, dash, dot. Returns 1 if the press was the key's.
Key:    lda room
        cmp #TUNZ
        bne .k0
        lda vanX
        cmp #150
        bne .k0
        lda mapUp
        bne .k0
        lda wire
        and #$10
        bne .k0
        bit fireW
        bmi .krel
        lda #120                ; down: the car's wait, idle below, counts
        sta carWait             ; the frames
        lda #$4F
        sta sndT
        lda #4
        sta sndC
        lda #17
        sta sndF
        lda #1
        rts
.k0     lda #0
        rts
.krel   lda fireW
        lsr
        lsr
        lsr
        lsr
        and #3
        tax
        lda carWait             ; let go within 12 frames: a dot
        cmp #109
        lda #0
        sta sndT
        rol
        eor KeyPat,x
        bne .kbad
        inx
        cpx #4
        beq .kopen
        lda fireW
        and #$CF
        sta tPF0
        txa
        asl
        asl
        asl
        asl
        ora tPF0
        sta fireW-128
        lda #1
        rts
.kbad   lda #38                 ; A SHUT DOOR
        sta sayQ
        lda #20
        sta sndT
        lda #6
        sta sndC
        lda #31
        sta sndF
        bne .kclr
.kopen  lda wire
        ora #$10
        sta wire-128
        lda #39                 ; THE OFFICE
        sta sayQ
        lda #40
        sta sndT
        lda #12
        sta sndC
        lda #14
        sta sndF
.kclr   lda fireW
        and #$CF
        sta fireW-128
        lda #1
        rts
KeyPat: .byte 1,0,0,1

        subroutine
; A parcel has been collected or delivered. If the copy book is aboard and
; this is the library, Pier 3 or the station, it is handed over, and the
; town is different afterwards.
;   Miss Tapper, at the library: the town reads its history, and the firm's
;     rank is FOUNDER. She will not open to a firm Mr Finch trusts.
;   Mr Finch, at Pier 3, if he trusts the firm: 500 in the bank, and
;     Sergeant Hale never looks away again.
;   Sergeant Hale, at the station: Mr Finch is taken, so no more plain
;     parcels, and Pronto shuts, so no job is lost to it.
Ending: lda wire
        and #$28
        cmp #$20
        bne .e0
        lda rival
        and #$0F
        tay                     ; Mr Finch's trust
        ldx tgt
        ifconst TESTEND
        ldx #TESTEND            ; a test build: every address is this one
        endif
        cpx #TAPPER
        bne .e1
        cpy #4
        bcs .e0
        lda wire
        and #$DF
        ora #$08
        sta wire-128
        lda #41                 ; RANK FOUNDER
        bne .esay
.e1     cpx #PIER3
        bne .e2
        cpy #4
        bcc .e0
        lda wire
        and #$D7
        sta wire-128
        lda rival
        ora #$0F
        sta rival-128
        sed
        clc
        lda cash
        adc #$05
        bcc .e99
        lda #$99
.e99    sta cash
        cld
        lda #42                 ; FINCH PAYS
        bne .esay
.e2     cpx #STATION
        bne .e0
        lda wire
        ora #$28
        sta wire-128
        lda rival
        and #$F0
        sta rival-128
        lda #43                 ; PRONTO SHUTS
.esay   sta sayQ
        lda #60
        sta sndT
        lda #12
        sta sndC
        lda #7
        sta sndF
.e0     rts

; The clock ran out. With a parcel aboard it is lost; with none, Pronto
; collected it and is paid for it.
Missed: lda #6
        sta sndC
        lda #33
        sta sndF
        lda #20
        sta sndT
        lda job
        beq .took
        sed
        clc
        lda lostD
        adc #1
        sta lostD-128
        cld
        lda fireW               ; and if it was a plain parcel, it is gone
        and #$BF
        sta fireW-128
        rts
.took   lda fireW
        tax
        and #$0F
        cmp #15
        beq .tfin
        inx
        stx fireW-128
.tfin   lda tgt                 ; a plain parcel left waiting: Mr Finch
        cmp #PIER3              ; thinks the less of the firm
        bne .trts
        lda rival
        tax
        and #$0F
        beq .trts
        cmp #15                 ; not once he has the copy book
        beq .trts
        dex
        stx rival-128
.trts   rts

        STUB 7
