INCLUDE Irvine32.inc
INCLUDELIB winmm.lib

; External Windows API functions for audio
PlaySound PROTO,
    pszSound:PTR BYTE,
    hmod:DWORD,
    fdwSound:DWORD

; PlaySound flags
SND_FILENAME    EQU 00020000h
SND_ASYNC       EQU 00000001h
SND_LOOP        EQU 00000008h
SND_NOSTOP      EQU 00000010h

; ============================================================================
; CONSTANTS
; ============================================================================
SCREENWIDTH     EQU 120
SCREENHEIGHT    EQU 25
MAPWIDTH        EQU 120
MAPHEIGHT       EQU 20

; Colors
COLORBLACK      EQU 0
COLORBLUE       EQU 1
COLORGREEN      EQU 2
COLORCYAN       EQU 3
COLORRED        EQU 4
COLORMAGENTA    EQU 5
COLORBROWN      EQU 6
COLORWHITE      EQU 7
COLORGRAY       EQU 8
COLORLBLUE      EQU 9
COLORLGREEN     EQU 10
COLORLRED       EQU 12
COLORYELLOW     EQU 14

; Keys
KEYLEFT         EQU 61h
KEYRIGHT        EQU 64h
KEYJUMP         EQU 20h
KEYRUN          EQU 72h
KEYENTER        EQU 0Dh
KEYESC          EQU 1Bh
KEYPAUSE        EQU 70h
KEYUP           EQU 4800h      ; Up arrow (extended key)
KEYDOWN         EQU 5000h      ; Down arrow (extended key)
KEYFIRE         EQU 66h        ; 'f' key for fire

; Physics
GRAVITY         EQU 1
JUMPVELOCITY    EQU -3
MAXFALLSPEED    EQU 8
WALKSPEED       EQU 2
RUNSPEED        EQU 3
MAXJUMPHOLDFRAMES EQU 8       ; Max frames to hold jump for variable height

; Object types
OBJNONE         EQU 0
OBJGOOMBA       EQU 1
OBJKOOPA        EQU 2
OBJMUSHROOM     EQU 3
OBJGOLDENMUSH   EQU 4
OBJPARTICLE     EQU 5
OBJPIRANHA      EQU 6
OBJBOWSER       EQU 7
OBJFIREBALL     EQU 8
OBJFIREFLOWER   EQU 9
OBJMARIOFIREBALL EQU 10

MAXOBJECTS      EQU 40

; Menu
MENUSTART       EQU 0
MENUHIGHSCORE   EQU 1
MENUEXIT        EQU 2

; Level Select
LEVELSELLEVEL1  EQU 0
LEVELSELBOSS    EQU 1

.data

; === GAME STATE VARIABLES  ===
mariox          SDWORD 3
marioy          SDWORD 17           ; safe starting Y above ground (row 18 is ground)
mariovx         SDWORD 0
mariovy         SDWORD 0
marioonground   DWORD  1            ; start grounded
mariolives      DWORD  5         ; SUPER POWER: 5 lives
marioscore      DWORD  0
mariocoins      DWORD  0
marioinvincible DWORD  0        ; Invincibility timer
mariopowered    DWORD  0        ; Golden mushroom active
mariodir        SDWORD 1        ; 1 = right, -1 = left

camerax         SDWORD 0
currentlevel    DWORD  1
leveltimer      DWORD  400
framecounter    DWORD  0
gamerunning     DWORD  1
gamepaused      DWORD  0
levelcomplete   DWORD  0
mariofirepower  DWORD  0        ; 1 if Fire Mario
bowserhp        DWORD  5        ; Bowser's health
bowsermaxhp     DWORD  5
bowserhurttimer DWORD  0        ; Flash red when hit

keyleftheld     DWORD 0
keyrightheld    DWORD 0
keyjumpheld     DWORD 0
keyrunheld      DWORD 0
jumpheldframes  DWORD 0

menuselected    DWORD 0
highscore       DWORD 0
levelselected   DWORD 0

; Player name
playername      BYTE 21 DUP(0)      ; 20 chars + null terminator
nameprompt      BYTE "Enter your name: ",0

; Audio file paths
audioBgmTitle   BYTE "bgm_title.wav",0
audioBgmLevel1  BYTE "bgm_level2.wav",0
audioBgmBoss    BYTE "bgm_level4.wav",0
audioSfxCoin    BYTE "sfx_coin.wav",0
audioSfxJump    BYTE "sfx_jump.wav",0
audioSfxFireball BYTE "sfx_jump.wav",0 ; Reuse jump for now or add new
audioSfxPowerup BYTE "sfx_coin.wav",0 ; Reuse coin for now
audioSfxStomp   BYTE "sfx_jump.wav",0 ; Reuse jump for now

; Object array: type, x, y, vx, vy, state, timer (7 DWORDs per object)
objects         DWORD (MAXOBJECTS * 7) DUP(0)

prevmariox      SDWORD 3
prevmarioy      SDWORD 17
screendirty     DWORD  1

; ============================================================================
; LEVEL 1-1 DATA 
; ============================================================================
l1r0  BYTE "          ---                     ---                                    ---                    ---                     ",0
l1r1  BYTE "         (   )                   (   )                                  (   )                  (   )                    ",0
l1r2  BYTE "          ---                     ---               oooo                 ---                    ---                     ",0
l1r3  BYTE "                                                   oooooo                                                               ",0
l1r4  BYTE "                                                                                                    ####                ",0
l1r5  BYTE "                      ?    ?    ?                              o   o   o                          ######               ",0
l1r6  BYTE "                                                               o   o   o                         ########              ",0
l1r7  BYTE "                                                                                                ##########             ",0
l1r8  BYTE "                               ooo                    oooo                  -------                                     ",0
l1r9  BYTE "                              ooooo                  ######                                                             ",0
l1r10 BYTE "            ?                                                                                                           ",0
l1r11 BYTE "           ooo                          ?                                             o  o  o                           ",0
l1r12 BYTE "          ooooo              ----      ooo              o                            -------                            ",0
l1r13 BYTE "         ooooooo                      ooooo            ooo                                                              ",0
l1r14 BYTE "        #########                    ooooooo     ?    ooooo         ???????            ########                         ",0
l1r15 BYTE "                         ######                 ooo                -------                                   ####      ",0
l1r16 BYTE "                                              ######                                                      ########|>    ",0
l1r17 BYTE "           o  o  o       ooooo      o  o  o                ooooo            o  o  o                  ############|     ",0
l1r18 BYTE "===============================HH========================================================HH============================",0
l1r19 BYTE "===============================HH========================================================HH============================",0

lv1map DWORD l1r0,l1r1,l1r2,l1r3,l1r4,l1r5,l1r6,l1r7,l1r8,l1r9,l1r10,l1r11,l1r12,l1r13,l1r14,l1r15,l1r16,l1r17,l1r18,l1r19

; ============================================================================
; LEVEL 1-2 DATA 
; ============================================================================
l2r0  BYTE "########################################################################################################################",0
l2r1  BYTE "########################################################################################################################",0
l2r2  BYTE "                                                                                                                        ",0
l2r3  BYTE "                                                                                                                        ",0
l2r4  BYTE "                                                              o                                                         ",0
l2r5  BYTE "                      ?    ?                                 ooo              ?    ?    ?                               ",0
l2r6  BYTE "                                                            ooooo                                                       ",0
l2r7  BYTE "                                            -----                           --------                                    ",0
l2r8  BYTE "                                                                                              o                         ",0
l2r9  BYTE "                               ----                                                      --------                       ",0
l2r10 BYTE "                                                                                                                        ",0
l2r11 BYTE "           o                                                         o                                                  ",0
l2r12 BYTE "          ooo           o                      o                    ooo                o                                ",0
l2r13 BYTE "         -----         ---      o  o  o       ---                  -----              ---              -----           ",0
l2r14 BYTE "                                                                                                                        ",0
l2r15 BYTE "                                                                          o   o   o                           ####      ",0
l2r16 BYTE "                                                                          -------                       ########|>    ",0
l2r17 BYTE "                                                                                                    ############|     ",0
l2r18 BYTE "========================================================================================================================",0
l2r19 BYTE "========================================================================================================================",0

lv2map DWORD l2r0,l2r1,l2r2,l2r3,l2r4,l2r5,l2r6,l2r7,l2r8,l2r9,l2r10,l2r11,l2r12,l2r13,l2r14,l2r15,l2r16,l2r17,l2r18,l2r19

currentlevelmap DWORD OFFSET lv1map

; ============================================================================
; STRINGS 
; ============================================================================
title1 BYTE "        _____ _    _ _____  ______ _____     __  __          _____  _____ ____  ",0
title2 BYTE "       / ____| |  | |  __ \|  ____|  __ \   |  \/  |   /\   |  __ \|_   _/ __ \ ",0
title3 BYTE "      | (___ | |  | | |__) | |__  | |__) |  | \  / |  /  \  | |__) | | || |  | |",0
title4 BYTE "       \___ \| |  | |  ___/|  __| |  _  /   | |\/| | / /\ \ |  _  /  | || |  | |",0
title5 BYTE "       ____) | |__| | |    | |____| | \ \   | |  | |/ ____ \| | \ \ _| || |__| |",0
title6 BYTE "      |_____/ \____/|_|    |______|_|  \_\  |_|  |_/_/    \_\_|  \_\_____\____/ ",0
title7 BYTE "                                BROS                                             ",0
rollt  BYTE "                       ROLL NUMBER: i240651 (SUPER POWER MARIO)           ",0
pow1   BYTE "               5 Lives | Golden Mushroom (Y) | Invincibility + Aura         ",0
presst BYTE "                     Press ENTER to continue...                          ",0

