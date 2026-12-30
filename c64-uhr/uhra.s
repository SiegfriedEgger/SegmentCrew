; C64 UHR in Maschinensprache, Stufe 1 (HH:MM, ohne Sekunden)
; Start: SYS 2064 (Autostart). Danach vier Ziffern eingeben: hhmm.
; Minuten zaehlen aus Bildwechseln (PAL, 50 Hz, 3000 Bilder = 1 Minute).

.setcpu "6502"

SCREEN = $0400
COLRAM = $D800
GETIN  = $FFE4

.segment "ZEROPAGE"
gptr:   .res 2
rp:     .res 2

.segment "BSS"
hh:     .res 1
mm:     .res 1
cnt:    .res 2
dsel:   .res 1
xcol:   .res 1
bits:   .res 1
mask:   .res 1
rowidx: .res 1
ones:   .res 1
digs:   .res 4
tmp:    .res 1
idx:    .res 1
f50:    .res 1
colon_on: .res 1
wtick:  .res 1
pos:    .res 1
shift:  .res 1

.segment "CODE"

start:
        ; Eingabeaufforderung "ZEIT?" (Bildschirmcodes)
        ldx #0
prompt_loop:
        lda prompt,x
        sta SCREEN,x
        inx
        cpx #5
        bne prompt_loop
        ; vier Ziffern einlesen (Index im Speicher, GETIN veraendert X)
        lda #0
        sta idx
getk:
        jsr GETIN
        cmp #0
        beq getk
        cmp #$30
        bcc getk
        cmp #$3A
        bcs getk
        sec
        sbc #$30
        ldx idx
        sta digs,x
        clc
        adc #$30
        sta SCREEN+6,x
        inc idx
        lda idx
        cmp #4
        bne getk

        ; hh = digs0*10 + digs1
        lda digs
        asl a
        sta tmp
        asl a
        asl a
        clc
        adc tmp
        clc
        adc digs+1
        cmp #24
        bcc hh_ok
        lda #0
hh_ok:
        sta hh

        ; mm = digs2*10 + digs3
        lda digs+2
        asl a
        sta tmp
        asl a
        asl a
        clc
        adc tmp
        clc
        adc digs+3
        cmp #60
        bcc mm_ok
        lda #0
mm_ok:
        sta mm

        lda #0
        sta $D020
        sta $D021
        lda #$17
        sta $D018
        ldx #0
clr:
        lda #32
        sta SCREEN,x
        sta SCREEN+$100,x
        sta SCREEN+$200,x
        sta SCREEN+$300,x
        lda #1
        sta COLRAM,x
        sta COLRAM+$100,x
        sta COLRAM+$200,x
        sta COLRAM+$300,x
        inx
        bne clr

        lda #0
        sta cnt
        sta cnt+1
        sta f50
        sta wtick
        sta pos
        sta shift
        jsr apply_shift
        lda #1
        sta colon_on
        jsr draw_all

mainloop:
        jsr wait_frame
        inc f50
        lda f50
        cmp #50
        bne no_sec
        lda #0
        sta f50
        lda colon_on
        eor #1
        sta colon_on
        jsr draw_colon
no_sec:
        inc wtick
        lda wtick
        cmp #12
        bne no_worker
        lda #0
        sta wtick
        jsr scroll_step
no_worker:
        inc cnt
        bne :+
        inc cnt+1
:
        lda cnt+1
        cmp #$0B
        bcc mainloop            ; unter 3000 Bildern
        bne tick                ; ueber 3000
        lda cnt
        cmp #$B8
        bcc mainloop            ; genau 3000 -> Minute vorbei
tick:
        lda #0
        sta cnt
        sta cnt+1
        inc mm
        lda mm
        cmp #60
        bcc tickdraw
        lda #0
        sta mm
        inc hh
        lda hh
        cmp #24
        bcc tickdraw
        lda #0
        sta hh
tickdraw:
        jsr shift_step
        jsr draw_all
        jmp mainloop

; Doppelpunkt an oder aus (Ziffer 10 = an, 11 = leer)
draw_colon:
        lda colon_on
        beq colon_off
        lda #10
        bne colon_do
colon_off:
        lda #11
colon_do:
        ldx #19
        jmp draw_digit

