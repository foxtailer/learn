org 100h

Begin:
    mov ax, 3d00h
    mov dx, File_name
    int 21h
    jc Error_file

    mov word [Handle], ax
    mov bx, ax      ; Read source.
    mov ah, 3fh     ; Read function.
    mov cx, 0fde8h  ; Read size.
    mov dx, Buffer  ; Read destination.
    int 21h
    
    ;Close file
    mov ah, 3eh
    mov bx, [Handle]
    int 21h
    
    mov dx, Mess_ok

Out_prog:
    mov ah, 9
    int 21h

    int 20h

Error_file:
    mov dx, Mess_error
    jmp Out_prog


Handle dw 0
Mess_ok db 'Ok.$'
Mess_error db 'Error.'
File_name db 'tmp.txt', 0, '$'

