function JorU(j, u) = select(defined("VER_U"), u, j)

!byetudlrHold = $15
!byetudlrFrame = $16
!axlr0000Hold = $17
!axlr0000Frame = $18
!Powerup = $19
!SavedPlayerPowerup = $0DB8
!SavedPlayerYoshi = $0DBA
!SavedPlayerItembox = $0DBC
!PlayerItembox = $0DC2
!YoshiColor = $13C7
!KeyholeTimer = $1434
!EndLevelTimer = $1493
!SPCIO2 = $1DFB

!ForceExit = $79

!BGM_DEATH = $09

!GameMode0E = JorU($A15C, $A1BE)
!GameMode14 = JorU($A178, $A1DA)

; hijacks ---------------------------------------------------------------------

ORG JorU($0092DA, $009345)
        dw overworld

ORG JorU($0092E6, $009351)
        dw level

; enable start-select
ORG JorU($00A205, $00A267)
        NOP #2

ORG JorU($00F5AA, $00F60A)
        JSL death
        NOP

; enter destroyed castle
ORG JorU($04915A, $04919B)
        NOP #4

; bank $00 --------------------------------------------------------------------

ORG $00FF93

overworld:
        JSL overworld_tick
        JMP !GameMode0E

level:
        JSL level_tick
        JMP !GameMode14

itembox_table:
        db $00, $01, $04, $02

powerup_table:
        db $00, $01, $03, $00, $02

yoshi_table:
        db $04, $00, $06, $08, $0A

print pc, " / 010000"
warnpc $010000

; bank $0F --------------------------------------------------------------------

BANK $00 ; data bank register is assumed to be 0
ORG $0FEF90

overworld_tick:
        LDA !axlr0000Frame
        BIT #$10
        BNE .powerup
        BIT #$20
        BNE .yoshi
        LDA !byetudlrFrame
        BIT #$20
        BNE .swap
        RTL

    ; if R is pressed, cycle through powerup
    .powerup:
        LDA !Powerup
        INC A
        CMP #$04
        BMI +
        LDA #$00
    +   STA !Powerup
        STA !SavedPlayerPowerup
        RTL

    ; if L is pressed, cycle through yoshi color
    .yoshi:
        LDX #$01
        LDA !SavedPlayerYoshi
        LSR A
        BCS +
        CMP #$05
        BPL +
        TAX
    +   LDA yoshi_table,X
        STA !YoshiColor
        STA !SavedPlayerYoshi
        RTL

    ; if select is pressed, swap powerup and item box powerup (if applicable)
    .swap:
        LDX !Powerup
        CPX #$04
        BPL +
        LDY !PlayerItembox
        CPY #$03
        BEQ +
        CPY #$05
        BPL +
        LDA itembox_table,X
        STA !PlayerItembox
        STA !SavedPlayerItembox
        LDA powerup_table,Y
        STA !Powerup
        STA !SavedPlayerPowerup
    +   RTL

level_tick:
        LDA !ForceExit
        BNE +
        LDA !byetudlrHold
        BIT #$20
        BEQ +
        LDA !axlr0000Hold
        BIT #$20
        BNE .normal_exit
        BIT #$10
        BNE .secret_exit
    +   RTL

    ; if L+select is pressed, perform normal exit immediately
    .normal_exit:
        LDA #$FF
        STA !ForceExit
        STA !EndLevelTimer
        RTL

    ; if R+select is pressed, perform secret exit immediately
    .secret_exit:
        LDA #$04
        STA !ForceExit
        STA !KeyholeTimer
        RTL

; if L+select or R+select is pressed, skip death process
death:
        LDA !ForceExit
        BNE .skip
        LDA #!BGM_DEATH
        STA !SPCIO2
        RTL
    .skip
        PLA
        PLA
        PLA
        RTL

print pc, " / 100000"
warnpc $100000