menut BYTE "                          === MAIN MENU ===                              ",0
menu1 BYTE "                             > START GAME                                 ",0
menu2 BYTE "                               HIGH SCORE                                 ",0
menu3 BYTE "                                  EXIT                                    ",0

inst BYTE "                         === INSTRUCTIONS ===                            ",0
ins1 BYTE "              CONTROLS: A/D-Move | SPACE-Jump | R-Run | P-Pause            ",0
ins2 BYTE "              COLLECT: Coins(o), Hit ?-blocks for power-ups                ",0
ins3 BYTE "              STOMP: Enemies (g,k,p) from above | Avoid pipes (HH)         ",0
ins4 BYTE "              GOLDEN MUSHROOM (Y): +1000 pts, 5 sec invincibility + aura!  ",0
ins5 BYTE "              GOAL: Complete both levels, reach flag (|>)                  ",0
ins6 BYTE "                     Press ENTER to start...                              ",0

hudsc BYTE "SCORE:",0
hudco BYTE " COINS:",0
hudwr BYTE " WORLD:",0
w11   BYTE "1-1",0
w12   BYTE "1-2",0
hudtm BYTE " TIME:",0
hudlv BYTE " LIVES:x",0
hudnm BYTE " PLAYER:",0

paust BYTE "                ================= PAUSED ==================             ",0 
paus1 BYTE "                             > RESUME                                     ",0
paus2 BYTE "                               EXIT TO MENU                               ",0

hst BYTE "                ================= HIGH SCORE ==================           ",0
hss BYTE "                        HIGHEST SCORE: ",0
hsb BYTE "                     Press ENTER to go back...                           ",0

gmovm BYTE "                          === GAME OVER ===                              ",0
gmovs BYTE "                        YOUR SCORE: ",0
lvcmpm BYTE "   =================== LEVEL COMPLETE! ===================             ",0
lvcmps BYTE "                The next adventure awaits...                           ",0
gwonm BYTE "     ================== CONGRATULATIONS! YOU WON! ==================    ",0
gwons BYTE "                      Final Score: ",0
gwonb BYTE "                     Press ENTER to continue...                         ",0

; Level selection screen
lvselh BYTE "               ============== SELECT LEVEL ==============              ",0
lvsel1 BYTE "                          > Level 1-1 (Normal)                         ",0
lvsel2 BYTE "                            Level 1-2 (Boss)                           ",0
lvseli BYTE "                   Use UP/DOWN arrows, ENTER to select                 ",0

; Persistence
hsFile      BYTE "highscore.dat",0
.code

DrawObjectAt PROTO row:DWORD, col:DWORD

; =====================================================================
; PlayTitleMusic - Play title screen music (looping)
; =====================================================================
PlayTitleMusic PROC USES eax
    INVOKE PlaySound, ADDR audioBgmTitle, NULL, SND_FILENAME OR SND_ASYNC OR SND_LOOP
    ret
PlayTitleMusic ENDP

; =====================================================================
; PlayLevel1Music - Play Level 1 music (looping)
; =====================================================================
PlayLevel1Music PROC USES eax
    INVOKE PlaySound, ADDR audioBgmLevel1, NULL, SND_FILENAME OR SND_ASYNC OR SND_LOOP
    ret
PlayLevel1Music ENDP

; =====================================================================
; PlayBossMusic - Play Boss level music (looping)
; =====================================================================
PlayBossMusic PROC USES eax
    INVOKE PlaySound, ADDR audioBgmBoss, NULL, SND_FILENAME OR SND_ASYNC OR SND_LOOP
    ret
PlayBossMusic ENDP

; =====================================================================
; StopMusic - Stop all music
; =====================================================================
StopMusic PROC USES eax
    INVOKE PlaySound, NULL, NULL, 0
    ret
StopMusic ENDP

PlayPowerupSound PROC
    INVOKE PlaySound, ADDR audioSfxPowerup, NULL, SND_FILENAME OR SND_ASYNC OR SND_NOSTOP
    ret
PlayPowerupSound ENDP

; =====================================================================
; PlayCoinSound - Play coin collection sound effect
; =====================================================================
PlayCoinSound PROC USES eax
    INVOKE PlaySound, ADDR audioSfxCoin, NULL, SND_FILENAME OR SND_ASYNC OR SND_NOSTOP
    ret
PlayCoinSound ENDP

; =====================================================================
; PlayJumpSound - Play jump sound effect
; =====================================================================
PlayJumpSound PROC USES eax
    INVOKE PlaySound, ADDR audioSfxJump, NULL, SND_FILENAME OR SND_ASYNC OR SND_NOSTOP
    ret
PlayJumpSound ENDP


SetColor PROC
    push eax
    movzx eax, al
    call SetTextColor
    pop eax
    ret
SetColor ENDP

ClearScreen PROC
    ; Reset to white text on black background before clearing
    mov al,COLORWHITE
    call SetColor
    call Clrscr
    ret
ClearScreen ENDP

DrawBox PROC USES eax ebx ecx edx
    push eax
    call SetColor
    pop eax
    movzx ecx, bh
dbrows:
    push ecx
    push edx
    call Gotoxy
    movzx ecx, bl
dbcols:
    mov al, 219
    call WriteChar
    loop dbcols
    pop edx
    inc dh
    pop ecx
    loop dbrows
    mov al, COLORWHITE
    call SetColor
    ret
DrawBox ENDP

ShowTitleScreen PROC USES edx
    call PlayTitleMusic         ; Start title music
    call ClearScreen
    
    mov al,COLORLRED
    call SetColor
    mov dh,2
    mov dl,0
    call Gotoxy
    mov edx,OFFSET title1
    call WriteString
    call Crlf
    mov edx,OFFSET title2
    call WriteString
    call Crlf
    mov edx,OFFSET title3
    call WriteString
    call Crlf
    mov edx,OFFSET title4
    call WriteString
    call Crlf
    mov edx,OFFSET title5
    call WriteString
    call Crlf
    mov edx,OFFSET title6
    call WriteString
    call Crlf
    
    mov al,COLORYELLOW
    call SetColor
    mov edx,OFFSET title7
    call WriteString
    call Crlf
    call Crlf
    
    mov al,COLORWHITE
    call SetColor
    mov edx,OFFSET rollt
    call WriteString
    call Crlf
    
    mov al,COLORLGREEN
    call SetColor
    mov edx,OFFSET pow1
    call WriteString
    call Crlf
    call Crlf
    call Crlf
    
    mov edx,OFFSET presst
    call WriteString
    
    mov al,COLORWHITE
    call SetColor
    call ReadChar
    ret
ShowTitleScreen ENDP

ShowMainMenu PROC USES eax edx
menuloop:
    call ClearScreen
    
    mov al,COLORYELLOW
    call SetColor
    mov dh,5
    mov dl,0
    call Gotoxy
    mov edx,OFFSET menut
    call WriteString
    
    mov al,COLORWHITE
    call SetColor
    
    mov dh,10
    mov dl,0
    call Gotoxy
    cmp menuselected,MENUSTART
    jne mns1
    mov al,COLORLGREEN
    call SetColor
    mov edx,OFFSET menu1
    call WriteString
    mov al,COLORWHITE
    call SetColor
    jmp mo2
mns1:
    mov edx,OFFSET menu1
    add edx,2
    call WriteString
    
mo2:
    mov dh,12
    mov dl,0
    call Gotoxy
    cmp menuselected,MENUHIGHSCORE
    jne mns2
    mov al,COLORLGREEN
    call SetColor
    mov edx,OFFSET menu2
    call WriteString
    mov al,COLORWHITE
    call SetColor
    jmp mo3
mns2:
    mov edx,OFFSET menu2
    add edx,2
    call WriteString
    
mo3:
    mov dh,14
    mov dl,0
    call Gotoxy
    cmp menuselected,MENUEXIT
    jne mns3
    mov al,COLORLGREEN
    call SetColor
    mov edx,OFFSET menu3
    call WriteString
    mov al,COLORWHITE
    call SetColor
    jmp mw
mns3:
    mov edx,OFFSET menu3
    add edx,2
    call WriteString
    
mw:
    call ReadChar
    cmp ax,KEYUP        ; Arrow keys use extended scan codes (AX)
    je mup
    cmp ax,KEYDOWN      ; Arrow keys use extended scan codes (AX)
    je mdn
    cmp al,KEYENTER
    je msl
    jmp menuloop
    
mup:
    dec menuselected
    cmp menuselected,0
    jge menuloop
    mov menuselected,MENUEXIT
    jmp menuloop
    
mdn:
    inc menuselected
    cmp menuselected,2
    jle menuloop
    mov menuselected,MENUSTART
    jmp menuloop
    
msl:
    mov eax,menuselected
    cmp eax,MENUSTART
    je mst
    cmp eax,MENUHIGHSCORE
    je mhs
    jmp mex
    
mst:
    call ShowInstructions
    ret
    
mhs:
    call ShowHighScore
    jmp menuloop
    
mex:
    mov gamerunning,0
    ret
ShowMainMenu ENDP

