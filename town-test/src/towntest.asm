; Dot & Dash, the town test: sixty rooms in a 32K cartridge.
;
; Test ROM 2 of the open-world game's spec. Drive anywhere in a town of 10
; rooms by 6. The line under the picture counts the rooms found and names a
; district on entering it. Hold fire for the map, which shows the rooms found.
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
mapW    = RW+64         ; the map: 6 rows of 6 playfield bytes, a block lit
mapR    = RR+64         ; for each room found
msgW    = RW+100        ; the text line's 12 letters, as places in Glyph
msgR    = RR+100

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
found   ds 1            ; rooms found, as two decimal digits
isNew   ds 1
msgId   ds 1            ; which message the line shows
msgT    ds 1            ; frames until it goes back to the count
carX    ds 1
carWait ds 1
stun    ds 1
sndT    ds 1
sndC    ds 1
sndF    ds 1
frame   ds 1
pedX    ds 3            ; three people: missile 0, missile 1 and the ball
pedY    ds 3
pedDir  ds 1
bgCol   ds 1
dX      ds 1            ; what the picture draws
dCarX   ds 1
vanCnt  ds 1
carCnt  ds 1
tCol    ds 1
tPF0    ds 1
tPF1    ds 1
tPF2    ds 1
colp    ds 2
vanP    ds 2
carP    ds 2
ptr     ds 2
txt     ds 30           ; the text line: six bytes across, five rows
txtCol  ds 1            ; the next byte across to make; 6 when the line is ready
txtRow  ds 1
txtLine ds 1
txtTmp  ds 1

; Every bank carries the same few instructions at the same address. Touching
; $FFF4 to $FFFB brings in bank 0 to 7, and the new bank's copy carries on.
ToKernel  = $FFD0
ToLogic   = $FFD6
Boot      = $FFDC
CopyRoom  = $FFE2

        mac STUB
        org {1}*$1000+$FD0
        rorg $FFD0
        bit $FFF4               ; ToKernel: bank 0 draws the town
        jmp Kernel
        bit $FFF5               ; ToLogic: bank 1 has the rules
        jmp AfterTown
        bit $FFF5               ; Boot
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
        .word Boot
        .word Boot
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
        cpy pedY+2
        php
        cpy pedY+1
        php
        cpy pedY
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
        STUB 0

; ===================================================================== bank 1
        BANK 1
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
        ldx #35                 ; no room found yet
.cm     sta mapW,x
        dex
        bpl .cm
        lda #STARTX
        sta rx
        lda #STARTY
        sta ry
        lda #STARTY*10+STARTX
        sta room
        lda #$FF                ; so the first room names its district
        sta dist
        lda #76
        sta vanX
        lda #43
        sta vanY
        lda #3
        sta vanF
        jsr NewRoom
        jsr Commit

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
        jmp Start
.noreset
        lda msgT                ; a message goes back to the count
        beq .nomsg
        dec msgT
        bne .nomsg
        ldx #0
        jsr Say
.nomsg
        lda INPT4               ; fire held: the map
        bmi .play
        jmp MapFrame
.play

; Did the last picture show the van touching something?
        bit CXP0FB
        bpl .nowall
        jmp .wall
.nowall bvs .ped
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
        jsr Restore
        jmp .moved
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
.mv     jmp .moved
.left   lda #2
        sta vanF
        dec vanX
        lda vanX
        cmp #1
        bne .mv
        lda rx
        beq .limL
        dec rx
        dec room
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
        lda rx
        cmp #9
        beq .limR
        inc rx
        inc room
        lda #2
        sta vanX
        jmp .entered
.limR   dec vanX
.limit  lda #120                ; the edge of town: the road goes on, the
        sta msgT                ; van does not
        lda msgId
        cmp #1
        beq .moved
        ldx #1
        jsr Say
        jmp .moved
.entered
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
.p2     lda frame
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
        lda #0
        sta AUDV1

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
        ldx dist
        lda SWCHB
        and #8
        beq .day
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
.sky    sta bgCol

; The van's picture for its facing, placed so that step Y reads the right row.
        ldy vanF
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
        lda CarCol,x
        sta COLUP1
        lda #$15                ; double width, and a missile 2 dots wide
        sta NUSIZ1
        lda carX
        sec
        sbc #1                  ; a double-width picture starts a dot late
        sta dCarX

        lda #$1E                ; a yellow van
        sta COLUP0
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
        sta WSYNC
        lda #0
        sta VBLANK
        sta COLUBK
        ldx #TOPGAP
.tg     sta WSYNC
        dex
        bne .tg
        lda bgCol
        sta COLUBK
        jmp ToKernel
TOPGAP  = 20                    ; set by measuring

