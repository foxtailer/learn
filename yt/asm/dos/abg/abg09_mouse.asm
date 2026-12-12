; Мышь в текстовом режиме 80x25 (.COM)
; Левая кнопка: рисует '*' под курсором и показывает x, y, строку, колонку.
; Правая кнопка: выход.
; Сборка: nasm -f bin 09_clean.asm -o 09.com

org 256

start:
        mov AX, 0xb800
        mov ES, AX              ; ES -> видеопамять текстового режима

        mov AX, 3
        int 0x10                 ; текстовый режим 80x25

        xor AX, AX
        int 0x33                 ; инициализация мыши
        mov AX, 1
        int 0x33                ; показать курсор мыши

Main_loop:
        mov AX, 3
        int 0x33                 ; BX = кнопки, CX = x, DX = y
        and BX, 7
        jz Main_loop            ; ничего не нажато
        cmp BX, 2
        je Exit                 ; нажата только правая кнопка

        mov [mouse_x], CX
        mov [mouse_y], DX
        call calc_pos
        call show_info

        mov ax, [char_attr]
        mov di, [pos]
        mov [es:di], ax         ; символ + атрибут прямо в видеопамять
        jmp Main_loop

Exit:
    mov AX, 2
    int 0x33
    int 0x20

; ---------------------------------------------------------------
; Колонка, строка и позиция в видеопамяти по координатам мыши.
; Координаты мыши 640x200, символ 8x8 => делим на 8.
calc_pos:
        mov ax, [mouse_x]
        mov cl, 8
        div cl                  ; AL = x / 8
        mov ah, 0
        mov [col], ax

        mov ax, [mouse_y]
        div cl                  ; AL = y / 8
        mov ah, 0
        mov [row], ax

        mov cl, 80
        mul cl                  ; AX = row * 80
        add ax, [col]
        add ax, ax              ; * 2: символ + атрибут
        mov [pos], ax
        ret

; ---------------------------------------------------------------
; Заполнить шаблон строки цифрами и вывести на экран.
show_info:
        mov ax, [mouse_x]
        mov bx, text + 3
        call to_dec
        mov ax, [mouse_y]
        mov bx, text + 11
        call to_dec
        mov ax, [row]
        mov bx, text + 21
        call to_dec
        mov ax, [col]
        mov bx, text + 31
        call to_dec

        mov dx, text
        mov ah, 09h
        int 21h
        ret

; ---------------------------------------------------------------
; AX (0..999) -> три ASCII-цифры по адресу [BX]
to_dec:
        mov cl, 100
        div cl                  ; AL = сотни, AH = остаток
        add al, '0'
        mov [bx], al

        mov al, ah
        mov ah, 0
        mov cl, 10
        div cl                  ; AL = десятки, AH = единицы
        add al, '0'
        mov [bx+1], al
        add ah, '0'
        mov [bx+2], ah
        ret

; ---------------------------------------------------------------
; Данные
mouse_x:    dw 0
mouse_y:    dw 0
row:        dw 0
col:        dw 0
pos:        dw 0
char_attr:  db '*', 0Eh         ; символ и атрибут (жёлтый на чёрном)
text:       db 'x: 000, y: 000, row: 000, col: 000', 0Dh, '$'
