org 100h


nop
nop

Begin:
; --- makee ASCII table ---
    mov CX, 0xd   ; Counter for letters
    mov AL, 40h    ; First letter
    mov DI, 240h   ; Destenation memory adress
    Fill_table:
        stosb
        inc AL
        dec CX
        jnz  Fill_table
; -------------------------
    nop
    nop


; --- Print input char ---
    call Ask_user
    mov DL, [code+2]
    call Print_chr


; --- Switch ---
    call Ask_user
    mov AL, [code+2]
    sub AL, '0'  ; Number code to index
    xor AH, AH   ; Clear AH
    add AX, AX   ; Adreses in table is 16bit so
    ; ofset should be index + index
    mov BX, table
    add BX, AX   ; Make offset
    jmp word [BX]

; --- End ---
    int 20h

Ask_user:
    mov DX, promt
    call Print_str

    mov DX, code
    mov AH, 0ah
    int 21h
    ret

Print_str:
    mov AH, 09h  ; Use DX as string adress
    ; print until $
    int 21h
    ret

Print_chr:
    mov AH, 02h  ; Use DL as char
    push DX
    mov DL, 0dh
    int 21h
    mov DL, 0ah
    int 21h
    pop DX
    int 21h
    ret

case_A:
    mov byte [buffer], 'A'
    mov DX, buffer
    call Print_str
    jmp Begin
case_E:
    mov byte [buffer], 'E'
    mov DX, buffer
    call Print_str
    jmp Begin
case_U:
    mov byte [buffer], 'U'
    mov DX, buffer
    call Print_str
    jmp Begin
case_I:
    mov byte [buffer], 'I'
    mov DX, buffer
    call Print_str
    jmp Begin
case_O:
    mov byte [buffer], 'O'
    mov DX, buffer
    call Print_str
    jmp Begin

;promt db 'Enter number: ', 0Dh, 0Ah, '$'
promt db 'Enter number: $'

; max | act | data | enter
code db 2, 0, 0, 0  ; Reserv 4 bytes

; Switch table
table:
    dw case_A
    dw case_E
    dw case_U
    dw case_I
    dw case_O

buffer db 0, '$'