ShowInstructions PROC USES edx
    call ClearScreen
    
    mov al,COLORYELLOW
    call SetColor
    mov dh,4
    mov dl,0
    call Gotoxy
    mov edx,OFFSET inst
    call WriteString
    
    mov al,COLORWHITE
    call SetColor
    mov dh,8
    mov dl,0
    call Gotoxy
    mov edx,OFFSET ins1
    call WriteString
    call Crlf
    mov edx,OFFSET ins2
    call WriteString
    call Crlf
    mov edx,OFFSET ins3
    call WriteString
    call Crlf
    
    mov al,COLORYELLOW
    call SetColor
    mov edx,OFFSET ins4
    call WriteString
    call Crlf
    
    mov al,COLORWHITE
    call SetColor
    mov edx,OFFSET ins5
    call WriteString
    call Crlf
    call Crlf
    call Crlf
    
    mov al,COLORLGREEN
    call SetColor
    mov edx,OFFSET ins6
    call WriteString
    
    mov al,COLORWHITE
    call SetColor
    call ReadChar
    ret
ShowInstructions ENDP

ShowHighScore PROC USES eax edx
    call ClearScreen
    
    mov al,COLORYELLOW
    call SetColor
    mov dh,8
    mov dl,0
    call Gotoxy
    mov edx,OFFSET hst
    call WriteString
    
    mov al,COLORWHITE
    call SetColor
    mov dh,12
    mov dl,0
    call Gotoxy
    mov edx,OFFSET hss
    call WriteString
    
    mov al,COLORLGREEN
    call SetColor
    mov eax,highscore
    call WriteDec
    
    mov al,COLORWHITE
    call SetColor
    mov dh,18
    mov dl,0
    call Gotoxy
    mov edx,OFFSET hsb
    call WriteString
    call ReadChar
    ret
ShowHighScore ENDP

ShowPauseMenu PROC USES eax edx
    mov al,COLORYELLOW
    call SetColor
    mov dh,11
    mov dl,0
    call Gotoxy
    mov edx,OFFSET paust
    call WriteString
    
    mov al,COLORWHITE
    call SetColor
    mov dh,13
    mov dl,0
    call Gotoxy
    mov edx,OFFSET paus1
    call WriteString
    
    mov dh,14
    mov dl,0
    call Gotoxy
    mov edx,OFFSET paus2
    call WriteString
    
    call ReadChar
    cmp al,KEYPAUSE
    je pr
    cmp al,KEYENTER
    je pr
    cmp al,KEYESC
    je px
    jmp pr
    
px:
    mov gamerunning,0
    
pr:
    xor gamepaused,1
    ret
ShowPauseMenu ENDP




; =====================================================================
; InitLevel   reset Mario, camera, timer and spawn enemies
; =====================================================================
InitLevel PROC USES eax ebx ecx edx esi
    mov mariox,3
    mov marioy,17            ; spawn at safe row 17 (above ground at row 18)
    mov mariovx,0
    mov mariovy,0
    mov marioonground,1      ; start grounded
    mov marioinvincible,0
    mov mariopowered,0
    mov camerax,0
    mov leveltimer,400
    mov levelcomplete,0
    mov screendirty,1
    mov mariofirepower,0
    mov bowserhp,5
    mov bowserhurttimer,0

    ; Select current map and play appropriate music
    mov eax,currentlevel
    cmp eax,1
    jne il2
    mov currentlevelmap,OFFSET lv1map
    call PlayLevel1Music        ; Play Level 1 music
    jmp ilc
il2:
    mov currentlevelmap,OFFSET lv2map
    call PlayBossMusic          ; Play Boss level music
ilc:

    ; Clear objects array
    lea esi,objects
    mov ecx,MAXOBJECTS
zero_objs:
    mov dword ptr [esi],0
    mov dword ptr [esi+4],0
    mov dword ptr [esi+8],0
    mov dword ptr [esi+12],0
    mov dword ptr [esi+16],0
    mov dword ptr [esi+20],0
    mov dword ptr [esi+24],0
    add esi,28
    loop zero_objs

    ; Spawn enemies for each level
    mov eax,currentlevel
    cmp eax,1
    jne ils2

    ; ---------- Level 1-1 enemies ----------
    push -1
    push 17
    push 20
    push OBJGOOMBA
    call SpawnEnemy

    push 1
    push 17
    push 35
    push OBJGOOMBA
    call SpawnEnemy

    push -1
    push 17
    push 50
    push OBJKOOPA
    call SpawnEnemy

    push 1
    push 17
    push 70
    push OBJGOOMBA
    call SpawnEnemy

    push -1
    push 17
    push 85
    push OBJKOOPA
    call SpawnEnemy

    push 1
    push 17
    push 100
    push OBJGOOMBA
    call SpawnEnemy
    
    push -1
    push 17
    push 110
    push OBJKOOPA
    call SpawnEnemy
    jmp ild

ils2:
    ; ---------- Level 1-2 BOSS LEVEL ----------
    ; Spawn Bowser at center (boss character) - moves in 10 block area
    push 1              ; direction: 1 = moving right initially
    push 9
    push 60
    push OBJBOWSER
    call SpawnEnemy
    
    ; Regular enemies (3 max)
    push -1
    push 17
    push 40
    push OBJKOOPA
    call SpawnEnemy

    push 0
    push 17
    push 62
    push OBJPIRANHA
    call SpawnEnemy

    push 1
    push 17
    push 80
    push OBJGOOMBA
    call SpawnEnemy

ild:
    ret
InitLevel ENDP



; =====================================================================
; SpawnEnemy(type, x, y, dir)   called with 4 pushes, callee cleans
; =====================================================================
SpawnEnemy PROC
    push ebp
    mov  ebp,esp

    ; save registers
    push eax
    push ebx
    push ecx
    push edx
    push esi

    ; parameters
    mov eax,[ebp+8]      ; objtype
    mov ebx,[ebp+12]     ; x
    mov ecx,[ebp+16]     ; y
    mov edx,[ebp+20]     ; dir
    
    push ecx             ; SAVE Y coordinate before using ecx as loop counter

    ; find free slot
    lea esi,objects
    mov ecx,MAXOBJECTS
se_find:
    cmp dword ptr [esi],OBJNONE
    je  se_slot
    add esi,28
    loop se_find
    pop ecx              ; clean stack before returning
    jmp se_done          ; no free slot

se_slot:
    pop ecx              ; RESTORE Y coordinate
    mov [esi],eax        ; type
    mov [esi+4],ebx      ; x
    mov [esi+8],ecx      ; y - now correct!
    mov [esi+12],edx     ; vx / direction
    mov dword ptr [esi+16],0
    mov dword ptr [esi+20],0
    mov dword ptr [esi+24],0

se_done:
    ; restore
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    mov esp,ebp
    pop ebp
    ret 16               ; clean 4 dword params
SpawnEnemy ENDP

; =====================================================================
; SpawnPowerup(type, px, py)   callee cleans stack
; =====================================================================
SpawnPowerup PROC
    push ebp
    mov  ebp,esp

    push eax
    push ebx
    push ecx
    push edx
    push esi

    mov eax,[ebp+8]      ; ptype
    mov ebx,[ebp+12]     ; px
    mov ecx,[ebp+16]     ; py

    lea esi,objects
    mov edx,MAXOBJECTS
sp_find:
    cmp dword ptr [esi],OBJNONE
    je  sp_slot
    add esi,28
    dec edx
    jnz sp_find
    jmp sp_done          ; no free slot

sp_slot:
    mov [esi],eax        ; type
    mov [esi+4],ebx      ; x
    dec ecx              ; spawn just above block
    mov [esi+8],ecx      ; y
    mov dword ptr [esi+12],1     ; vx
    mov dword ptr [esi+16],-3    ; vy
    mov dword ptr [esi+20],0     ; state
    mov dword ptr [esi+24],0     ; timer

sp_done:
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    mov esp,ebp
    pop ebp
    ret 12               ; 3 dword params
SpawnPowerup ENDP

