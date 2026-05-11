; ==========================================
; Integrated Computer Systems Assignment
; Group 10 - Shape Drawing Program
; Developed in NASM Assembly Language
; ========================================== 



section .data    ; declare .data section

    ; ── syscall numbers ──────────────────────────────────────────────────────
    SYS_READ  equ 0    ; define constant value for SYS_READ
    SYS_WRITE equ 1    ; define constant value for SYS_WRITE
    SYS_EXIT  equ 60    ; define constant value for SYS_EXIT

    ; ── file descriptors ─────────────────────────────────────────────────────
    STDIN  equ 0    ; define constant value for STDIN
    STDOUT equ 1    ; define constant value for STDOUT

    ; ── main menu ────────────────────────────────────────────────────────────
    msg_menu   db '***********************************', 10,    ; define byte data for msg_menu
                  db '   Shape Drawing Program', 10,    ; continued string data
                  db '***********************************', 10,    ; continued string data
                  db ' (1) Draw Circle', 10,    ; continued string data
                  db ' (2) Draw Diamond', 10,    ; continued string data
                  db ' (3) Draw Triangle', 10,    ; continued string data
                  db ' (4) Draw Rectangle', 10,    ; continued string data
                  db ' (5) Draw Square', 10,    ; continued string data
                  db ' (6) Exit', 10,    ; continued string data
                  db '-----------------------------------', 10,    ; continued string data
                  db 'Choose: ', 0    ; continued string data

    ; ── shared prompts ───────────────────────────────────────────────────────
    msg_color  db 'Choose a color: (1) White  (2) Blue  (3) Red  (4) Yellow  (5) Green', 10, 0    ; define byte data for msg_color
    msg_err    db 'Invalid input. Please try again.', 10, 0    ; define byte data for msg_err

    ; ── circle-only prompts ───────────────────────────────────────────────────
    msg_c_size db 'Choose circle size: (1) Small  (2) Medium  (3) Large', 10, 0    ; define byte data for msg_c_size
    msg_c_qty  db 'Choose quantity: (1) One  (2) Two  (3) Three', 10, 0    ; define byte data for msg_c_qty

    ; ── diamond-only prompts ──────────────────────────────────────────────────
    msg_d_size db 'Enter diamond size (2..30): ', 0    ; define byte data for msg_d_size
    msg_d_qty  db 'How many diamonds? (1..20): ', 0    ; define byte data for msg_d_qty
    msg_d_pos  db 'Choose diamond position: (1) Left  (2) Center  (3) Right: ', 0    ; define byte data for msg_d_pos

    ; ── triangle-only prompts ────────────────────────────────────────────────
    msg_t_count  db 'How many triangles? (1..9): ', 0    ; define byte data for msg_t_count
    msg_t_color  db 'Choose color: (1) Red  (2) Green  (3) Yellow  (4) Blue: ', 0    ; define byte data for msg_t_color
    msg_t_size   db 'Choose triangle size (2..15): ', 0    ; define byte data for msg_t_size
    msg_t_pos    db 'Choose position: (1) Left  (2) Middle  (3) Right: ', 0    ; define byte data for msg_t_pos
    msg_t_shade  db '[Random shade applied by CPU timer]', 10, 0    ; define byte data for msg_t_shade

    ; ── rectangle-only prompts ────────────────────────────────────────────────
    msg_r_color  db 'Choose color: (1) Red  (2) Green  (3) Blue: ', 0    ; define byte data for msg_r_color
    msg_r_size   db 'Choose size: (1) Small  (2) Medium  (3) Large: ', 0    ; define byte data for msg_r_size

    ; ── square-only prompts ───────────────────────────────────────────────────
    msg_s_color  db 'Choose color: (1) White  (2) Blue  (3) Red  (4) Yellow  (5) Green: ', 0    ; define byte data for msg_s_color
    msg_s_size   db 'Enter square size (2..30): ', 0    ; define byte data for msg_s_size
    msg_s_count  db 'How many squares? (1..9): ', 0    ; define byte data for msg_s_count
    msg_s_pos    db 'Choose position: (L) Left  (C) Center  (R) Right: ', 0    ; define byte data for msg_s_pos

    ; ── ANSI color escape codes (null-terminated) ─────────────────────────────
    clr_white       db 27, '[37m', 0    ; define byte data for clr_white
    clr_blue        db 27, '[34m', 0    ; define byte data for clr_blue
    clr_red         db 27, '[31m', 0    ; define byte data for clr_red
    clr_yellow      db 27, '[33m', 0    ; define byte data for clr_yellow
    clr_green       db 27, '[32m', 0    ; define byte data for clr_green
    clr_reset       db 27, '[0m',  0    ; define byte data for clr_reset

    ; ── triangle dim/bright ANSI codes (rdtsc randomly picks one per draw) ───
    clr_red_dim     db 27, '[0;31m', 0    ; define byte data for clr_red_dim
    clr_red_bright  db 27, '[1;31m', 0    ; define byte data for clr_red_bright
    clr_grn_dim     db 27, '[0;32m', 0    ; define byte data for clr_grn_dim
    clr_grn_bright  db 27, '[1;32m', 0    ; define byte data for clr_grn_bright
    clr_yel_dim     db 27, '[0;33m', 0    ; define byte data for clr_yel_dim
    clr_yel_bright  db 27, '[1;33m', 0    ; define byte data for clr_yel_bright
    clr_blu_dim     db 27, '[0;34m', 0    ; define byte data for clr_blu_dim
    clr_blu_bright  db 27, '[1;34m', 0    ; define byte data for clr_blu_bright

    ; ── color address lookup table ───────────────────────────────────────────
    colors_tbl dq clr_white, clr_blue, clr_red, clr_yellow, clr_green    ; define quadword data for colors_tbl

    ; ── circle pixel building blocks ─────────────────────────────────────────
    px_space   db ' ', ' '    ; define byte data for px_space
    px_star    db '*', '*'    ; define byte data for px_star

    ; ── single-byte character constants ──────────────────────────────────────
    ch_star    db '*'    ; define byte data for ch_star
    ch_space   db ' '    ; define byte data for ch_space
    newline    db 10    ; define byte data for newline


