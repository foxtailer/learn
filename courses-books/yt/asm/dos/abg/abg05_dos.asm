org 100h


Begin:
    ; input()
    ; ---------------------------------
    mov DI, 200h  ; Adress
    mov byte [DI], 20h  ; Buffer lenght

    mov DX, DI    ; Buffer adress
    mov AH, 0ah   ; Input function
    int 21h
    ; ---------------------------------
    
    ; open()
    mov DX, file
    mov AX, 3d00h  ; h(3d)l(00)
    int 21h

    mov [handle], AX


    int 20h


file db 'tmp.txt', 0
handle dw 0
