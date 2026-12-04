format ELF executable
entry start

segment readable writable

x       dd 100
y       dd 200
z       dd ?
second  dw 200, 300
_str     db 'Hello', 13, 0
third   db 0x10, 0xa, 0xa

segment readable executable

start:
    mov EAX, [x]
    add EAX, [y]
    mov [z], EAX
    mov CX, [second]
    mov EBX, _str
    
    xor EBX, EBX
    mov EAX, 1
    int 0x80