section .bss    ; declare .bss section

    inbuf       resb 64    ; reserve bytes for inbuf
    linebuf     resb 256    ; reserve bytes for linebuf

    ; ── shared across all shapes ──────────────────────────────────────────────
    chosen_color resq 1    ; reserve quadwords for chosen_color
    color_addr   resq 1    ; reserve quadwords for color_addr

    ; ── circle variables ─────────────────────────────────────────────────────
    c_radius    resb 1    ; reserve bytes for c_radius
    c_count     resb 1    ; reserve bytes for c_count
    c_gap       resb 1    ; reserve bytes for c_gap

    c_y_start   resq 1    ; reserve quadwords for c_y_start
    c_y_end     resq 1    ; reserve quadwords for c_y_end
    c_x_start   resq 1    ; reserve quadwords for c_x_start
    c_x_end     resq 1    ; reserve quadwords for c_x_end
    c_cur_y     resq 1    ; reserve quadwords for c_cur_y
    c_cur_x     resq 1    ; reserve quadwords for c_cur_x

    ; ── diamond variables ─────────────────────────────────────────────────────
    d_size      resq 1    ; reserve quadwords for d_size
    d_count     resq 1    ; reserve quadwords for d_count
    d_pos       resb 1    ; reserve bytes for d_pos

    ; ── triangle variables ────────────────────────────────────────────────────
    t_count     resb 1    ; reserve bytes for t_count
    t_color     resb 1    ; reserve bytes for t_color
    t_size      resb 1    ; reserve bytes for t_size
    t_margin    resb 1    ; reserve bytes for t_margin
    t_shade     resb 1    ; reserve bytes for t_shade

    ; ── rectangle variables ───────────────────────────────────────────────────
    r_rows      resb 1    ; reserve bytes for r_rows
    r_cols      resb 1    ; reserve bytes for r_cols

    ; ── square variables ──────────────────────────────────────────────────────
    s_size      resb 1    ; reserve bytes for s_size
    s_count     resb 1    ; reserve bytes for s_count
    s_pos       resb 1    ; reserve bytes for s_pos


section .text    ; declare .text section

    global _start    ; make _start visible to the linker


; ============================================================================
; _start  program entry point — shows the main menu and dispatches by choice
; ============================================================================
_start:    ; label:  start

main_menu:    ; label: main menu

    mov  rdi, msg_menu    ; move msg_menu into rdi
    call print_cstr    ; call print_cstr

    call read_line    ; call read_line

    mov  al, [inbuf]    ; load [inbuf] into al

    cmp  al, '1'    ; compare al with '1'
    je   run_circle    ; jump to run_circle if the condition is true
    cmp  al, '2'    ; compare al with '2'
    je   run_diamond    ; jump to run_diamond if the condition is true
    cmp  al, '3'    ; compare al with '3'
    je   run_triangle    ; jump to run_triangle if the condition is true
    cmp  al, '4'    ; compare al with '4'
    je   run_rectangle    ; jump to run_rectangle if the condition is true
    cmp  al, '5'    ; compare al with '5'
    je   run_square    ; jump to run_square if the condition is true
    cmp  al, '6'    ; compare al with '6'
    je   do_exit    ; jump to do_exit if the condition is true

    mov  rdi, msg_err    ; move msg_err into rdi
    call print_cstr    ; call print_cstr
    jmp  main_menu    ; jump to main_menu

run_circle:    ; label: run circle
    call c_select_color    ; call c_select_color
    call c_select_size    ; call c_select_size
    call c_select_qty    ; call c_select_qty
    call c_rand_gap    ; call c_rand_gap
    call c_calc_bounds    ; call c_calc_bounds
    call c_draw_all    ; call c_draw_all
    call print_reset    ; call print_reset
    jmp  main_menu    ; jump to main_menu

run_diamond:    ; label: run diamond
    call d_select_color    ; call d_select_color
    call d_select_size    ; call d_select_size
    call d_select_qty    ; call d_select_qty
    call d_select_pos    ; call d_select_pos
    call d_draw_all    ; call d_draw_all
    call print_reset    ; call print_reset
    jmp  main_menu    ; jump to main_menu

run_triangle:    ; label: run triangle
    call t_select_count    ; call t_select_count
    call t_select_color    ; call t_select_color
    call t_select_size    ; call t_select_size
    call t_select_pos    ; call t_select_pos
    call t_draw_all    ; call t_draw_all
    call print_reset    ; call print_reset
    jmp  main_menu    ; jump to main_menu

run_rectangle:    ; label: run rectangle
    call r_select_color    ; call r_select_color
    call r_select_size    ; call r_select_size
    call r_draw    ; call r_draw
    call print_reset    ; call print_reset
    jmp  main_menu    ; jump to main_menu

run_square:    ; label: run square
    call s_select_color    ; call s_select_color
    call s_select_size    ; call s_select_size
    call s_select_count    ; call s_select_count
    call s_select_pos    ; call s_select_pos
    call s_draw_all    ; call s_draw_all
    call print_reset    ; call print_reset
    jmp  main_menu    ; jump to main_menu

do_exit:    ; label: do exit
    mov  rax, SYS_EXIT    ; move SYS_EXIT into rax
    xor  rdi, rdi    ; clear rdi
    syscall    ; call kernel


; ============================================================================
; ── SHARED HELPERS ────────────────────────────────────────────────────────────
; ============================================================================

print_cstr:    ; label: print cstr
    mov  rsi, rdi    ; move rdi into rsi
    xor  rdx, rdx    ; clear rdx
.scan:    ; label: scan
    cmp  byte [rsi + rdx], 0    ; compare byte [rsi + rdx] with 0
    je   .write    ; jump to .write if the condition is true
    inc  rdx    ; increment rdx
    jmp  .scan    ; jump to .scan
.write:    ; label: write
    test rdx, rdx    ; test rdx with rdx
    jz   .done    ; jump to .done if the condition is true
    mov  rax, SYS_WRITE    ; move SYS_WRITE into rax
    mov  rdi, STDOUT    ; move STDOUT into rdi
    syscall    ; call kernel
.done:    ; label: done
    ret    ; return from procedure

write_buf:    ; label: write buf
    mov  rdx, rsi    ; move rsi into rdx
    mov  rsi, rdi    ; move rdi into rsi
    mov  rax, SYS_WRITE    ; move SYS_WRITE into rax
    mov  rdi, STDOUT    ; move STDOUT into rdi
    syscall    ; call kernel
    ret    ; return from procedure

print_reset:    ; label: print reset
    mov  rdi, clr_reset    ; move clr_reset into rdi
    call print_cstr    ; call print_cstr
    ret    ; return from procedure

print_newline:    ; label: print newline
    mov  rdi, newline    ; move newline into rdi
    mov  rsi, 1    ; move 1 into rsi
    call write_buf    ; call write_buf
    ret    ; return from procedure

print_star:    ; label: print star
    mov  rdi, ch_star    ; move ch_star into rdi
    mov  rsi, 1    ; move 1 into rsi
    call write_buf    ; call write_buf
    ret    ; return from procedure

