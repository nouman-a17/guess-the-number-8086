; COAL Semester Project - Guess the Number Game
; 8086 Assembly Language / EMU8086 (small-model EXE program)
;
; Muhammad Nouman Ashraf
; Muhammad Kamran Saleem
; Abdul Kareem Shahid   

.model small
.stack 100h

.data
; ================== VARIABLES ==================
secret     dw 0
max_number dw 100
attempts   dw 0
score      dw 100

; DOS keyboard input buffer (room for six characters and Enter).
input_buffer db 7, 0, 7 dup(0)

; ================== MESSAGES ===================
menu db 13,10,'================================',13,10
     db '       GUESS THE NUMBER GAME',13,10
     db '================================',13,10
     db '1. Start Game',13,10
     db '2. Instructions',13,10
     db '3. Exit',13,10,'Enter choice: $'

instructions db 13,10,'HOW TO PLAY',13,10
             db 'Guess a number within the selected range.',13,10
             db 'Too Low: try a higher number.',13,10
             db 'Too High: try a lower number.',13,10
             db 'Each valid wrong guess deducts 10 points.',13,10
             db 'Invalid input does not count as an attempt.',13,10,'$'

difficulty db 13,10,'SELECT DIFFICULTY',13,10
           db '1. Easy   (1-50)',13,10
           db '2. Medium (1-100)',13,10
           db '3. Hard   (1-500)',13,10,'Enter choice: $'

round_title db 13,10,'------- NEW GAME -------',13,10
            db 'Guess a secret number from 1 to $'
guess_msg   db 'Enter your guess: $'
low_msg     db 'Too Low! Try again.',13,10,'$'
high_msg    db 'Too High! Try again.',13,10,'$'
invalid_msg db 'Invalid input! Try again.',13,10,'$'
win_msg     db 13,10,'======= YOU WIN! =======',13,10,'$'
secret_msg  db 'Secret number: $'
attempt_msg db 'Total attempts: $'
score_msg   db 'Your score: $'
replay_msg  db 13,10,'1. Play Again (same difficulty)',13,10
            db '2. Main Menu',13,10,'3. Exit',13,10,'Enter choice: $'
bye_msg     db 13,10,'Thanks for playing!',13,10,'$'
new_line    db 13,10,'$'

; =================================================
; KAMRAN: Main menu, interface and system integration
; =================================================
.code

; Macro to display a string ending with $
show_text macro msg
    lea dx, msg
    mov ah, 09h
    int 21h
endm

main proc
    mov ax, @data
    mov ds, ax             ; initialize the data segment

main_menu:
    show_text menu
    call read_number

    cmp ax, 1
    je select_level

    cmp ax, 2
    je show_instructions

    cmp ax, 3
    jne bad_menu_choice
    jmp exit_game

bad_menu_choice:
    show_text invalid_msg
    jmp main_menu

show_instructions:
    show_text instructions
    jmp main_menu

select_level:
    show_text difficulty
    call read_number

    cmp ax, 1
    je easy

    cmp ax, 2
    je medium

    cmp ax, 3
    je hard

    show_text invalid_msg
    jmp select_level

easy:
    mov max_number, 50
    jmp new_game

medium:
    mov max_number, 100
    jmp new_game

hard:
    mov max_number, 500

; =================================================
; NOUMAN: Secret number, game loop and comparisons
; =================================================
new_game:
    mov attempts, 0
    mov score, 100
    call generate_number

    show_text round_title
    mov ax, max_number
    call print_number
    show_text new_line

game_loop:
    show_text guess_msg
    call read_number       ; AX contains the entered number

    ; KAREEM: Check the range before counting the guess.
    cmp ax, 1
    jl invalid_guess

    cmp ax, max_number
    jg invalid_guess

    inc attempts

    ; NOUMAN: Compare the valid guess with the secret.
    cmp ax, secret
    je correct_guess
    jl too_low
    jmp too_high

invalid_guess:
    show_text invalid_msg
    jmp game_loop

; KAREEM: Hints and score deductions.
too_low:
    show_text low_msg
    call reduce_score
    jmp game_loop

too_high:
    show_text high_msg
    call reduce_score
    jmp game_loop

; NOUMAN: Winning condition.
; KAMRAN: Display the result and replay menu.
correct_guess:
    show_text win_msg

    show_text secret_msg
    mov ax, secret
    call print_number
    show_text new_line

    show_text attempt_msg
    mov ax, attempts
    call print_number
    show_text new_line

    show_text score_msg
    mov ax, score
    call print_number
    show_text new_line

play_again:
    show_text replay_msg
    call read_number

    cmp ax, 1
    jne check_main_menu
    jmp new_game

check_main_menu:
    cmp ax, 2
    jne check_exit
    jmp main_menu

check_exit:
    cmp ax, 3
    je exit_game

    show_text invalid_msg
    jmp play_again

exit_game:
    show_text bye_msg
    mov ax, 4C00h
    int 21h
main endp

; ================== PROCEDURES =================

; NOUMAN: Get a changing timer value from BIOS.
; Secret = (timer value MOD max_number) + 1.
generate_number proc
    mov ah, 00h
    int 1Ah                ; CX:DX = timer ticks since midnight
    mov ax, dx             ; use the lower 16 bits
    xor dx, dx             ; dividend is DX:AX
    div max_number         ; DX = remainder
    inc dx                 ; range starts at 1, not 0
    mov secret, dx
    ret
generate_number endp

; KAREEM: Deduct 10 points for a wrong guess.
; The score never becomes negative.
reduce_score proc
    cmp score, 0
    je score_done
    sub score, 10
score_done:
    ret
reduce_score endp

; KAREEM: Read a positive decimal integer (up to 3 digits).
; Return AX = number; AX = 0 for invalid input.
read_number proc
    mov byte ptr [input_buffer + 1], 0
    lea dx, input_buffer
    mov ah, 0Ah
    int 21h
    show_text new_line

    xor cx, cx
    mov cl, [input_buffer + 1]   ; number of characters

    cmp cx, 1
    jb invalid_number
    cmp cx, 3
    ja invalid_number

    lea si, [input_buffer + 2]   ; first typed character
    xor ax, ax

convert_digit:
    mov bl, [si]
    cmp bl, '0'
    jb invalid_number
    cmp bl, '9'
    ja invalid_number

    sub bl, '0'            ; ASCII digit to number
    xor bh, bh
    mov dx, 10
    mul dx                 ; AX = previous value * 10
    add ax, bx             ; add the new digit

    inc si
    loop convert_digit
    ret

invalid_number:
    xor ax, ax
    ret
read_number endp

; KAMRAN: Display a number stored in AX.
; Divide by 10, then print the remainders in reverse order.
print_number proc
    xor cx, cx
    mov bx, 10

split_digits:
    xor dx, dx
    div bx
    push dx
    inc cx
    cmp ax, 0
    jne split_digits

display_digits:
    pop dx
    add dl, '0'            ; convert digit to ASCII
    mov ah, 02h
    int 21h
    loop display_digits
    ret
print_number endp

end main
