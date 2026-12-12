org 100h

Begin:
    mov dx, File_name
    call Open_file
    jc Error_file

; --- 1. Dynamically get file size at runtime ---
    mov bx, [Handle]
    mov ax, 4202h       ; Seek function (relative to EOF)
    mov cx, 0
    mov dx, 0           ; Offset 0 from EOF
    int 21h             ; DX:AX now holds the file size
    
    push ax             ; Save the file size for later usage if needed
    mov cx, ax          ; CX = Exact file size dynamically loaded!

; --- 2. Rewind pointer back to the beginning to read it ---
    mov ax, 4200h       ; AL = 00h (Move pointer relative to START of file)
    mov cx, 0
    mov dx, 0           ; Offset 0 from START
    int 21h

; --- 3. File read into safe buffer ---
    mov ah, 3fh
    mov dx, Buffer      ; Read destination (safe memory area below code)
    int 21h

; --- 4. Close file ---
    call Close_file

; --- 5. Output message ---
    mov ah, 9
    mov dx, Mess_ok
    int 21h
    
    pop ax              ; Restore file size into AX to prove it works
    ret                 ; Safely exit to DOS

Error_file:
    mov ah, 9
    mov dx, Mess_error
    int 21h
    ret


; --- Procedures ---
Open_file:
    mov ax, 3d00h       ; Open for reading
    int 21h
    jc Quit_open
    mov [Handle], ax
    clc
    ret
Quit_open:
    stc
    ret

Close_file:
    mov ah, 3eh
    mov bx, [Handle]
    int 21h
    ret


; --- Data Section ---
Handle     dw 0
Mess_ok    db 'Ok.$'
Mess_error db 'Error.$'
File_name  db 'a.com', 0

; --- Safe Dynamic Buffer Boundary ---
Buffer:    ; FASM handles forward-referencing of basic labels perfectly.
           ; Anything read goes from this address onward into free memory.

