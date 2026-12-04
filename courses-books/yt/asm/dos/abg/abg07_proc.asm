org 100h


Begin:
    call Ask_user
    call Print_blank
    
    ; Number of chars
    mov DL, [user_input + 1]
    add DL, '0'
    call Print_chr
    
    ; Sum of chars
    xor CX, CX
    mov byte CL, DL
    xor AX, AX
    mov SI, user_input + 2

    _addd:
    mov BL, [SI]
    sub BL, '0'            ; переводим ASCII в число
    xor BH, BH             ; обнуляем старший байт BX
    add AX, BX             ; прибавляем к сумме
    inc DX
    loop _addd
    
    mov DX, AX
    call Print

    int 20h
; End ---


Print_str:
    mov AH, 09h  ; Use DX as string adress
    ; print until $
    int 21h
    ret

Print_blank:
    mov DX, blank
    call Print_str
    ret

Print_chr:
    mov AH, 02h  ; Use DL as char
    push DX
    mov DL, 0dh
    int 21h
    mov DL, 0ah
    int 21h
    pop DX
    int 21h
    ret

Ask_user:
    mov DX, input_promt
    call Print_str

    mov DX, user_input
    mov AH, 0ah
    int 21h
    ret


input_promt db "Enter int: ", '$'
out_sum db "Sum of digits: ", '$'
out_num db "Number of digits: ", '$'
blank db 0dh, 0ah, '$'
user_input db 16, 0
    rb 15 ; times 4 db 0 
    ; db '$'
digits_sum rb 3
digits_num rb `3
