org 100h            ; .COM program starts at offset 100h (256 bytes)

Begin:
    mov ax,0b800h    ; segment address of text-mode video memory
    mov es,ax        ; es now "points to" video memory
    mov di,0         ; offset 0 — first cell on screen
    mov bh,0         ; bh = counter for the current screen row (0..24)

Row_loop:
    mov al,219       ; code for the "solid block" █ character (CP437)
    mov ah,bh        ; ah — will be used as the color attribute
    and ah,0fh       ; lower 4 bits (0..15) — valid range for text color,
                     ; so that bh, which grows up to 24, 
                     ; doesn't exceed the allowed color value
    mov cx,80        ; 80 characters per screen row, counter for the inner loop

Col_loop:
    mov [es:di],ax   ; write 2 bytes: al + ah into the current video memory cell
    add di,2         ; move pointer to the next cell (each cell = 2 bytes)
    loop Col_loop    ; --cx; if cx != 0 jump

    inc bh           ; move to the next row: bh = bh + 1
    cmp bh,25        ; compare bh against the total number of screen rows (25)
    jl Row_loop      ; jump if less — if bh < 25

    mov ah,10h       ; BIOS function: wait for a keypress (blocking read)
    int 16h          ; pauses here until any key is pressed
    int 20h          ; standard DOS interrupt to terminate a .COM program