; Feinscroll gegen Einbrennen: jede Minute ein Pixel weiter (horizontal und vertikal)
shift_step:
        inc shift
        jsr apply_shift
        rts

apply_shift:
        lda shift
        and #7
        sta tmp
        lda $D016
        and #%11111000
        ora tmp
        sta $D016
        lda shift
        lsr a
        lsr a
        lsr a
        and #7
        sta tmp
        lda $D011
        and #%11111000
        ora tmp
        sta $D011
        rts

; Laufschrift in Zeile 17: Fenster aus scrmsg ab Position pos
WROW = $06A8
scroll_step:
        ldx #0
sc_loop:
        txa
        clc
        adc pos
        tay
        lda scrmsg,y
        sta WROW,x
        inx
        cpx #40
        bne sc_loop
        lda pos
        beq sc_wrap
        dec pos
        jmp sc_done
sc_wrap:
        lda #53
        sta pos
sc_done:
        rts

; Wartet, bis ein neues Bild beginnt (Rasterzeile 0 mit Bit 8 = 0)
wait_frame:
wf1:
        lda $D012
        bne wf1
        lda $D011
        bmi wf1
wf2:
        lda $D012
        beq wf2
        rts

; Zeichnet HH:MM in Zeile 10-14, Spalten 11,15,19(:),22,26
draw_all:
        lda hh
        jsr div10
        sta ones
        txa
        ldx #11
        jsr draw_digit
        lda ones
        ldx #15
        jsr draw_digit
        jsr draw_colon
        lda mm
        jsr div10
        sta ones
        txa
        ldx #22
        jsr draw_digit
        lda ones
        ldx #26
        jsr draw_digit
        rts

; A = Zahl (0..99) -> A = Einer, X = Zehner
div10:
        ldx #0
d10:
        cmp #10
        bcc d10done
        sbc #10
        inx
        jmp d10
d10done:
        rts

; A = Ziffer (0..10), X = Startspalte
draw_digit:
        sta dsel
        stx xcol
        asl a                   ; A = dsel * 5
        asl a
        clc
        adc dsel
        clc
        adc #<glyphs
        sta gptr
        lda #>glyphs
        adc #0
        sta gptr+1
        lda #$90                ; Bildschirmadresse Zeile 10 + Spalte
        clc
        adc xcol
        sta rp
        lda #$05
        adc #0
        sta rp+1
        ldx #0
rowloop:
        stx rowidx
        ldy rowidx
        lda (gptr),y
        sta bits
        lda #4
        sta mask
        ldy #0
colloop:
        lda bits
        and mask
        beq blank
        lda #160                ; ausgefuellter Block
        bne putc
blank:
        lda #32                 ; Leerzeichen
putc:
        sta (rp),y
        lsr mask
        iny
        cpy #3
        bne colloop
        lda rp
        clc
        adc #40
        sta rp
        lda rp+1
        adc #0
        sta rp+1
        ldx rowidx
        inx
        cpx #5
        bne rowloop
        rts

; 5 Zeilen pro Ziffer, 3 Spalten, Bit 4/2/1 = linke/mittlere/rechte Spalte
glyphs:
        .byte 7,5,5,5,7         ; 0
        .byte 2,6,2,2,7         ; 1
        .byte 7,1,7,4,7         ; 2
        .byte 7,1,7,1,7         ; 3
        .byte 5,5,7,1,1         ; 4
        .byte 7,4,7,1,7         ; 5
        .byte 7,4,7,5,7         ; 6
        .byte 7,1,1,1,1         ; 7
        .byte 7,5,7,5,7         ; 8
        .byte 7,5,7,1,7         ; 9
        .byte 0,2,0,2,0         ; Doppelpunkt
        .byte 0,0,0,0,0         ; leer

; Bildschirmcodes fuer "ZEIT?"
prompt:
        .byte 26,5,9,20,63

; Laufschrift: 40 Leerzeichen, "www.itteam.at" (Kleinbuchstaben), 40 Leerzeichen
scrmsg:
        .byte 32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32
        .byte 32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32
        .byte 23,23,23,46,9,20,20,5,1,13,46,1,20
        .byte 32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32
        .byte 32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32