print_space:    ; label: print space
    mov  rdi, ch_space    ; move ch_space into rdi
    mov  rsi, 1    ; move 1 into rsi
    call write_buf    ; call write_buf
    ret    ; return from procedure

read_line:    ; label: read line
    mov  rax, SYS_READ    ; move SYS_READ into rax
    mov  rdi, STDIN    ; move STDIN into rdi
    mov  rsi, inbuf    ; move inbuf into rsi
    mov  rdx, 63    ; move 63 into rdx
    syscall    ; call kernel

    cmp  rax, 0    ; compare rax with 0
    jle  .empty    ; jump to .empty if the condition is true

    mov  byte [inbuf + rax], 0    ; move 0 into byte [inbuf + rax]

    xor  rcx, rcx    ; clear rcx
.strip:    ; label: strip
    cmp  byte [inbuf + rcx], 0    ; compare byte [inbuf + rcx] with 0
    je   .done    ; jump to .done if the condition is true
    cmp  byte [inbuf + rcx], 10    ; compare byte [inbuf + rcx] with 10
    jne  .next    ; jump to .next if the condition is true
    mov  byte [inbuf + rcx], 0    ; move 0 into byte [inbuf + rcx]
    jmp  .done    ; jump to .done
.next:    ; label: next
    inc  rcx    ; increment rcx
    jmp  .strip    ; jump to .strip
.empty:    ; label: empty
    mov  byte [inbuf], 0    ; move 0 into byte [inbuf]
.done:    ; label: done
    ret    ; return from procedure

parse_int:    ; label: parse int
    mov  rsi, inbuf    ; move inbuf into rsi
    xor  rax, rax    ; clear rax
    xor  rdx, rdx    ; clear rdx
    xor  rcx, rcx    ; clear rcx
.skip:    ; label: skip
    mov  r10b, [rsi]    ; load [rsi] into r10b
    cmp  r10b, 0    ; compare r10b with 0
    je   .fail    ; jump to .fail if the condition is true
    cmp  r10b, ' '    ; compare r10b with ' '
    jne  .digits    ; jump to .digits if the condition is true
    inc  rsi    ; increment rsi
    jmp  .skip    ; jump to .skip
.digits:    ; label: digits
    mov  r10b, [rsi]    ; load [rsi] into r10b
    cmp  r10b, 0    ; compare r10b with 0
    je   .after    ; jump to .after if the condition is true
    cmp  r10b, '0'    ; compare r10b with '0'
    jb   .after    ; jump to .after if the condition is true
    cmp  r10b, '9'    ; compare r10b with '9'
    ja   .after    ; jump to .after if the condition is true
    imul rax, rax, 10    ; multiply signed values in rax, rax, 10
    sub  r10b, '0'    ; subtract '0' from r10b
    movzx r11, r10b    ; zero-extend r10b into r11
    add  rax, r11    ; add r11 to rax
    inc  rcx    ; increment rcx
    inc  rsi    ; increment rsi
    jmp  .digits    ; jump to .digits
.after:    ; label: after
    test rcx, rcx    ; test rcx with rcx
    jz   .fail    ; jump to .fail if the condition is true
.tail:    ; label: tail
    mov  r10b, [rsi]    ; load [rsi] into r10b
    cmp  r10b, 0    ; compare r10b with 0
    je   .range    ; jump to .range if the condition is true
    cmp  r10b, ' '    ; compare r10b with ' '
    jne  .fail    ; jump to .fail if the condition is true
    inc  rsi    ; increment rsi
    jmp  .tail    ; jump to .tail
.range:    ; label: range
    cmp  rax, r8    ; compare rax with r8
    jl   .fail    ; jump to .fail if the condition is true
    cmp  rax, r9    ; compare rax with r9
    jg   .fail    ; jump to .fail if the condition is true
    mov  rdx, 1    ; move 1 into rdx
    ret    ; return from procedure
.fail:    ; label: fail
    xor  rax, rax    ; clear rax
    xor  rdx, rdx    ; clear rdx
    ret    ; return from procedure

resolve_color:    ; label: resolve color
    mov  rax, [chosen_color]    ; load [chosen_color] into rax
    dec  rax    ; decrement rax
    shl  rax, 3    ; shift rax left by 3
    mov  rax, [colors_tbl + rax]    ; load [colors_tbl + rax] into rax
    mov  [color_addr], rax    ; store rax into [color_addr]
    ret    ; return from procedure

build_line:    ; label: build line
    xor  rcx, rcx    ; clear rcx
    mov  r8, rdi    ; move rdi into r8
    mov  r9, rsi    ; move rsi into r9
.spaces:    ; label: spaces
    test r8, r8    ; test r8 with r8
    jz   .stars    ; jump to .stars if the condition is true
    mov  byte [linebuf + rcx], ' '    ; move ' ' into byte [linebuf + rcx]
    inc  rcx    ; increment rcx
    dec  r8    ; decrement r8
    jmp  .spaces    ; jump to .spaces
.stars:    ; label: stars
    test r9, r9    ; test r9 with r9
    jz   .built    ; jump to .built if the condition is true
    mov  byte [linebuf + rcx], '*'    ; move '*' into byte [linebuf + rcx]
    inc  rcx    ; increment rcx
    dec  r9    ; decrement r9
    jmp  .stars    ; jump to .stars
.built:    ; label: built
    mov  rax, rcx    ; move rcx into rax
    ret    ; return from procedure


; ============================================================================
; ── CIRCLE PROCEDURES ────────────────────────────────────────────────────────
; ============================================================================

c_select_color:    ; label: c select color
    mov  rdi, msg_color    ; move msg_color into rdi
    call print_cstr    ; call print_cstr

    call read_line    ; call read_line

    mov  r8, 1    ; move 1 into r8
    mov  r9, 5    ; move 5 into r9
    call parse_int    ; call parse_int

    test rdx, rdx    ; test rdx with rdx
    jz   .bad    ; jump to .bad if the condition is true

    mov  [chosen_color], rax    ; store rax into [chosen_color]
    call resolve_color    ; call resolve_color
    ret    ; return from procedure

.bad:    ; label: bad
    mov  rdi, msg_err    ; move msg_err into rdi
    call print_cstr    ; call print_cstr
    jmp  c_select_color    ; jump to c_select_color

