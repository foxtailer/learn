org 100h


Begin_shell:
    call Check_video

    mov ah, 9
    mov dx, Mess_about
    int 21h

    call Main_proc

    int 20h


include 'main.asm'
include 'display.asm'
include 'files.asm'
include 'keyboard.asm'
include 'messages.asm'
