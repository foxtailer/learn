org 101h
Finish equ $


Begin:
    mov dx, File_name
    call Open_file
    jc Error_file

; --- File opened ---
    mov bx, ax
    mov ah, 3fh
    mov cx, Finish-100h  ;?
    mov dx, Begin
    int 21h

; --- File readed ---
    call Close_file

; --- Out messaga ---
    mov ah, 9
    mov dx, Mess_ok
    int 21h
    ret  ;?

; --- File not found ---
Error_file:
    mov ah, 2
    mov dl, 7
    int 21h
    ret


; Proc
; --- Open file ---
Open_file:
    cmp Handle, 0ffffh
    jne Quit_open
    mov ax, 3d00h
    int 21h
    mov Handle, ax
    ret
Quit_open:
    stc
    ret
    Handle dw 0ffffh

Close_file:
    mov ah, 3eh
    mov bx, Handle
    int 21h
    ret


; Data
File_name db 'a.com', 0
Mess_ok db 'Ok.', 0ah, 0dh, '$'  ;?

;Finish equ $