c_select_size:    ; label: c select size
    mov  rdi, msg_c_size    ; move msg_c_size into rdi
    call print_cstr    ; call print_cstr

    call read_line    ; call read_line

    mov  r8, 1    ; move 1 into r8
    mov  r9, 3    ; move 3 into r9
    call parse_int    ; call parse_int

    test rdx, rdx    ; test rdx with rdx
    jz   .bad    ; jump to .bad if the condition is true

    cmp  rax, 1    ; compare rax with 1
    je   .small    ; jump to .small if the condition is true
    cmp  rax, 2    ; compare rax with 2
    je   .medium    ; jump to .medium if the condition is true
    jmp  .large    ; jump to .large

.small:    ; label: small
    mov  byte [c_radius], 4    ; move 4 into byte [c_radius]
    ret    ; return from procedure
.medium:    ; label: medium
    mov  byte [c_radius], 8    ; move 8 into byte [c_radius]
    ret    ; return from procedure
.large:    ; label: large
    mov  byte [c_radius], 10    ; move 10 into byte [c_radius]
    ret    ; return from procedure
.bad:    ; label: bad
    mov  rdi, msg_err    ; move msg_err into rdi
    call print_cstr    ; call print_cstr
    jmp  c_select_size    ; jump to c_select_size

c_select_qty:    ; label: c select qty
    mov  rdi, msg_c_qty    ; move msg_c_qty into rdi
    call print_cstr    ; call print_cstr

    call read_line    ; call read_line

    mov  r8, 1    ; move 1 into r8
    mov  r9, 3    ; move 3 into r9
    call parse_int    ; call parse_int

    test rdx, rdx    ; test rdx with rdx
    jz   .bad    ; jump to .bad if the condition is true

    mov  byte [c_count], al    ; move al into byte [c_count]
    ret    ; return from procedure
.bad:    ; label: bad
    mov  rdi, msg_err    ; move msg_err into rdi
    call print_cstr    ; call print_cstr
    jmp  c_select_qty    ; jump to c_select_qty

c_rand_gap:    ; label: c rand gap
    rdtsc    ; read the CPU time-stamp counter
    xor  eax, edx    ; xor eax with edx
    shr  eax, 16    ; shift eax right by 16
    and  eax, 0x07    ; apply bitwise AND of 0x07 to eax
    cmp  eax, 4    ; compare eax with 4
    jle  .store    ; jump to .store if the condition is true
    mov  eax, 4    ; move 4 into eax
.store:    ; label: store
    mov  byte [c_gap], al    ; move al into byte [c_gap]
    ret    ; return from procedure

c_calc_bounds:    ; label: c calc bounds
    movsx rax, byte [c_radius]    ; sign-extend byte [c_radius] into rax
    neg  rax    ; negate rax
    mov  [c_y_start], rax    ; store rax into [c_y_start]
    mov  [c_x_start], rax    ; store rax into [c_x_start]
    movsx rax, byte [c_radius]    ; sign-extend byte [c_radius] into rax
    mov  [c_y_end], rax    ; store rax into [c_y_end]
    mov  [c_x_end], rax    ; store rax into [c_x_end]
    ret    ; return from procedure

c_draw_all:    ; label: c draw all
    push r12    ; push r12 onto the stack
    push r13    ; push r13 onto the stack
    push r14    ; push r14 onto the stack
    push r15    ; push r15 onto the stack

    movsx rax, byte [c_radius]    ; sign-extend byte [c_radius] into rax
    imul  rax, rax    ; multiply signed values in rax, rax
    mov   r12, rax    ; move rax into r12

    movsx rax, byte [c_radius]    ; sign-extend byte [c_radius] into rax
    dec   rax    ; decrement rax
    imul  rax, rax    ; multiply signed values in rax, rax
    mov   r13, rax    ; move rax into r13

    movzx r14, byte [c_count]    ; zero-extend byte [c_count] into r14

.circle_loop:    ; label: circle loop
    test  r14, r14    ; test r14 with r14
    jz    .all_done    ; jump to .all_done if the condition is true

    mov  rax, [c_y_start]    ; load [c_y_start] into rax
    mov  [c_cur_y], rax    ; store rax into [c_cur_y]

.row_loop:    ; label: row loop
    mov  rax, [c_cur_y]    ; load [c_cur_y] into rax
    cmp  rax, [c_y_end]    ; compare rax with [c_y_end]
    jg   .circle_done    ; jump to .circle_done if the condition is true

    mov  rdi, [color_addr]    ; load [color_addr] into rdi
    call print_cstr    ; call print_cstr

    mov  rax, [c_x_start]    ; load [c_x_start] into rax
    mov  [c_cur_x], rax    ; store rax into [c_cur_x]

.col_loop:    ; label: col loop
    mov  rax, [c_cur_x]    ; load [c_cur_x] into rax
    cmp  rax, [c_x_end]    ; compare rax with [c_x_end]
    jg   .end_row    ; jump to .end_row if the condition is true

    mov  rax, [c_cur_x]    ; load [c_cur_x] into rax
    imul rax, rax    ; multiply signed values in rax, rax

    mov  rcx, [c_cur_y]    ; load [c_cur_y] into rcx
    imul rcx, rcx    ; multiply signed values in rcx, rcx

    add  rax, rcx    ; add rcx to rax

    cmp  rax, r12    ; compare rax with r12
    jg   .blank    ; jump to .blank if the condition is true
    cmp  rax, r13    ; compare rax with r13
    jl   .blank    ; jump to .blank if the condition is true

    mov  rdi, px_star    ; move px_star into rdi
    mov  rsi, 2    ; move 2 into rsi
    call write_buf    ; call write_buf
    jmp  .next_col    ; jump to .next_col

.blank:    ; label: blank
    mov  rdi, px_space    ; move px_space into rdi
    mov  rsi, 2    ; move 2 into rsi
    call write_buf    ; call write_buf

.next_col:    ; label: next col
    inc  qword [c_cur_x]    ; increment qword [c_cur_x]
    jmp  .col_loop    ; jump to .col_loop

.end_row:    ; label: end row
    mov  rdi, clr_reset    ; move clr_reset into rdi
    call print_cstr    ; call print_cstr

    call print_newline    ; call print_newline

    inc  qword [c_cur_y]    ; increment qword [c_cur_y]
    jmp  .row_loop    ; jump to .row_loop

.circle_done:    ; label: circle done
    dec  r14    ; decrement r14
    test r14, r14    ; test r14 with r14
    jz   .all_done    ; jump to .all_done if the condition is true

    movzx r15, byte [c_gap]    ; zero-extend byte [c_gap] into r15
    test  r15, r15    ; test r15 with r15
    jz    .circle_loop    ; jump to .circle_loop if the condition is true

.gap_loop:    ; label: gap loop
    call print_newline    ; call print_newline
    dec  r15    ; decrement r15
    jnz  .gap_loop    ; jump to .gap_loop if the condition is true

    jmp  .circle_loop    ; jump to .circle_loop