; =====================================================================
; SpawnParticle   golden aura particles around Mario
; =====================================================================
; =====================================================================
; SpawnFireball(bowserX, bowserY, targetX, targetY)   callee cleans stack
; =====================================================================
SpawnFireball PROC
    push ebp
    mov  ebp,esp

    push eax
    push ebx
    push ecx
    push edx
    push esi

    mov eax,[ebp+8]      ; bowserX
    mov ebx,[ebp+12]     ; bowserY
    mov ecx,[ebp+16]     ; targetX (Mario's X)
    mov edx,[ebp+20]     ; targetY (Mario's Y)

    ; Find a free object slot
    lea esi,objects
    push ecx
    mov ecx,MAXOBJECTS
sf_find:
    cmp dword ptr [esi],OBJNONE
    je  sf_slot
    add esi,28
    loop sf_find
    pop ecx
    jmp sf_done

sf_slot:
    pop ecx
    mov dword ptr [esi],OBJFIREBALL
    mov [esi+4],eax      ; start at bowser's X
    mov [esi+8],ebx      ; start at bowser's Y
    
    ; Calculate velocity toward Mario
    ; vx = (targetX - bowserX) / 5  (approximate direction)
    sub ecx,eax          ; ecx = targetX - bowserX
    sar ecx,2            ; divide by 4 for speed
    cmp ecx,0
    je sf_vx_zero
    jmp sf_set_vx
sf_vx_zero:
    mov ecx,1            ; default to moving right if directly above/below
sf_set_vx:
    mov [esi+12],ecx     ; vx
    
    ; vy = (targetY - bowserY) / 5
    sub edx,ebx          ; edx = targetY - bowserY
    sar edx,2            ; divide by 4 for speed
    mov [esi+16],edx     ; vy
    
    mov dword ptr [esi+20],0     ; state
    mov dword ptr [esi+24],60    ; lifetime (60 frames)

sf_done:
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    mov esp,ebp
    pop ebp
    ret 16               ; 4 dword params
SpawnFireball ENDP

; =====================================================================
; SpawnMarioFireball(x, y, dir)
; =====================================================================
SpawnMarioFireball PROC
    push ebp
    mov  ebp,esp
    push eax
    push ebx
    push ecx
    push esi

    mov eax,[ebp+8]      ; x
    mov ebx,[ebp+12]     ; y
    mov ecx,[ebp+16]     ; dir

    ; Find free slot
    lea esi,objects
    mov edx,MAXOBJECTS
smf_find:
    cmp dword ptr [esi],OBJNONE
    je  smf_slot
    add esi,28
    dec edx
    jnz smf_find
    jmp smf_done

smf_slot:
    mov dword ptr [esi],OBJMARIOFIREBALL
    mov [esi+4],eax      ; x
    mov [esi+8],ebx      ; y
    
    ; vx = dir * 2
    mov eax,ecx
    shl eax,1            ; slow fireball speed 2
    mov [esi+12],eax     ; vx
    
    mov dword ptr [esi+16],2     ; vy (slight downward arc or bounce)
    mov dword ptr [esi+20],0     ; state
    mov dword ptr [esi+24],40    ; lifetime

    call PlayFireballSound       ; New sound or reuse

smf_done:
    pop esi
    pop ecx
    pop ebx
    pop eax
    mov esp,ebp
    pop ebp
    ret 12
SpawnMarioFireball ENDP

; Procedure to play fireball sound
PlayFireballSound PROC
    INVOKE PlaySound, ADDR audioSfxFireball, NULL, SND_FILENAME OR SND_ASYNC OR SND_NOSTOP
    ret
PlayFireballSound ENDP

SpawnParticle PROC USES eax ebx ecx edx esi
    call Randomize

    ; find a free object slot
    lea esi,objects
    mov ecx,MAXOBJECTS
sp_find:
    cmp dword ptr [esi],OBJNONE
    je  sp_slot
    add esi,28
    loop sp_find
    jmp sp_done

sp_slot:
    mov dword ptr [esi],OBJPARTICLE

    ; random x = mariox + (RandomRange(5) - 2)
    mov eax,5
    call RandomRange
    sub eax,2
    add eax,mariox
    mov [esi+4],eax

    ; random y = marioy + (RandomRange(3) - 1)
    mov eax,3
    call RandomRange
    sub eax,1
    add eax,marioy
    mov [esi+8],eax

    ; random vx = RandomRange(3) - 1
    mov eax,3
    call RandomRange
    sub eax,1
    mov [esi+12],eax

    mov dword ptr [esi+16],-2    ; vy
    mov dword ptr [esi+20],0     ; state
    mov dword ptr [esi+24],20    ; lifetime
sp_done:
    ret
SpawnParticle ENDP


GetTile PROC USES ebx ecx edx esi
    cmp eax,0
    jl gt_oob
    cmp eax,MAPHEIGHT
    jge gt_oob
    cmp ebx,0
    jl gt_oob
    cmp ebx,MAPWIDTH
    jge gt_oob
    
    mov esi,currentlevelmap
    shl eax,2
    add esi,eax
    mov esi,[esi]
    add esi,ebx
    mov al,[esi]
    ret

gt_oob:
    mov al,' '
    ret
GetTile ENDP


IsSolid PROC
    cmp al,'='
    je is_sld
    cmp al,'#'
    je is_sld
    cmp al,'H'
    je is_sld
    cmp al,'?'
    je is_sld
    cmp al,'-'
    je is_sld
    xor eax,eax
    ret
is_sld:
    mov eax,1
    ret
IsSolid ENDP

CollectCoin PROC USES eax ebx ecx edx esi
    ; Check coin at Mario's exact position
    mov eax,marioy
    mov ebx,mariox
    call CheckAndCollectCoinAt
    
    ; Check coin above Mario (for jumping through coins)
    mov eax,marioy
    dec eax
    cmp eax,0
    jl cc_check_below
    mov ebx,mariox
    call CheckAndCollectCoinAt
    
cc_check_below:
    ; Check coin below Mario (for falling through coins)
    mov eax,marioy
    inc eax
    cmp eax,MAPHEIGHT
    jge cc_check_left
    mov ebx,mariox
    call CheckAndCollectCoinAt
    
cc_check_left:
    ; Check coin to the left
    mov eax,marioy
    mov ebx,mariox
    dec ebx
    cmp ebx,0
    jl cc_check_right
    call CheckAndCollectCoinAt
    
cc_check_right:
    ; Check coin to the right
    mov eax,marioy
    mov ebx,mariox
    inc ebx
    cmp ebx,MAPWIDTH
    jge cc_done
    call CheckAndCollectCoinAt
    
cc_done:
    ret
CollectCoin ENDP

; Helper: Check and collect coin at specific position (eax=y, ebx=x)
CheckAndCollectCoinAt PROC USES eax ebx esi
    mov esi,currentlevelmap
    shl eax,2
    add esi,eax
    mov esi,[esi]
    add esi,ebx
    cmp BYTE PTR[esi],'o'
    jne ccca_no
    mov BYTE PTR[esi],' '
    inc mariocoins
    add marioscore,100
    call PlayCoinSound          ; Play coin collection sound
ccca_no:
    ret
CheckAndCollectCoinAt ENDP

; =====================================================================
; CheckQuestionBlock   handle hit ? block above Mario
; =====================================================================
CheckQuestionBlock PROC USES eax ebx ecx edx esi
    ; tile one row above Mario
    mov eax,marioy
    dec eax
    mov ebx,mariox

    push eax
    push ebx
    call GetTile
    pop ebx
    pop ecx
    cmp al,'?'
    jne cq_no

    ; decide which power?up
    call Randomize
    mov eax,12
    call RandomRange
    cmp eax,9
    jge cq_gold
    cmp eax,6
    jge cq_flower

    ; normal mushroom
    push marioy
    push mariox
    push OBJMUSHROOM
    call SpawnPowerup
    jmp cq_clear

cq_flower:
    ; fire flower
    push marioy
    push mariox
    push OBJFIREFLOWER
    call SpawnPowerup
    jmp cq_clear

cq_gold:
    ; golden mushroom
    push marioy
    push mariox
    push OBJGOLDENMUSH
    call SpawnPowerup

cq_clear:
    ; clear the ? block
    mov eax,marioy
    dec eax
    mov esi,currentlevelmap
    shl eax,2
    add esi,eax
    mov esi,[esi]
    add esi,ebx
    mov BYTE PTR [esi],' '      ; used block

cq_no:
    ret
CheckQuestionBlock ENDP


; =====================================================================
; PlaceMarioOnGround: snap Mario so his feet are on top of the first
; solid tile below, ensuring the tile below is solid and his tile is empty.
; =====================================================================
PlaceMarioOnGround PROC USES eax ebx ecx edx esi
    mov ebx,mariox           ; column to test
    mov edx,1                ; start from row 1 (so row-1 exists)

pm_loop:
    cmp edx,MAPHEIGHT-1
    jge pm_done              ; no safe spot found

    ; Check current row (edx) is solid
    mov eax,edx
    mov ebx,mariox
    call GetTile
    call IsSolid
    cmp eax,1
    jne pm_next_row

    ; Check row above (edx-1) is empty
    mov eax,edx
    dec eax
    mov ebx,mariox
    call GetTile
    call IsSolid
    cmp eax,0
    jne pm_next_row

    ; Place Mario on the empty row above the solid tile
    mov marioy,edx
    dec marioy               ; marioy = edx-1
    mov marioonground,1
    mov mariovy,0
    ret

pm_next_row:
    inc edx
    jmp pm_loop

pm_done:
    ret
PlaceMarioOnGround ENDP


HandleInput PROC USES eax edx ecx
    mov eax,keyjumpheld
    push eax
    mov keyjumpheld,0
    
    ; Reset movement keys every frame so they must be held down
    mov keyleftheld,0
    mov keyrightheld,0
    mov keyrunheld,0
    
    mov ecx,5
    
hi_read:
    push ecx
    call ReadKey
    pop ecx
    jz hi_done
    
    cmp al,KEYLEFT
    jne hi_nl
    mov keyleftheld,1
    mov keyrightheld,0
    jmp hi_next
    
hi_nl:
    cmp al,KEYRIGHT
    jne hi_nr
    mov keyrightheld,1
    mov keyleftheld,0
    jmp hi_next
    
hi_nr:
    cmp al,KEYJUMP
    jne hi_nj
    mov keyjumpheld,1
    jmp hi_next
    
hi_nj:
    cmp al,KEYRUN
    jne hi_nrun
    mov keyrunheld,1
    jmp hi_next
    
hi_nrun:
    cmp al,KEYPAUSE
    jne hi_np
    xor gamepaused,1
    jmp hi_next
    
hi_np:
    cmp al,KEYESC
    jne hi_nfire
    mov gamerunning,0
    jmp hi_next

hi_nfire:
    cmp al,KEYFIRE
    jne hi_next
    cmp mariofirepower,1
    jne hi_next
    ; Fire Mario shoots fireball
    push mariodir
    push marioy
    push mariox
    call SpawnMarioFireball
    
hi_next:
    dec ecx
    cmp ecx,0
    jg hi_read
    
hi_done:
    pop eax
    cmp eax,1
    jne hi_exit
    cmp keyjumpheld,0
    jne hi_exit
    mov jumpheldframes,0
    
hi_exit:
    ret
HandleInput ENDP

UpdateMario PROC USES eax ebx ecx edx
    ; CRITICAL: If Mario is stuck inside a solid tile, push him up
fixstuck:
    mov eax,marioy
    mov ebx,mariox
    call GetTile
    call IsSolid
    cmp eax,0
    je notstuck
    ; Mario is inside solid - move him up one row
    dec marioy
    cmp marioy,0
    jge fixstuck
    mov marioy,0              ; can't go higher
notstuck:
    ; Check ground
    mov eax,marioy
    inc eax
    mov ebx,mariox
    call GetTile
    call IsSolid
    test eax,eax          ; set zero flag based on eax
    jz in_air             ; jump if eax=0 (not solid)
    
    mov marioonground,1
    cmp mariovy,0
    jle skip_land
    mov mariovy,0
skip_land:
    mov jumpheldframes,0      ; Reset jump hold counter when on ground
    jmp check_jump
    
in_air:
    mov marioonground,0
    
    ; Variable jump height logic
    mov eax,mariovy
    cmp eax,0
    jge apply_normal_gravity    ; If falling (vy >= 0), apply normal gravity
    
    ; Mario is moving upward (vy < 0)
    ; Check if jump key is held and within hold frames limit
    cmp keyjumpheld,1
    jne release_jump            ; Jump key released, cut jump short
    
    mov ebx,jumpheldframes
    cmp ebx,MAXJUMPHOLDFRAMES
    jge release_jump            ; Held too long, stop reducing gravity
    
    ; Jump key is held and within limit - apply minimal/no gravity to sustain jump
    inc jumpheldframes
    ; Don't add gravity (eax stays as is) - this sustains the upward velocity longer
    jmp check_max_fall
    
release_jump:
    ; Jump released early - apply extra gravity to cut jump short
    add eax,2                   ; Double gravity for quick descent
    jmp check_max_fall
    
apply_normal_gravity:
    add eax,GRAVITY             ; Normal gravity when falling
    
check_max_fall:
    cmp eax,MAXFALLSPEED
    jle grav_ok
    mov eax,MAXFALLSPEED
grav_ok:
    mov mariovy,eax
    
check_jump:
    cmp keyjumpheld,1
    jne no_jump
    cmp marioonground,1
    jne no_jump
    mov mariovy,JUMPVELOCITY
    mov marioonground,0
    mov jumpheldframes,0      ; Start tracking jump hold
    call PlayJumpSound        ; Play jump sound effect
    
no_jump:
    ; Apply vertical velocity
    mov eax,mariovy
    cmp eax,0
    je done_vert
    
    mov ebx,marioy
    add ebx,eax
    cmp ebx,0
    jl done_vert
    cmp ebx,MAPHEIGHT
    jge fell_off
    
    cmp eax,0
    jl moving_up
    
    ; Moving down - check if target position would be inside solid
    mov eax,ebx           ; target Y position
    push ebx
    mov ebx,mariox
    call GetTile
    pop ebx
    call IsSolid
    test eax,eax          ; set zero flag based on eax
    jnz hit_ground        ; would land inside solid (eax=1)
    
    ; Target is clear, move there
    mov marioy,ebx
    call CollectCoin        ; Check for coins after vertical movement
    jmp done_vert
    
hit_ground:
    ; Can't move into solid tile, stop at current position
    ; and mark as grounded
    mov marioonground,1
    mov mariovy,0
    
    ; Make sure Mario is positioned just above the solid tile
    ; Check if current position is already solid
    mov eax,marioy
    push ebx
    mov ebx,mariox
    call GetTile
    pop ebx
    call IsSolid
    test eax,eax
    jz done_vert            ; current position is clear, stay here
    
    ; Current position is solid, move up one row
    dec marioy
    cmp marioy,0
    jge done_vert
    mov marioy,0
    jmp done_vert
    
moving_up:
    mov eax,ebx
    push ebx
    mov ebx,mariox
    call GetTile
    pop ebx
    call IsSolid
    test eax,eax          ; set zero flag based on eax
    jnz hit_above         ; jump if eax=1 (solid above)
    mov marioy,ebx
    call CollectCoin        ; Check for coins after upward movement
    jmp done_vert
    
hit_above:
    mov mariovy,0
    inc ebx            ; push Mario just below the ceiling
    mov marioy,ebx
    call CheckQuestionBlock
    jmp done_vert
    
fell_off:
    dec mariolives
    cmp mariolives,0
    jle done_vert
    mov mariox,3
    mov marioy,17           ; safe spawn position above ground
    mov mariovx,0
    mov mariovy,0
    mov camerax,0
    mov screendirty,1
    mov marioonground,1     ; start grounded
    mov marioinvincible,60  ; brief grace period after respawn
    
done_vert:
    ; Horizontal movement
    mov mariovx,0
    
ground_movement:
    mov eax,WALKSPEED
    cmp keyrunheld,1
    jne normal_walk
    mov eax,RUNSPEED
    
normal_walk:
    cmp keyleftheld,1
    jne check_right
    neg eax
    mov mariovx,eax
    mov mariodir,-1         ; Facing left
    jmp apply_horiz
    
check_right:
    cmp keyrightheld,1
    jne apply_horiz
    mov mariovx,eax
    mov mariodir,1          ; Facng right
    
apply_horiz:
    mov eax,mariox
    add eax,mariovx
    cmp eax,0
    jl done_horiz
    cmp eax,MAPWIDTH-1
    jg done_horiz
    
    mov ebx,eax
    mov eax,marioy
    call GetTile
    call IsSolid
    test eax,eax          ; set zero flag based on eax
    jnz done_horiz        ; jump if eax=1 (can't walk into solid)
    mov mariox,ebx
    
    call CollectCoin
    
done_horiz:
    ; No camera scrolling - show entire map
    mov camerax,0
    
    ; Check level complete
    mov eax,mariox
    cmp eax,110
    jl not_complete
    mov levelcomplete,1
not_complete:
    
    ; Update invincibility
    cmp marioinvincible,0
    je not_invinc
    dec marioinvincible
    cmp marioinvincible,0
    jne not_invinc
    mov mariopowered,0
not_invinc:
    
    ; Spawn particles if powered
    cmp mariopowered,1
    jne no_particles
    mov eax,framecounter
    and eax,3
    cmp eax,0
    jne no_particles
    call SpawnParticle
no_particles:
    
    ret
UpdateMario ENDP

UpdateObjects PROC USES eax ebx ecx edx esi edi
    lea esi,objects
    mov ecx,0
    
uo_loop:
    cmp ecx,MAXOBJECTS
    jge uo_done
    
    mov eax,[esi]
    cmp eax,OBJNONE
    je uo_next
    
    cmp eax,OBJGOOMBA
    je uo_goomba
    cmp eax,OBJKOOPA
    je uo_koopa
    cmp eax,OBJMUSHROOM
    je uo_powerup
    cmp eax,OBJGOLDENMUSH
    je uo_powerup
    cmp eax,OBJPARTICLE
    je uo_particle
    cmp eax,OBJPIRANHA
    je uo_piranha
    cmp eax,OBJBOWSER
    je uo_bowser
    cmp eax,OBJFIREBALL
    je uo_fireball
    cmp eax,OBJMARIOFIREBALL
    je uo_mario_fireball
    jmp uo_next
    
uo_mario_fireball:
    ; Mario's fireball movement
    mov eax,[esi+4]
    add eax,[esi+12]
    mov [esi+4],eax
    
    ; Check if out of bounds
    cmp eax,0
    jl mf_die
    cmp eax,MAPWIDTH-1
    jg mf_die
    
    ; Check collision with wall
    push eax
    mov ebx,eax
    mov eax,[esi+8]
    call GetTile
    call IsSolid
    pop ebx
    test eax,eax
    jnz mf_die
    
    ; Check collision with enemies/Bowser
    lea edi,objects
    mov edx,0
mf_coll_loop:
    cmp edx,MAXOBJECTS
    jge mf_no_coll
    
    mov eax,[edi]
    cmp eax,OBJGOOMBA
    je mf_check_e
    cmp eax,OBJKOOPA
    je mf_check_e
    cmp eax,OBJPIRANHA
    je mf_check_e
    cmp eax,OBJBOWSER
    je mf_check_b
    jmp mf_nxt_obj
    
mf_check_e:
    ; Check if fireball hits enemy
    mov ebx,[edi+4]
    sub ebx,[esi+4]
    cmp ebx,0
    jge mf_e_abs_x
    neg ebx
mf_e_abs_x:
    cmp ebx,1
    jg mf_nxt_obj
    
    mov ebx,[edi+8]
    sub ebx,[esi+8]
    cmp ebx,0
    jge mf_e_abs_y
    neg ebx
mf_e_abs_y:
    cmp ebx,1
    jg mf_nxt_obj
    
    ; HIT! Kill both
    mov dword ptr[edi],OBJNONE
    add marioscore,200
    jmp mf_die
    
mf_check_b:
    ; Check if fireball hits Bowser
    mov ebx,[edi+4]
    sub ebx,[esi+4]
    ; Bowser is large, check range
    cmp ebx,-2
    jl mf_nxt_obj
    cmp ebx,2
    jg mf_nxt_obj
    
    mov ebx,[edi+8]
    sub ebx,[esi+8]
    cmp ebx,0
    jge mf_b_abs_y
    neg ebx
mf_b_abs_y:
    cmp ebx,1
    jg mf_nxt_obj
    
    ; HIT BOWSER!
    dec bowserhp
    mov bowserhurttimer,20
    add marioscore,500
    cmp bowserhp,0
    jg mf_die
    
    ; Bowser dead!
    mov dword ptr[edi],OBJNONE
    add marioscore,5000
    mov levelcomplete,1
    jmp mf_die

mf_nxt_obj:
    add edi,28
    inc edx
    jmp mf_coll_loop

mf_no_coll:
    ; Lifetime
    dec dword ptr[esi+24]
    cmp dword ptr[esi+24],0
    jg uo_next
    
mf_die:
    mov dword ptr[esi],OBJNONE
    jmp uo_next
    
uo_goomba:
    ; Simple horizontal movement with boundary checking
    mov eax,[esi+4]     ; current X
    add eax,[esi+12]    ; add velocity (direction)
    
    ; Check boundaries
    cmp eax,0
    jl goomba_turn
    cmp eax,MAPWIDTH-1
    jg goomba_turn
    
    ; Update position
    mov [esi+4],eax
    jmp uo_check_collision
    
goomba_turn:
    neg dword ptr[esi+12]
    jmp uo_check_collision
    
uo_koopa:
    ; Simple horizontal movement with boundary checking
    mov eax,[esi+4]     ; current X
    add eax,[esi+12]    ; add velocity (direction)
    
    ; Check boundaries
    cmp eax,0
    jl koopa_turn
    cmp eax,MAPWIDTH-1
    jg koopa_turn
    
    ; Update position
    mov [esi+4],eax
    jmp uo_check_collision
    
koopa_turn:
    neg dword ptr[esi+12]
    jmp uo_check_collision
    
uo_powerup:
    ; Apply gravity
    mov eax,[esi+16]
    inc eax
    cmp eax,3
    jle pwrup_vy_ok
    mov eax,3
pwrup_vy_ok:
    mov[esi+16],eax
    
    ; Move
    mov eax,[esi+4]
    add eax,[esi+12]
    mov[esi+4],eax
    
    mov eax,[esi+8]
    add eax,[esi+16]
    
    push ecx
    push esi
    push eax
    mov ebx,[esi+4]
    call GetTile
    pop ebx
    pop esi
    pop ecx
    call IsSolid
    test eax,eax
    jz pwrup_y_ok
    mov dword ptr[esi+16],0
    jmp uo_check_collision
    
pwrup_y_ok:
    mov eax,[esi+8]
    add eax,[esi+16]
    mov[esi+8],eax
    
uo_check_collision:
    ; Check Mario collision - improved hitbox
    mov eax,[esi+4]
    sub eax,mariox
    cmp eax,0
    jge pwrup_abs_x
    neg eax
pwrup_abs_x:
    cmp eax,1           ; collision if within 1 tile horizontally
    jg uo_next
    
    mov eax,[esi+8]
    sub eax,marioy
    cmp eax,0
    jge pwrup_abs_y
    neg eax
pwrup_abs_y:
    cmp eax,1           ; collision if within 1 tile vertically
    jg uo_next
    
    ; Collision detected
    mov eax,[esi]
    cmp eax,OBJGOOMBA
    je uo_enemy_hit
    cmp eax,OBJKOOPA
    je uo_enemy_hit
    cmp eax,OBJPIRANHA
    je uo_enemy_hit
    cmp eax,OBJFIREBALL
    je uo_fireball_hit
    cmp eax,OBJMUSHROOM
    je uo_collect_mushroom
    cmp eax,OBJGOLDENMUSH
    je uo_collect_golden
    cmp eax,OBJFIREFLOWER
    je uo_collect_flower
    cmp eax,OBJBOWSER
    je uo_bowser_mario_hit
    jmp uo_next
    
uo_collect_flower:
    mov dword ptr[esi],OBJNONE
    add marioscore,500
    mov mariofirepower,1
    call PlayPowerupSound
    jmp uo_next

uo_bowser_mario_hit:
    ; Mario hit Bowser - Bowser is deadly!
    cmp marioinvincible,0
    jg uo_next
    jmp not_stomp
    
uo_enemy_hit:
    ; Check if stomping - Mario must be above enemy and falling
    mov eax,marioy
    mov ebx,[esi+8]
    cmp eax,ebx
    jl check_stomp_velocity    ; Mario Y < enemy Y means Mario is above
    jmp not_stomp              ; Mario is at same level or below, take damage
    
check_stomp_velocity:
    ; Also check if Mario is falling (positive velocity or just landed)
    mov eax,mariovy
    cmp eax,0
    jge do_stomp               ; falling or on ground, can stomp
    jmp not_stomp              ; moving up, can't stomp
    
do_stomp:
    ; Stomp successful
    mov dword ptr[esi],OBJNONE
    add marioscore,200
    mov mariovy,-3             ; small bounce after stomp
    jmp uo_next
    
not_stomp:
    ; Hit by enemy from side or below
    cmp marioinvincible,0
    jg enemy_dies
    
    dec mariolives
    cmp mariolives,0
    jle uo_next
    
    mov mariox,3
    mov marioy,17           ; safe spawn position above ground
    mov mariovx,0
    mov mariovy,0
    mov camerax,0
    mov screendirty,1
    mov marioonground,1     ; start grounded
    mov marioinvincible,60
    jmp uo_next
    
uo_fireball_hit:
    ; Hit by fireball - always damages Mario
    mov dword ptr[esi],OBJNONE      ; remove fireball
    
    cmp marioinvincible,0
    jg uo_next                      ; invincible, ignore damage
    
    dec mariolives
    cmp mariolives,0
    jle uo_next
    
    mov mariox,3
    mov marioy,17           ; safe spawn position above ground
    mov mariovx,0
    mov mariovy,0
    mov camerax,0
    mov screendirty,1
    mov marioonground,1     ; start grounded
    mov marioinvincible,60
    jmp uo_next
    
enemy_dies:
    mov dword ptr[esi],OBJNONE
    add marioscore,100
    jmp uo_next
    
uo_collect_mushroom:
    mov dword ptr[esi],OBJNONE
    add marioscore,500
    jmp uo_next
    
uo_collect_golden:
    ; SUPER POWER: Golden Mushroom
    mov dword ptr[esi],OBJNONE
    add marioscore,1000
    mov marioinvincible,150
    mov mariopowered,1
    jmp uo_next
    
uo_particle:
    ; Move particle
    mov eax,[esi+4]
    add eax,[esi+12]
    mov[esi+4],eax
    
    mov eax,[esi+8]
    add eax,[esi+16]
    mov[esi+8],eax
    
    dec dword ptr[esi+24]
    cmp dword ptr[esi+24],0
    jg uo_next
    mov dword ptr[esi],OBJNONE
    jmp uo_next
    
uo_piranha:
    ; Piranha rises and falls
    inc dword ptr[esi+24]
    mov eax,[esi+24]
    and eax,63
    cmp eax,32
    jl piranha_rise
    inc dword ptr[esi+8]
    jmp uo_check_collision
    
piranha_rise:
    dec dword ptr[esi+8]
    jmp uo_check_collision
    
uo_bowser:
    ; Bowser moves left-right in a 10 block area (x=55 to x=65, center at 60)
    mov eax,[esi+4]         ; current X position
    add eax,[esi+12]        ; add velocity (direction: -1 or 1)
    
    ; Check if out of 10-block range (55 to 65)
    cmp eax,55
    jl bowser_turn          ; hit left boundary
    cmp eax,65
    jg bowser_turn          ; hit right boundary
    
    ; Update position within range
    mov [esi+4],eax
    
    ; Shoot fireball every 30 frames (~2 times per second)
    inc dword ptr[esi+24]
    mov ebx,[esi+24]
    cmp ebx,30
    jl uo_check_collision
    mov dword ptr[esi+24],0     ; reset timer
    
    ; Spawn fireball toward Mario
    push marioy
    push mariox
    push dword ptr[esi+8]       ; bowser's Y
    push dword ptr[esi+4]       ; bowser's X
    call SpawnFireball
    
    jmp uo_check_collision
    
bowser_turn:
    ; Reverse direction and stay at boundary
    neg dword ptr[esi+12]
    jmp uo_check_collision
    
uo_fireball:
    ; Move fireball toward target
    mov eax,[esi+4]     ; current X
    add eax,[esi+12]    ; add vx
    mov [esi+4],eax
    
    mov eax,[esi+8]     ; current Y
    add eax,[esi+16]    ; add vy
    mov [esi+8],eax
    
    ; Decrease lifetime
    dec dword ptr[esi+24]
    cmp dword ptr[esi+24],0
    jg uo_check_collision
    
    ; Remove fireball when lifetime expires
    mov dword ptr[esi],OBJNONE
    jmp uo_next
    
uo_next:
    add esi,28
    inc ecx
    jmp uo_loop
    
uo_done:
    ret
UpdateObjects ENDP


DrawHUD PROC USES eax edx
    mov dh,0
    mov dl,0
    call Gotoxy
    
    mov al,COLORYELLOW
    call SetColor
    
    mov edx,OFFSET hudsc
    call WriteString
    mov eax,marioscore
    call WriteDec
    
    mov edx,OFFSET hudco
    call WriteString
    mov eax,mariocoins
    call WriteDec
    
    mov edx,OFFSET hudwr
    call WriteString
    mov eax,currentlevel
    cmp eax,1
    jne hud_w2
    mov edx,OFFSET w11
    jmp hud_wrt
hud_w2:
    mov edx,OFFSET w12
hud_wrt:
    call WriteString
    
    mov edx,OFFSET hudtm
    call WriteString
    mov eax,leveltimer
    call WriteDec
    
    mov edx,OFFSET hudlv
    call WriteString
    mov eax,mariolives
    call WriteDec
    
    mov edx,OFFSET hudnm
    call WriteString
    mov edx,OFFSET playername
    call WriteString
    
    ; If in Boss level, draw Bowser Health Bar
    mov eax,currentlevel
    cmp eax,2
    jne hud_skip_boss
    
    mov dh,1
    mov dl,0
    call Gotoxy
    mov al,COLORLRED
    call SetColor
    mov edx,OFFSET boss_lbl
    call WriteString
    
    ; Draw HP Bar
    mov ecx,bowserhp
    cmp ecx,0
    jle hud_skip_boss
hud_hp_loop:
    mov al,219      ; Solid block
    call WriteChar
    loop hud_hp_loop
    
hud_skip_boss:
    mov al,COLORWHITE
    call SetColor
    ret
DrawHUD ENDP

.data
boss_lbl BYTE " BOWSER HP: ",0
.code

DrawTileAtColored PROC USES eax ebx edx esi
    ; Input: EAX=row, EBX=col (screen coords)
    push edx
    mov edx,eax
    add dl,2
    mov dh,dl
    mov dl,bl
    call Gotoxy
    pop edx
    
    push edx
    mov esi,ebx
    add esi,camerax
    mov ebx,esi
    call GetTile
    pop edx
    
    push eax
    cmp al,'='
    jne dt_nb
    mov al,COLORBROWN
    call SetColor
    pop eax
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    ret
    
dt_nb:
    cmp al,'#'
    jne dt_nh
    mov al,COLORRED
    call SetColor
    pop eax
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    ret
    
dt_nh:
    cmp al,'H'
    jne dt_np
    mov al,COLORLGREEN
    call SetColor
    pop eax
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    ret
    
dt_np:
    cmp al,'?'
    jne dt_nq
    mov al,COLORYELLOW
    call SetColor
    pop eax
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    ret
    
dt_nq:
    cmp al,'o'
    jne dt_nc
    mov al,COLORYELLOW
    call SetColor
    pop eax
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    ret
    
dt_nc:
    cmp al,'-'
    jne dt_nf
    mov al,COLORGRAY
    call SetColor
    pop eax
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    ret
    
dt_nf:
    cmp al,'|'
    jne dt_nf2
    mov al,COLORWHITE
    call SetColor
    pop eax
    call WriteChar
    ret
    
dt_nf2:
    cmp al,'>'
    jne dt_norm
    mov al,COLORRED
    call SetColor
    pop eax
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    ret
    
dt_norm:
    pop eax
    call WriteChar
    ret
DrawTileAtColored ENDP

DrawMarioAtColored PROC USES eax edx
    ; Input: EAX=row, EBX=col
    push eax
    add al,2
    mov dh,al
    mov dl,bl
    call Gotoxy
    pop eax
    
    ; Choose color based on state
    mov al,COLORGREEN
    
    cmp mariopowered,1
    jne dm_not_powered
    mov al,COLORYELLOW
    jmp dm_draw
    
dm_not_powered:
    cmp marioinvincible,0
    je dm_draw
    mov eax,framecounter
    and eax,4
    cmp eax,0
    je dm_draw
    mov al,COLORWHITE
    
dm_draw:
    call SetColor
    mov al,'M'
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    ret
DrawMarioAtColored ENDP

DrawGame PROC USES eax ebx ecx edx esi edi
    ; Ensure clean color state before drawing
    mov al,COLORWHITE
    call SetColor
    
    call DrawHUD
    
    ; Always do full redraw to show moving enemies
dg_full_map:
    xor esi,esi
    
dg_rows:
    cmp esi,MAPHEIGHT
    jge dg_done_full
    
    mov eax,esi
    add eax,2
    mov dh,al
    mov dl,0
    call Gotoxy
    
    xor edi,edi
    
dg_cols:
    cmp edi,SCREENWIDTH
    jge dg_nxt_row
    
    mov eax,esi
    mov ebx,camerax
    add ebx,edi
    
    ; Check if Mario
    cmp eax,marioy
    jne dg_not_m
    cmp ebx,mariox
    jne dg_not_m
    
    mov al,COLORGREEN
    cmp mariopowered,1
    jne dg_m_not_pow
    mov al,COLORYELLOW
dg_m_not_pow:
    call SetColor
    mov al,'M'
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    jmp dg_nxt_col
    
dg_not_m:
    ; Check if object
    push esi
    push edi
    INVOKE DrawObjectAt, esi, ebx   ; row=esi, col=ebx
    pop edi
    pop esi
    cmp eax,1
    je dg_nxt_col

    
    ; Draw tile
    push esi
    push edi
    mov eax,esi
    mov ebx,camerax
    add ebx,edi
    call GetTile
    pop edi
    pop esi
    
    cmp al,'='
    jne dg_ng
    push eax
    mov al,COLORBROWN
    call SetColor
    pop eax
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    jmp dg_nxt_col
    
dg_ng:
    cmp al,'#'
    jne dg_nblk
    push eax
    mov al,COLORRED
    call SetColor
    pop eax
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    jmp dg_nxt_col
    
dg_nblk:
    cmp al,'H'
    jne dg_npipe
    push eax
    mov al,COLORLGREEN
    call SetColor
    pop eax
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    jmp dg_nxt_col
    
dg_npipe:
    cmp al,'?'
    jne dg_nquest
    push eax
    mov al,COLORYELLOW
    call SetColor
    pop eax
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    jmp dg_nxt_col
    
dg_nquest:
    cmp al,'o'
    jne dg_ncoin
    push eax
    mov al,COLORYELLOW
    call SetColor
    pop eax
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    jmp dg_nxt_col
    
dg_ncoin:
    cmp al,'-'
    jne dg_nplat
    push eax
    mov al,COLORGRAY
    call SetColor
    pop eax
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    jmp dg_nxt_col
    
dg_nplat:
    cmp al,'|'
    jne dg_nflag
    call WriteChar
    jmp dg_nxt_col
    
dg_nflag:
    cmp al,'>'
    jne dg_norm
    push eax
    mov al,COLORRED
    call SetColor
    pop eax
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    jmp dg_nxt_col
    
dg_norm:
    call WriteChar
    
dg_nxt_col:
    inc edi
    jmp dg_cols
    
dg_nxt_row:
    inc esi
    jmp dg_rows
    
dg_done_full:
    ; Reset color to white after drawing everything
    mov al,COLORWHITE
    call SetColor
    
    mov eax,mariox
    mov prevmariox,eax
    mov eax,marioy
    mov prevmarioy,eax
    mov screendirty,0
    ret
DrawGame ENDP

DrawObjectAt PROC USES ebx ecx edx esi edi,row:DWORD,col:DWORD
    ; Check if any object at this position
    lea esi,objects
    mov ecx,0
    
doa_loop:
    cmp ecx,MAXOBJECTS
    jge doa_none
    
    mov eax,[esi]
    cmp eax,OBJNONE
    je doa_next
    
    mov ebx,[esi+4]
    cmp ebx,col
    jne doa_next
    
    mov ebx,[esi+8]
    cmp ebx,row
    jne doa_next
    
    ; Found object at position
    cmp eax,OBJGOOMBA
    je doa_goomba
    cmp eax,OBJKOOPA
    je doa_koopa
    cmp eax,OBJMUSHROOM
    je doa_mushroom
    cmp eax,OBJGOLDENMUSH
    je doa_golden
    cmp eax,OBJPARTICLE
    je doa_particle
    cmp eax,OBJPIRANHA
    je doa_piranha
    cmp eax,OBJBOWSER
    je doa_bowser
    cmp eax,OBJFIREBALL
    je doa_fireball
    jmp doa_next
    
doa_goomba:
    mov al,COLORBROWN
    call SetColor
    mov al,'g'
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    mov eax,1
    ret
    
doa_koopa:
    mov al,COLORGREEN
    call SetColor
    mov al,'k'
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    mov eax,1
    ret
    
doa_mushroom:
    mov al,COLORRED
    call SetColor
    mov al,'Y'
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    mov eax,1
    ret
    
doa_golden:
    mov al,COLORYELLOW
    call SetColor
    mov al,'Y'
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    mov eax,1
    ret
    
doa_particle:
    mov al,COLORYELLOW
    call SetColor
    mov al,'*'
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    mov eax,1
    ret
    
doa_piranha:
    mov al,COLORRED
    call SetColor
    mov al,'p'
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    mov eax,1
    ret
    
doa_bowser:
    ; Check if Bowser is in hurt state (flash red/white)
    mov eax,bowserhurttimer
    cmp eax,0
    je doa_b_normal
    dec bowserhurttimer
    and eax,2
    cmp eax,0
    je doa_b_white
    mov al,COLORWHITE
    jmp doa_b_set
doa_b_white:
    mov al,COLORLRED
doa_b_set:
    call SetColor
    jmp doa_b_draw
doa_b_normal:
    mov al,COLORLRED
    call SetColor
doa_b_draw:
    ; Draw Bowser as multi-part sprite if possible, but limited to 1x1 in current DrawGame
    ; Better 1x5 sprite: <{B}>
    mov al,'<'
    call WriteChar
    mov al,'{'
    call WriteChar
    mov al,'B'
    call WriteChar
    mov al,'}'
    call WriteChar
    mov al,'>'
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    mov eax,1
    ret
    
doa_fireball:
    ; Draw fireball as 'o' in red/orange
    mov al,COLORLRED
    call SetColor
    mov al,'o'
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    mov eax,1
    ret

doa_mario_fireball:
    mov al,COLORLBLUE
    call SetColor
    mov al,'*'
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    mov eax,1
    ret

doa_flower:
    ; Draw Fire Flower as 'f' in changing colors
    mov eax,framecounter
    and eax,3
    add al,COLORLRED
    call SetColor
    mov al,'f'
    call WriteChar
    mov al,COLORWHITE
    call SetColor
    mov eax,1
    ret
    
doa_next:
    add esi,28
    inc ecx
    jmp doa_loop
    
doa_none:
    xor eax,eax
    ret
DrawObjectAt ENDP

ShowLevelComplete PROC USES eax edx
    ; Clear screen first with color reset
    mov al,COLORWHITE
    call SetColor
    call Clrscr
    
    ; Position in center of screen
    mov dh,10
    mov dl,0
    call Gotoxy
    
    mov al,COLORGREEN
    call SetColor
    mov edx,OFFSET lvcmpm
    call WriteString
    call Crlf
    call Crlf
    
    mov al,COLORWHITE
    call SetColor
    mov edx,OFFSET lvcmps
    call WriteString
    
    ; Show for 5 seconds (5000ms)
    mov eax,5000
    call Delay
    
    ; Clear screen again before next level with color reset
    mov al,COLORWHITE
    call SetColor
    call Clrscr
    
    ret
ShowLevelComplete ENDP

ShowGameOver PROC USES eax edx
    call ClearScreen
    
    mov dh,10
    mov dl,0
    call Gotoxy
    
    mov al,COLORRED
    call SetColor
    mov edx,OFFSET gmovm
    call WriteString
    call Crlf
    call Crlf
    
    mov al,COLORWHITE
    call SetColor
    mov edx,OFFSET gmovs
    call WriteString
    
    mov al,COLORLGREEN
    call SetColor
    mov eax,marioscore
    call WriteDec
    
    mov al,COLORWHITE
    call SetColor

    mov eax,2000
    call Delay
    call ReadChar
    ret
ShowGameOver ENDP

ShowGameWon PROC USES eax edx
    call ClearScreen
    
    mov dh,10
    mov dl,0
    call Gotoxy
    
    mov al,COLORYELLOW
    call SetColor
    mov edx,OFFSET gwonm
    call WriteString
    call Crlf
    call Crlf
    
    mov al,COLORWHITE
    call SetColor
    mov edx,OFFSET gwons
    call WriteString
    
    mov al,COLORLGREEN
    call SetColor
    mov eax,marioscore
    call WriteDec
    call Crlf
    call Crlf
    
    mov al,COLORWHITE
    call SetColor
    mov edx,OFFSET gwonb
    call WriteString
    
    mov eax,2000
    call Delay
    call ReadChar
    ret
ShowGameWon ENDP

; STEP 5 (FINAL): MAIN GAME LOOP AND PROGRAM ENTRY

GameLoop PROC USES eax ebx ecx edx
gameloopstart:
    cmp gamerunning,0
    je gameloopend
    
    cmp mariolives,0
    jle gameoverexit
    
    cmp levelcomplete,1
    je levelcompleteexit
    
    cmp gamepaused,1
    je showpause
    
    ; Handle input
    call HandleInput
    
    ; Update game state
    call UpdateMario
    call UpdateObjects
    
    ; Render
    call DrawGame
    
    ; Update timer
    inc framecounter
    mov eax,framecounter
    and eax,31
    cmp eax,0
    jne skiptimer
    cmp leveltimer,0
    je skiptimer
    dec leveltimer
    cmp leveltimer,0
    jne skiptimer
    
    ; Time up
    dec mariolives
    cmp mariolives,0
    jle gameoverexit
    mov mariox,3
    mov marioy,17           ; safe spawn position above ground
    mov mariovx,0
    mov mariovy,0
    mov camerax,0
    mov screendirty,1
    mov marioonground,1     ; start grounded
    mov marioinvincible,60
    mov leveltimer,400
    
skiptimer:
    ; Frame delay - 16ms for ~60 FPS
    mov eax,16
    call Delay
    
    jmp gameloopstart
    
showpause:
    call ShowPauseMenu
    mov screendirty,1
    jmp gameloopstart
    
levelcompleteexit:
    call ShowLevelComplete
    mov eax,1
    ret
    
gameoverexit:
    call ShowGameOver
    mov eax,0
    ret
    
gameloopend:
    mov eax,2
    ret
GameLoop ENDP

ResetGame PROC
    mov mariolives,5
    mov marioscore,0
    mov mariocoins,0
    mov currentlevel,1
    mov gamerunning,1
    mov gamepaused,0
    mov levelcomplete,0
    mov framecounter,0
    mov screendirty,1
    mov levelselected,0         ; Reset level selection to Level 1
    ret
ResetGame ENDP

GetPlayerName PROC USES eax edx ecx
    ; Clear screen and show prompt with color reset
    mov al,COLORWHITE
    call SetColor
    call Clrscr
    
    ; Center the prompt
    mov dh,10
    mov dl,30
    call Gotoxy
    
    ; Set color
    mov al,COLORGREEN
    call SetColor
    
    ; Display prompt
    mov edx,OFFSET nameprompt
    call WriteString
    
    ; Get player name input
    mov edx,OFFSET playername
    mov ecx,20                  ; max 20 characters
    call ReadString
    
    ; Reset color
    mov al,COLORWHITE
    call SetColor
    
    ret
GetPlayerName ENDP

ShowLevelSelect PROC USES eax edx
levelselloop:
    ; Clear screen
    mov al,COLORWHITE
    call SetColor
    call Clrscr
    
    ; Title
    mov al,COLORYELLOW
    call SetColor
    mov dh,5
    mov dl,0
    call Gotoxy
    mov edx,OFFSET lvselh
    call WriteString
    
    mov al,COLORWHITE
    call SetColor
    
    ; Level 1-1 option
    mov dh,10
    mov dl,0
    call Gotoxy
    cmp levelselected,LEVELSELLEVEL1
    jne lvs1
    mov al,COLORLGREEN
    call SetColor
    mov edx,OFFSET lvsel1
    call WriteString
    mov al,COLORWHITE
    call SetColor
    jmp lvso2
lvs1:
    mov edx,OFFSET lvsel1
    call WriteString
    
lvso2:
    ; Boss level option
    mov dh,12
    mov dl,0
    call Gotoxy
    cmp levelselected,LEVELSELBOSS
    jne lvs2
    mov al,COLORLGREEN
    call SetColor
    mov edx,OFFSET lvsel2
    call WriteString
    mov al,COLORWHITE
    call SetColor
    jmp lvsw
lvs2:
    mov edx,OFFSET lvsel2
    call WriteString
    
lvsw:
    ; Instructions
    mov dh,18
    mov dl,0
    call Gotoxy
    mov al,COLORCYAN
    call SetColor
    mov edx,OFFSET lvseli
    call WriteString
    mov al,COLORWHITE
    call SetColor
    
    ; Wait for input
    call ReadChar
    cmp ax,4800h        ; Up arrow
    je lvsup
    cmp ax,5000h        ; Down arrow
    je lvsdn
    cmp al,13           ; Enter
    je lvssel
    jmp levelselloop
    
lvsup:
    dec levelselected
    cmp levelselected,0
    jge levelselloop
    mov levelselected,LEVELSELBOSS
    jmp levelselloop
    
lvsdn:
    inc levelselected
    cmp levelselected,1
    jle levelselloop
    mov levelselected,LEVELSELLEVEL1
    jmp levelselloop
    
lvssel:
    ; Set current level based on selection
    mov eax,levelselected
    cmp eax,LEVELSELLEVEL1
    jne lvs_boss
    mov currentlevel,1
    ret
    
lvs_boss:
    mov currentlevel,2
    ret
    
ShowLevelSelect ENDP

main PROC
    ; Initialize with clean color state
    mov al,COLORWHITE
    call SetColor
    call Clrscr
    
    call Randomize
    call LoadHighScore
    call ShowTitleScreen
    
mainmenuloop:
    call ShowMainMenu
    
    cmp gamerunning,0
    je endprogram
    
    ; Start new game
    call ResetGame
    call GetPlayerName
    call ShowLevelSelect
    
startlevel:
    call ClearScreen
    call InitLevel
    call GameLoop
    
    ; Check result
    cmp eax,0
    je gameoverresult
    cmp eax,1
    je levelcompleteresult
    cmp eax,2
    je mainmenuloop
    
levelcompleteresult:
    ; Check if all levels completed
    inc currentlevel
    cmp currentlevel,3
    jl startlevel
    
    ; Game won!
    call ShowGameWon
    
    ; Update high score
    mov eax,marioscore
    cmp eax,highscore
    jle mainmenuloop
    mov highscore,eax
    call SaveHighScore
    jmp mainmenuloop
    
gameoverresult:
    ; Update high score
    mov eax,marioscore
    cmp eax,highscore
    jle mainmenuloop
    mov highscore,eax
    call SaveHighScore
    jmp mainmenuloop
    
endprogram:
    exit
main ENDP

; =====================================================================
; SaveHighScore/LoadHighScore
; =====================================================================
SaveHighScore PROC USES eax ebx edx
    mov edx,offset hsFile
    call CreateOutputFile
    cmp eax, INVALID_HANDLE_VALUE
    je shs_err
    mov ebx,eax         ; handle
    mov eax,highscore
    push eax
    mov edx,esp
    mov ecx,4
    call WriteToFile
    pop eax
    mov eax,ebx
    call CloseFile
shs_err:
    ret
SaveHighScore ENDP

LoadHighScore PROC USES eax ebx ecx edx
    mov edx,offset hsFile
    call OpenInputFile
    cmp eax,INVALID_HANDLE_VALUE
    je lhs_done
    mov ebx,eax
    mov edx,offset highscore
    mov ecx,4
    call ReadFromFile
    mov eax,ebx
    call CloseFile
lhs_done:
    ret
LoadHighScore ENDP

END main

