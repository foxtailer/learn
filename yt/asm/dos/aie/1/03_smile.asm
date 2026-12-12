org 100h


_beg:
    mov ax,0b800h
    mov es,ax
    ; When use offset 1 dos prompt push simbol out of the screen
    mov di,160
    
    ; simbol color(simbol|background) and code 
    mov ax, 1f01h  ; mov ah,31 mov al,1

    mov [es:di],ax
    int 20h