.all_done:    ; label: all done
    pop  r15    ; pop the top of the stack into r15
    pop  r14    ; pop the top of the stack into r14
    pop  r13    ; pop the top of the stack into r13
    pop  r12    ; pop the top of the stack into r12
    ret    ; return from procedure


; ============================================================================
; ── DIAMOND PROCEDURES ───────────────────────────────────────────────────────
; ============================================================================

d_select_color:    ; label: d select color
    mov  rdi, msg_color    ; move msg_color into rdi
    call print_cstr    ; call print_cstr
    call read_line    ; call read_line
    mov  r8, 1    ; move 1 into r8
    mov  r9, 5    ; move 5 into r9
    call parse_int    ; call parse_int
    test rdx, rdx    ; test rdx with rdx
    jz   .bad    ; jump to .bad if the condition is true
    mov  [chosen_color], rax    ; store rax into [chosen_color]
    call resolve_color    ; call resolve_color
    ret    ; return from procedure
.bad:    ; label: bad
    mov  rdi, msg_err    ; move msg_err into rdi
    call print_cstr    ; call print_cstr
    jmp  d_select_color    ; jump to d_select_color

d_select_size:    ; label: d select size
    mov  rdi, msg_d_size    ; move msg_d_size into rdi
    call print_cstr    ; call print_cstr
    call read_line    ; call read_line
    mov  r8, 2    ; move 2 into r8
    mov  r9, 30    ; move 30 into r9
    call parse_int    ; call parse_int
    test rdx, rdx    ; test rdx with rdx
    jz   .bad    ; jump to .bad if the condition is true
    mov  [d_size], rax    ; store rax into [d_size]
    ret    ; return from procedure
.bad:    ; label: bad
    mov  rdi, msg_err    ; move msg_err into rdi
    call print_cstr    ; call print_cstr
    jmp  d_select_size    ; jump to d_select_size

d_select_qty:    ; label: d select qty
    mov  rdi, msg_d_qty    ; move msg_d_qty into rdi
    call print_cstr    ; call print_cstr
    call read_line    ; call read_line
    mov  r8, 1    ; move 1 into r8
    mov  r9, 20    ; move 20 into r9
    call parse_int    ; call parse_int
    test rdx, rdx    ; test rdx with rdx
    jz   .bad    ; jump to .bad if the condition is true
    mov  [d_count], rax    ; store rax into [d_count]
    ret    ; return from procedure
.bad:    ; label: bad
    mov  rdi, msg_err    ; move msg_err into rdi
    call print_cstr    ; call print_cstr
    jmp  d_select_qty    ; jump to d_select_qty

d_select_pos:    ; label: d select pos
    mov  rdi, msg_d_pos    ; move msg_d_pos into rdi
    call print_cstr    ; call print_cstr
    call read_line    ; call read_line
    mov  r8, 1    ; move 1 into r8
    mov  r9, 3    ; move 3 into r9
    call parse_int    ; call parse_int
    test rdx, rdx    ; test rdx with rdx
    jz   .bad    ; jump to .bad if the condition is true
    mov  byte [d_pos], al    ; move al into byte [d_pos]
    ret    ; return from procedure
.bad:    ; label: bad
    mov  rdi, msg_err    ; move msg_err into rdi
    call print_cstr    ; call print_cstr
    jmp  d_select_pos    ; jump to d_select_pos

d_draw_all:    ; label: d draw all
    push r12    ; push r12 onto the stack
    push r13    ; push r13 onto the stack

    mov  r13, [d_count]    ; load [d_count] into r13
    xor  r12, r12    ; clear r12

.loop:    ; label: loop
    cmp  r12, r13    ; compare r12 with r13
    jge  .done    ; jump to .done if the condition is true

    mov  rdi, [d_size]    ; load [d_size] into rdi
    mov  rsi, [color_addr]    ; load [color_addr] into rsi
    call d_draw_one    ; call d_draw_one

    call print_newline    ; call print_newline

    inc  r12    ; increment r12
    jmp  .loop    ; jump to .loop

.done:    ; label: done
    pop  r13    ; pop the top of the stack into r13
    pop  r12    ; pop the top of the stack into r12
    ret    ; return from procedure

d_draw_one:    ; label: d draw one
    push rbx    ; push rbx onto the stack
    push r12    ; push r12 onto the stack
    push r13    ; push r13 onto the stack
    push r14    ; push r14 onto the stack
    push r15    ; push r15 onto the stack

    mov  r12, rdi    ; move rdi into r12
    mov  r13, rsi    ; move rsi into r13
    xor  r14, r14    ; clear r14

.upper:    ; label: upper
    cmp  r14, r12    ; compare r14 with r12
    jge  .start_lower    ; jump to .start_lower if the condition is true

    mov  rdi, r12    ; move r12 into rdi
    dec  rdi    ; decrement rdi
    sub  rdi, r14    ; subtract r14 from rdi

    mov  rsi, r14    ; move r14 into rsi
    shl  rsi, 1    ; shift rsi left by 1
    inc  rsi    ; increment rsi

    call build_line    ; call build_line
    mov  rbx, rax    ; move rax into rbx

    mov  rdi, r13    ; move r13 into rdi
    call print_cstr    ; call print_cstr

    call d_print_margin    ; call d_print_margin

    mov  rdi, linebuf    ; move linebuf into rdi
    mov  rsi, rbx    ; move rbx into rsi
    call write_buf    ; call write_buf

    mov  rdi, clr_reset    ; move clr_reset into rdi
    call print_cstr    ; call print_cstr
    call print_newline    ; call print_newline

    inc  r14    ; increment r14
    jmp  .upper    ; jump to .upper

.start_lower:    ; label: start lower
    mov  r14, r12    ; move r12 into r14
    sub  r14, 2    ; subtract 2 from r14

.lower:    ; label: lower
    cmp  r14, 0    ; compare r14 with 0
    jl   .done    ; jump to .done if the condition is true

    mov  rdi, r12    ; move r12 into rdi
    dec  rdi    ; decrement rdi
    sub  rdi, r14    ; subtract r14 from rdi

    mov  rsi, r14    ; move r14 into rsi
    shl  rsi, 1    ; shift rsi left by 1
    inc  rsi    ; increment rsi

    call build_line    ; call build_line
    mov  rbx, rax    ; move rax into rbx

    mov  rdi, r13    ; move r13 into rdi
    call print_cstr    ; call print_cstr

    call d_print_margin    ; call d_print_margin

    mov  rdi, linebuf    ; move linebuf into rdi
    mov  rsi, rbx    ; move rbx into rsi
    call write_buf    ; call write_buf

    mov  rdi, clr_reset    ; move clr_reset into rdi
    call print_cstr    ; call print_cstr
    call print_newline    ; call print_newline

    dec  r14    ; decrement r14
    jmp  .lower    ; jump to .lower

