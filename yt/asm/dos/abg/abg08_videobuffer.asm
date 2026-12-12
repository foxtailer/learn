org 256

Begin:
    mov AX, 0xb800
    mov ES, AX
    cld  ; CLearDirection. SeTDirection
    mov DX, out_str
    
    ; out_str -> video buffer
    mov AH, 0x9
    int 0x21
    
    ; Save out_str from video buffer to memory
    mov DI, 0x200
    ; Screen - 25x80
    mov SI, 0xe64 ; (23 * 80 + 0) * 2 = 3680
    mov CX, out_str_len * 2
    read_screen:
        mov AX, [ES:SI]
        mov [DI], AX
        inc SI
        inc DI
        loop read_screen

    ; Write diagonally
    mov CX, out_str_len
    mov DI, 40
    mov SI, out_str
    write_to_screen:
        mov byte AL, [SI]
        mov AH, [color]
        mov word [ES:DI], AX
        add DI, 162
        inc SI
        loop write_to_screen
int 0x20

out_str db "Hello world!", 0xd, 0xa, '$'
;out_str_len db $ - out_str
out_str_len = $ - out_str
color db 0x0e