Overscan:
.owait  lda INTIM
        bne .owait
        jmp Frame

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
        ldy #10
.ml     sta WSYNC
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
        bne .ml
        sta WSYNC
        lda #0
        sta PF0
        sta PF1
        sta PF2
        sta WSYNC
        sta WSYNC
        sta WSYNC
        txa
        clc
        adc #6
        tax
        cpx #36
        bne .mrow
        jsr Blink               ; put the van's room back as it was
        jsr MapEdge             ; and a line along the bottom
        lda #$31
        sta CTRLPF
        ldx #MAPBOT
.mb     sta WSYNC
        dex
        bne .mb
        jmp AfterTown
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

; On every other third of a second, turn the van's room's block over.
Blink:  lda frame
        and #16
        beq .nb
        ldx ry
        lda Times6,x
        ldx rx
        clc
        adc MapByte,x
        tay
        lda mapR,y
        eor MapMask,x
        sta mapW,y
.nb     rts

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
        jsr Compose
        jmp Overscan
TOVER   = 33                    ; set by measuring

; Make one byte across of the text line, two letters, if the line has
; changed. One a frame, so a new line takes six frames to appear.
Compose:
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

; Show message X. Message 0 is the count of rooms found.
Say:    stx msgId
        lda MsgLo,x
        sta ptr
        lda MsgHi,x
        sta ptr+1
        ldy #11
.say    lda (ptr),y
        sta msgW,y
        dey
        bpl .say
        txa
        bne .said
        lda found
        lsr
        lsr
        lsr
        lsr
        tay
        lda Times5,y
        clc
        adc #DIGIT0
        sta msgW+7
        lda found
        and #$0F
        tay
        lda Times5,y
        clc
        adc #DIGIT0
        sta msgW+8
.said   lda #0
        sta txtCol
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
        sta pedX
        lda #132
        sta pedX+1
        lda #54                 ; the top pavement
        sta pedY
        sta pedY+2
        lda #40                 ; the bottom pavement
        sta pedY+1
        lda #$FF
        sta pedDir
        lda room
        and #3
        tax
        lda CrossX,x
        sta pedX+2
        lda vanX                ; the car starts half a screen from the van
        clc
        adc #80
        jsr WrapX
        sta carX
        lda #0
        sta carWait
        sta isNew

        ldx room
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
        sed
        clc
        lda found
        adc #1
        sta found
        cld
        inc isNew
.known  ldx room
        lda RoomDist,x
        cmp dist
        beq .same
        sta dist                ; a new district: name it for a while
        clc
        adc #2
        tax
        lda #150
        sta msgT
        jmp Say
.same   lda isNew
        beq .nr
        lda msgId               ; the count is showing: bring it up to date
        bne .nr
        tax
        jmp Say
.nr     rts

; Bring A back into 0-159 after adding or taking away a little.
WrapX:  cmp #160
        bcc .ok
        cmp #208
        bcs .neg
        sbc #159
        rts
.neg    adc #159
.ok     rts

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

; The positioning routine's offset, measured: players, then missiles and ball.
PosFix: .byte 3,3,4,4,4
VanLo:  .byte <VanUp,<VanDn,<VanLt,<VanRt
VanHi:  .byte >VanUp,>VanDn,>VanLt,>VanRt
VanSize: .byte 0,0,5,5
VanOff: .byte 0,0,$FD,$FD         ; keeps the van's middle still as it turns
; Four kinds of traffic, taken in turn across the town. Cars keep left.
CarDX:  .byte 1,$FF,$FF,1
CarBack: .byte $F8,8,8,$F8
CarY:   .byte 50,42,42,50
CarCol: .byte $46,$AC,$0E,$C8
CrossX: .byte 56,100,120,64       ; where the third person crosses
ColBase: .byte 0,5,10,15,20,25
Times5: .byte 0,5,10,15,20,25,30,35,40,45
Times6: .byte 0,6,12,18,24,30
; A room's three blocks on the map: which of its row's six bytes, and which
; bits. Rooms are 4 blocks apart, so 10 fill the playfield's 40.
MapByte: .byte 0,1,1,2,2,3,4,4,5,5
MapMask: .byte $70,$E0,$0E,$07,$70,$70,$E0,$0E,$07,$70
DistCol: .byte $5A,$9A,$2A,$CA    ; the districts on the map
        include "text.inc"
        STUB 1

; ===================================================================== bank 2
        BANK 2
        include "town.inc"
        STUB 2

; ============================================================ banks 3 to 7
        BANK 3
        STUB 3
        BANK 4
        STUB 4
        BANK 5
        STUB 5
        BANK 6
        STUB 6
        BANK 7
        STUB 7