.done:    ; label: done
    pop  r15    ; pop the top of the stack into r15
    pop  r14    ; pop the top of the stack into r14
    pop  r13    ; pop the top of the stack into r13
    pop  r12    ; pop the top of the stack into r12
    pop  rbx    ; pop the top of the stack into rbx
    ret    ; return from procedure

d_print_margin:    ; label: d print margin
    push r15    ; push r15 onto the stack

    mov  al, [d_pos]    ; load [d_pos] into al
    cmp  al, 1    ; compare al with 1
    je   .left    ; jump to .left if the condition is true
    cmp  al, 2    ; compare al with 2
    je   .center    ; jump to .center if the condition is true

    mov  r15, 40    ; move 40 into r15
    jmp  .loop    ; jump to .loop

.center:    ; label: center
    mov  r15, 20    ; move 20 into r15
    jmp  .loop    ; jump to .loop

.left:    ; label: left
    xor  r15, r15    ; clear r15

.loop:    ; label: loop
    test r15, r15    ; test r15 with r15
    jz   .done    ; jump to .done if the condition is true
    call print_space    ; call print_space
    dec  r15    ; decrement r15
    jmp  .loop    ; jump to .loop

.done:    ; label: done
    pop  r15    ; pop the top of the stack into r15
    ret    ; return from procedure


; ============================================================================
; ── TRIANGLE PROCEDURES ───────────────────────────────────────────────────────
; ============================================================================

t_select_count:    ; label: t select count
    mov  rdi, msg_t_count    ; move msg_t_count into rdi
    call print_cstr    ; call print_cstr

    call read_line    ; call read_line

    mov  r8, 1    ; move 1 into r8
    mov  r9, 9    ; move 9 into r9
    call parse_int    ; call parse_int

    test rdx, rdx    ; test rdx with rdx
    jz   .bad    ; jump to .bad if the condition is true

   mov  byte [t_count], al    ; move al into byte [t_count]
    ret    ; return from procedure
.bad:    ; label: bad
    mov  rdi, msg_err    ; move msg_err into rdi
    call print_cstr    ; call print_cstr
    jmp  t_select_count    ; jump to t_select_count

t_select_color:    ; label: t select color
    mov  rdi, msg_t_color    ; move msg_t_color into rdi
    call print_cstr    ; call print_cstr

    call read_line    ; call read_line

    mov  al, [inbuf]    ; load [inbuf] into al
    cmp  al, '1'    ; compare al with '1'
    jb   .bad    ; jump to .bad if the condition is true
    cmp  al, '4'    ; compare al with '4'
    ja   .bad    ; jump to .bad if the condition is true

    mov  [t_color], al    ; store al into [t_color]


    call t_apply_color    ; call t_apply_color
    ret    ; return from procedure

.bad:    ; label: bad
    mov  rdi, msg_err    ; move msg_err into rdi
    call print_cstr    ; call print_cstr
    jmp  t_select_color    ; jump to t_select_color

t_apply_color:
    mov  bl, [t_color]

    cmp  bl, '1'
    je   .red
    cmp  bl, '2'
    je   .green
    cmp  bl, '3'
    je   .yellow

    mov  rdi, clr_blue
    jmp  .print

.red:
    mov  rdi, clr_red
    jmp  .print

.green:
    mov  rdi, clr_green
    jmp  .print

.yellow:
    mov  rdi, clr_yellow

.print:
    call print_cstr
    ret
t_select_size:    ; label: t select size
    mov  rdi, msg_t_size    ; move msg_t_size into rdi
    call print_cstr    ; call print_cstr

    call read_line    ; call read_line

    mov  r8, 2    ; move 2 into r8
    mov  r9, 15    ; move 15 into r9
    call parse_int    ; call parse_int

    test rdx, rdx    ; test rdx with rdx
    jz   .bad    ; jump to .bad if the condition is true

    mov  byte [t_size], al    ; move al into byte [t_size]
    ret    ; return from procedure
.bad:    ; label: bad
    mov  rdi, msg_err    ; move msg_err into rdi
    call print_cstr    ; call print_cstr
    jmp  t_select_size    ; jump to t_select_size

t_select_pos:    ; label: t select pos
    mov  rdi, msg_t_pos    ; move msg_t_pos into rdi
    call print_cstr    ; call print_cstr

    call read_line    ; call read_line

    mov  al, [inbuf]    ; load [inbuf] into al

    cmp  al, '1'    ; compare al with '1'
    je   .left    ; jump to .left if the condition is true
    cmp  al, '2'    ; compare al with '2'
    je   .middle    ; jump to .middle if the condition is true
    cmp  al, '3'    ; compare al with '3'
    je   .right    ; jump to .right if the condition is true

    mov  rdi, msg_err    ; move msg_err into rdi
    call print_cstr    ; call print_cstr
    jmp  t_select_pos    ; jump to t_select_pos

.left:    ; label: left
    mov  byte [t_margin], 0    ; move 0 into byte [t_margin]
    ret    ; return from procedure
.middle:    ; label: middle
    mov  byte [t_margin], 15    ; move 15 into byte [t_margin]
    ret    ; return from procedure
.right:    ; label: right
    mov  byte [t_margin], 30    ; move 30 into byte [t_margin]
    ret    ; return from procedure

t_draw_all:    ; label: t draw all
    push r12    ; push r12 onto the stack
    push r13    ; push r13 onto the stack

    movzx r13, byte [t_count]    ; zero-extend byte [t_count] into r13
    xor   r12, r12    ; clear r12

.loop:    ; label: loop
    cmp  r12, r13    ; compare r12 with r13
    jge  .done    ; jump to .done if the condition is true

    call t_apply_color    ; call t_apply_color
    call t_draw_one    ; call t_draw_one
    call print_reset    ; call print_reset
    call print_newline    ; call print_newline

    inc  r12    ; increment r12
    jmp  .loop    ; jump to .loop

.done:    ; label: done
    pop  r13    ; pop the top of the stack into r13
    pop  r12    ; pop the top of the stack into r12
    ret    ; return from procedure

t_draw_one:    ; label: t draw one
    push r12    ; push r12 onto the stack
    push r13    ; push r13 onto the stack
    push r14    ; push r14 onto the stack

    movzx r12, byte [t_size]    ; zero-extend byte [t_size] into r12
    mov   r13, 1    ; move 1 into r13

