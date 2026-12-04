org 100h

Begin:
    nop
    nop

    ; ------------------------------------------------
    ; Заполняем память ES:0220 символом Т.
    ; ------------------------------------------------
    ; *p++ = 't'               // 104

    mov al, 0x54        ; 54h - T
    mov di, 0x220       ; ES offset
    cld                 ; set DF = 0 ; 1 for di--
    ; DF (bit 10) - Direction Flag: controls string/block operations 
    ; (stos, lods, movs, cmps, scas)
    ; Determines whether index registers (SI/DI) auto-increment (++) or auto-decrement (--)
    ; cld -> DF = 0 (increment, left-to-right)
    ; std -> DF = 1 (decrement, right-to-left)

    ; Load byte to memory and di++
    stosb               ; ES:[DI] = AL, затем DI = DI + 1
    ; Next stosb load byte to 221h

    nop
    nop

    ; ------------------------------------------------
    ; Заполняем 224 байта памяти значением 54h.
    ;
    ; 0E0h = 224
    ;
    ; Записываем:
    ; 0220h ... 02FFh
    ; ------------------------------------------------    
    ; p = 0x220 
    ; for(n=0; n<224; n++)
    ;     *p++ = 't'

    mov di, 0x220      ; Where. Memory adress
    mov al, 0x54       ; What. Byte to move
    mov cx, 0xe0       ; 224 повторения
    cld
    ; while cx != 0: stosb cx--
    rep stosb           ; выполнить STOSB CX раз
    
    ; * loop work diferent:
    ; cx--; if cx != 0: stosb

    nop
    nop

    ; ------------------------------------------------
    ; Формируем строки ASCII-таблицы.
    ;
    ; AX = 2020h
    ; AL = 20h — первый ASCII-символ (пробел)
    ; AH = 20h — пробел, который будет второй частью
    ;
    ; DX = 0Eh = 14 строк
    ; ------------------------------------------------
    ; ls = []
    ; k = 0x20  # First character
    ; for(n=0; n<14; n++)
    ;     proc 130
    ;
    ; proc сформировать строку  // 130
    ;     таблицы (16 слов + конец)
    ;     for(n=0; n<16; n++)
    ;         ls.append(char(k++))
    ;         ls.append(' ')
    ;     ls.append('\r')
    ;     ls.append('\n')

    mov ax, 0x220
    mov di, 0x220
    mov dx, 0xe         ; 14 строк

Next_line:
    call _line            ; сформировать одну строку
    dec dx               ; dx--; if dx == 0: zf = 1
    jnz Next_line        ; if zf != 0

    int 20h              ; завершить программу


; ====================================================
; line
;
; Формирует одну строку:
; 20 21 22 23 ... 2F
;
; между символами ставится пробел.
; ====================================================

_line:
    ; CX = количество ASCII-символов в строке
    mov cx, 0x10        ; 16 символов

line_loop:
    stosw                ; записать AX в ES:[DI]
    inc al               ; перейти к следующему ASCII-символу
    dec cx               ; один символ обработан
    jnz line_loop        ; пока CX != 0 — продолжать

    ; ------------------------------------------------
    ; После 16 символов нужно перейти на новую строку.
    ;
    ; Сохраняем AX, потому что сейчас в AX находится
    ; следующий ASCII-код.
    ; ------------------------------------------------

    push ax
    mov ax, 0xa0d        ; AL = CR (0Dh) # \n\r
                         ; AH = LF (0Ah)
    stosw                ; записать CR/LF
    pop ax               ; восстановить следующий ASCII-код
    ret

; w 220,1e0,tmp.txt
