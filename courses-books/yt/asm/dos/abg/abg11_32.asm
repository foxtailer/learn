format ELF executable 3
entry start

segment readable executable

start:
    mov EAX, 10
    mov EBX, 20
    add EAX, EBX
    
    mov eax, 1
    int 0x80