.row_loop:    ; label: row loop
    mov  rax, r12    ; move r12 into rax
    inc  rax    ; increment rax
    cmp  r13, rax    ; compare r13 with rax
    jge  .done    ; jump to .done if the condition is true

.align:    ; label: align
    movzx r14, byte [t_margin]    ; zero-extend byte [t_margin] into r14
    test  r14, r14    ; test r14 with r14
    jz    .shape_align    ; jump to .shape_align if the condition is true

.margin_loop:    ; label: margin loop
    call print_space    ; call print_space
    dec  r14    ; decrement r14
    jnz  .margin_loop    ; jump to .margin_loop if the condition is true

.shape_align:    ; label: shape align
    mov  r14, r12    ; move r12 into r14
    sub  r14, r13    ; subtract r13 from r14

.align_loop:    ; label: align loop
    test r14, r14    ; test r14 with r14
    jz   .stars    ; jump to .stars if the condition is true
    call print_space    ; call print_space
    dec  r14    ; decrement r14
    jmp  .align_loop    ; jump to .align_loop

.stars:    ; label: stars
    mov  r14, r13    ; move r13 into r14
    shl  r14, 1    ; shift r14 left by 1
    dec  r14    ; decrement r14

.star_loop:    ; label: star loop
    test r14, r14    ; test r14 with r14
    jz   .end_row    ; jump to .end_row if the condition is true
    call print_star    ; call print_star
    dec  r14    ; decrement r14
    jmp  .star_loop    ; jump to .star_loop

.end_row:    ; label: end row
    call print_newline    ; call print_newline
    inc  r13    ; increment r13
    jmp  .row_loop    ; jump to .row_loop

.done:    ; label: done
    pop  r14    ; pop the top of the stack into r14
    pop  r13    ; pop the top of the stack into r13
    pop  r12    ; pop the top of the stack into r12
    ret    ; return from procedure


; ============================================================================
; ── RECTANGLE PROCEDURES ─────────────────────────────────────────────────────
; ============================================================================

r_select_color:    ; label: r select color
    mov  rdi, msg_r_color    ; move msg_r_color into rdi
    call print_cstr    ; call print_cstr

    call read_line    ; call read_line

    mov  r8, 1    ; move 1 into r8
    mov  r9, 3    ; move 3 into r9
    call parse_int    ; call parse_int

    test rdx, rdx    ; test rdx with rdx
    jz   .bad    ; jump to .bad if the condition is true

    cmp  rax, 1    ; compare rax with 1
    je   .red    ; jump to .red if the condition is true
    cmp  rax, 2    ; compare rax with 2
    je   .green    ; jump to .green if the condition is true

    mov  qword [chosen_color], 2    ; move 2 into qword [chosen_color]
    jmp  .resolve    ; jump to .resolve

.red:    ; label: red
    mov  qword [chosen_color], 3    ; move 3 into qword [chosen_color]
    jmp  .resolve    ; jump to .resolve

.green:    ; label: green
    mov  qword [chosen_color], 5    ; move 5 into qword [chosen_color]

.resolve:    ; label: resolve
    call resolve_color    ; call resolve_color
    ret    ; return from procedure

.bad:    ; label: bad
    mov  rdi, msg_err    ; move msg_err into rdi
    call print_cstr    ; call print_cstr
    jmp  r_select_color    ; jump to r_select_color

r_select_size:    ; label: r select size
    mov  rdi, msg_r_size    ; move msg_r_size into rdi
    call print_cstr    ; call print_cstr

    call read_line    ; call read_line

    mov  r8, 1    ; move 1 into r8
    mov  r9, 3    ; move 3 into r9
    call parse_int    ; call parse_int

    test rdx, rdx    ; test rdx with rdx
    jz   .bad    ; jump to .bad if the condition is true

    cmp  rax, 1    ; compare rax with 1
    je   .small    ; jump to .small if the condition is true
    cmp  rax, 2    ; compare rax with 2
    je   .medium    ; jump to .medium if the condition is true
    jmp  .large    ; jump to .large

.small:    ; label: small
    mov  byte [r_rows], 5    ; move 5 into byte [r_rows]
    mov  byte [r_cols], 20    ; move 20 into byte [r_cols]
    ret    ; return from procedure
.medium:    ; label: medium
    mov  byte [r_rows], 10    ; move 10 into byte [r_rows]
    mov  byte [r_cols], 40    ; move 40 into byte [r_cols]
    ret    ; return from procedure
.large:    ; label: large
    mov  byte [r_rows], 15    ; move 15 into byte [r_rows]
    mov  byte [r_cols], 60    ; move 60 into byte [r_cols]
    ret    ; return from procedure
.bad:    ; label: bad
    mov  rdi, msg_err    ; move msg_err into rdi
    call print_cstr    ; call print_cstr
    jmp  r_select_size    ; jump to r_select_size

r_draw:    ; label: r draw
    push r12    ; push r12 onto the stack
    push r13    ; push r13 onto the stack

    mov  rdi, [color_addr]    ; load [color_addr] into rdi
    call print_cstr    ; call print_cstr

    movzx r12, byte [r_rows]    ; zero-extend byte [r_rows] into r12
    movzx r13, byte [r_cols]    ; zero-extend byte [r_cols] into r13

.row_loop:    ; label: row loop
    test r12, r12    ; test r12 with r12
    jz   .done    ; jump to .done if the condition is true

    mov  rdi, 0    ; move 0 into rdi
    mov  rsi, r13    ; move r13 into rsi
    call build_line    ; call build_line

    mov  rdi, linebuf    ; move linebuf into rdi
    mov  rsi, rax    ; move rax into rsi
    call write_buf    ; call write_buf

    call print_newline    ; call print_newline

    dec  r12    ; decrement r12
    jmp  .row_loop    ; jump to .row_loop

.done:    ; label: done
    pop  r13    ; pop the top of the stack into r13
    pop  r12    ; pop the top of the stack into r12
    ret    ; return from procedure


; ============================================================================
; ── SQUARE PROCEDURES ────────────────────────────────────────────────────────
; ============================================================================

s_select_color:    ; label: s select color
    mov  rdi, msg_s_color    ; move msg_s_color into rdi
    call print_cstr    ; call print_cstr

    call read_line    ; call read_line

    mov  r8, 1    ; move 1 into r8
    mov  r9, 5    ; move 5 into r9
    call parse_int    ; call parse_int

    test rdx, rdx    ; test rdx with rdx
    jz   .bad    ; jump to .bad if the condition is true

    mov  [chosen_color], rax    ; store rax into [chosen_color]
    call resolve_color    ; call resolve_color
    ret    ; return from procedure

