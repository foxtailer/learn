org 256

mov  AX, 3 ; Clear screen. Set 80x25 screen mode.
int  0x10
mov  AX, 0x0000 ; Check mouse driver
int  0x33  
mov  AX, 0x0001 ; Show cursor
int  0x33

mov  AX, 0x000c
mov  CX, 0x0f   ; Mask
mov  DX, _mouse
int  0x33

Begin:
    ; Show info -------------------------
    mov  AX, 0xb800
    mov  ES, AX
    xor  DI, DI          ; Top left corner
    mov  SI, info
    mov  AH, 7           ; Default color

    Next_byte:
        mov  AL, [SI]
        inc  SI

        cmp  AL, 0
        je   Finish_info

        cmp  AL, 16         ; Our colors are less than 16
        jb   Set_color

        mov  [ES:DI], AL        ; Simbol to screen
        mov  [ES:DI+1], AH      ; Color to screen
        add  DI, 2
        mov  AH, 7
        jmp  Next_byte

    Set_color:
        mov  AH, AL
        jmp  Next_byte

    Finish_info:
    ; end show info ------------------------

    ; Main loop ---------------------------
    Main_loop:
        call  _keyboard
        cmp  word [exit_flag], 0
        je   Main_loop

        ;Exit --------------------------------
        mov  AX, 0x0002         ; Hide cursor
        int  0x33
        mov  AX, 0x000c         ; Remove mouse handler
        mov  CX, 0
        int  0x33
        mov  AX, 0x4c00
        int  0x21
    ; end Main loop -----------------------

_mouse:                     ; вызывается драйвером: AX=событие, BX=кнопки, CX=X, DX=Y
    push AX
    push BX
    push CX
    push DX
    push DI
    push DS
    push ES

    push CS
    pop  DS                 ; DS = наш сегмент (чтобы видеть [color])
    mov  AX, 0xb800
    mov  ES, AX             ; ES = видеопамять

    test BL, 1              ; ЛКМ зажата?
    jz   .done              ; нет, ничего не рисуем
    
    mov  AX, 2              ; спрятать курсор (драйвер вернёт старую ячейку)
    int  0x33

    shr  CX, 3              ; колонка = X / 8
    shr  DX, 3              ; строка  = Y / 8
    mov  AX, DX
    mov  BX, 80
    mul  BX                 ; AX = строка * 80
    add  AX, CX             ; AX = строка * 80 + колонка
    shl  AX, 1              ; * 2 байта на ячейку
    mov  DI, AX

    mov  byte [ES:DI], 0xdb ; символ █
    mov  AL, [color]
    mov  [ES:DI+1], AL      ; цвет из переменной

    mov  AX, 1              ; показать курсор (он запомнит уже нашу ячейку)
    int  0x33

.done:
    pop  ES                 ; восстанавливаем в обратном порядке
    pop  DS
    pop  DI
    pop  DX
    pop  CX
    pop  BX
    pop  AX
    retf                    ; far-возврат в драйвер

_keyboard:
    mov  AH, 6              ; Non-blocking read
    mov  DL, 0xff
    int  0x21
    jz   .no_key            ; ZF=1: no key pressed
    cmp  AL, 27             ; Esc?
    jne  .k1
    mov  word [exit_flag], 1
    jmp .no_key
.k1:
    cmp  AL, '1'
    jne  .k2
    mov  byte [color], 7
    jmp  .set
.k2:
    cmp  AL, '2'
    jne  .k3
    mov  byte [color], 1
    jmp  .set
.k3:
    cmp  AL, '3'
    jne  .k4
    mov  byte [color], 2
    jmp  .set
.k4:
    cmp  AL, '4'
    jne  .k5
    mov  byte [color], 4
    jmp  .set
.k5:
    cmp  AL, '5'
    jne  .no_key
    mov  byte [color], 14
.set:
    mov  DH, [color]        ; DH = цвет, DL = символ
    mov  DL, 0xdb           ; курсор = блок █ этого цвета
    mov  CX, 0              ; Clean old color
    mov  BX, 0              ; программный курсор
    mov  AX, 0x000a
    int  0x33
.no_key:
    ret

color: db 7
info: db "Esc: Exit 1:", 7, 0xdb, " 2:", 1, 0xdb, " 3:", 2, 0xdb,\
    " 4:", 4, 0xdb, " 5:", 14, 0xdb, 0
exit_flag: dw 0x0000