.bad:    ; label: bad
    mov  rdi, msg_err    ; move msg_err into rdi
    call print_cstr    ; call print_cstr
    jmp  s_select_color    ; jump to s_select_color

s_select_size:    ; label: s select size
    mov  rdi, msg_s_size    ; move msg_s_size into rdi
    call print_cstr    ; call print_cstr

    call read_line    ; call read_line

    mov  r8, 2    ; move 2 into r8
    mov  r9, 30    ; move 30 into r9
    call parse_int    ; call parse_int

    test rdx, rdx    ; test rdx with rdx
    jz   .bad    ; jump to .bad if the condition is true

    mov  byte [s_size], al    ; move al into byte [s_size]
    ret    ; return from procedure

.bad:    ; label: bad
    mov  rdi, msg_err    ; move msg_err into rdi
    call print_cstr    ; call print_cstr
    jmp  s_select_size    ; jump to s_select_size

s_select_count:    ; label: s select count
    mov  rdi, msg_s_count    ; move msg_s_count into rdi
    call print_cstr    ; call print_cstr

    call read_line    ; call read_line

    mov  r8, 1    ; move 1 into r8
    mov  r9, 9    ; move 9 into r9
    call parse_int    ; call parse_int

    test rdx, rdx    ; test rdx with rdx
    jz   .bad    ; jump to .bad if the condition is true

    mov  byte [s_count], al    ; move al into byte [s_count]
    ret    ; return from procedure

.bad:    ; label: bad
    mov  rdi, msg_err    ; move msg_err into rdi
    call print_cstr    ; call print_cstr
    jmp  s_select_count    ; jump to s_select_count

s_select_pos:    ; label: s select pos
    mov  rdi, msg_s_pos    ; move msg_s_pos into rdi
    call print_cstr    ; call print_cstr

    call read_line    ; call read_line

    mov  al, [inbuf]    ; load [inbuf] into al

    cmp  al, 'L'    ; compare al with 'L'
    je   .ok    ; jump to .ok if the condition is true
    cmp  al, 'C'    ; compare al with 'C'
    je   .ok    ; jump to .ok if the condition is true
    cmp  al, 'R'    ; compare al with 'R'
    je   .ok    ; jump to .ok if the condition is true

    mov  rdi, msg_err    ; move msg_err into rdi
    call print_cstr    ; call print_cstr
    jmp  s_select_pos    ; jump to s_select_pos

.ok:    ; label: ok
    mov  [s_pos], al    ; store al into [s_pos]
    ret    ; return from procedure

s_draw_all:    ; label: s draw all
    push r12    ; push r12 onto the stack
    push r13    ; push r13 onto the stack

    movzx r13, byte [s_count]    ; zero-extend byte [s_count] into r13
    xor   r12, r12    ; clear r12

.loop:    ; label: loop
    cmp  r12, r13    ; compare r12 with r13
    jge  .done    ; jump to .done if the condition is true

    call s_draw_one    ; call s_draw_one
    call print_newline    ; call print_newline

    inc  r12    ; increment r12
    jmp  .loop    ; jump to .loop

.done:    ; label: done
    pop  r13    ; pop the top of the stack into r13
    pop  r12    ; pop the top of the stack into r12
    ret    ; return from procedure

s_draw_one:
    push r12                      ; save r12
    push r13                      ; save r13
    push r14                      ; save r14
    push r15                      ; save r15

    mov  rdi, [color_addr]        ; load selected color
    call print_cstr               ; print color escape code

    movzx r12, byte [s_size]      ; load user input size
    shr   r12, 1                  ; halve it because each px_star is double-width
    cmp   r12, 1                  ; check if size is at least 1
    jge   .size_ok                ; if yes, continue
    mov   r12, 1                  ; otherwise force minimum size 1

.size_ok:
    mov   r13, r12                ; copy size for width calculations

    mov  al, [s_pos]              ; load square position choice

    cmp  al, 'L'                  ; is it Left?
    je   .pos_left                ; jump if left
    cmp  al, 'C'                  ; is it Center?
    je   .pos_center              ; jump if center
    jmp  .pos_right               ; otherwise use right
.pos_left:    ; label: pos left
    xor  r14, r14    ; clear r14
    jmp  .draw_rows    ; jump to .draw_rows

.pos_center:    ; label: pos center
    mov  r14, r13    ; move r13 into r14
    shl  r14, 1    ; shift r14 left by 1
    mov  rax, 60    ; move 60 into rax
    sub  rax, r14    ; subtract r14 from rax
    shr  rax, 1    ; shift rax right by 1
    mov  r14, rax    ; move rax into r14
    jmp  .draw_rows    ; jump to .draw_rows

.pos_right:    ; label: pos right (FIX: new dedicated label, margin = 60 - size*2)
    mov  r14, r13    ; move r13 into r14
    shl  r14, 1    ; shift r14 left by 1
    mov  rax, 60    ; move 60 into rax
    sub  rax, r14    ; subtract r14 from rax
    mov  r14, rax    ; move rax into r14
    ; fall through to .draw_rows

.draw_rows:    ; label: draw rows
    test r12, r12    ; test r12 with r12
    jz   .done    ; jump to .done if the condition is true

    mov  r15, r14    ; move r14 into r15

.space_loop:    ; label: space loop
    test r15, r15    ; test r15 with r15
    jz   .print_stars    ; jump to .print_stars if the condition is true
    call print_space    ; call print_space
    dec  r15    ; decrement r15
    jmp  .space_loop    ; jump to .space_loop

.print_stars:    ; label: print stars
    mov  r15, r13    ; move r13 into r15

.star_loop:    ; label: star loop
    test r15, r15    ; test r15 with r15
    jz   .end_row    ; jump to .end_row if the condition is true
    mov  rdi, px_star    ; move px_star into rdi
    mov  rsi, 2    ; move 2 into rsi
    call write_buf    ; call write_buf
    dec  r15    ; decrement r15
    jmp  .star_loop    ; jump to .star_loop

.end_row:    ; label: end row
    call print_newline    ; call print_newline
    dec  r12    ; decrement r12
    jmp  .draw_rows    ; jump to .draw_rows

.done:    ; label: done
    mov  rdi, clr_reset    ; move clr_reset into rdi
    call print_cstr    ; call print_cstr

    pop  r15    ; pop the top of the stack into r15
    pop  r14    ; pop the top of the stack into r14
    pop  r13    ; pop the top of the stack into r13
    pop  r12    ; pop the top of the stack into r12
    ret    ; return from procedure


