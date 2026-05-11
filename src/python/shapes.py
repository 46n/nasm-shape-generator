"""
==========================================
Integrated Computer Systems Assignment
Group 10 - Shape Drawing Program
Python equivalent of the NASM Assembly version
==========================================

PURPOSE:
    This file is a direct Python translation of shapes.asm, written to
    demonstrate the contrast between a high-level language (Python) and a
    low-level language (x86-64 NASM Assembly).

ASSEMBLY vs PYTHON — key differences visible here:
    • Memory management : ASM uses .bss/.data sections, manual registers, and
      syscalls.  Python uses built-in objects and a garbage collector.
    • Control flow     : ASM uses JMP/JE/JNE labels.  Python uses if/while/for.
    • I/O              : ASM calls SYS_READ / SYS_WRITE (syscall 0/1).
                         Python uses input() and print().
    • Integer parsing  : ASM has a hand-written parse_int routine with byte
                         scanning.  Python has int() with try/except.
    • Randomness       : ASM reads the CPU timestamp counter (RDTSC).
                         Python uses the random module.
    • Functions        : ASM uses CALL/RET with manual stack management (PUSH/POP).
                         Python uses def with automatic call frames.
"""

import random
import sys

# ── ANSI color codes ─────────────────────────────────────────────────────────
# In ASM these were null-terminated byte strings stored in .data:
#   clr_white  db 27, '[37m', 0
#   clr_blue   db 27, '[34m', 0  …etc.
COLORS = {
    1: "\033[37m",   # White
    2: "\033[34m",   # Blue
    3: "\033[31m",   # Red
    4: "\033[33m",   # Yellow
    5: "\033[32m",   # Green
}
RESET = "\033[0m"

# Triangle shade variants — in ASM picked via RDTSC (CPU timer), here via random
TRIANGLE_SHADES = {
    1: ["\033[0;31m", "\033[1;31m"],  # Red dim / bright
    2: ["\033[0;32m", "\033[1;32m"],  # Green dim / bright
    3: ["\033[0;33m", "\033[1;33m"],  # Yellow dim / bright
    4: ["\033[0;34m", "\033[1;34m"],  # Blue dim / bright
}

# ── Shared error message ──────────────────────────────────────────────────────
# In ASM: msg_err db 'Invalid input. Please try again.', 10, 0
ERR = "Invalid input. Please try again."


# =============================================================================
# SHARED HELPERS
# Equivalent to: print_cstr, read_line, parse_int, resolve_color, build_line
# =============================================================================

def read_int(prompt: str, lo: int, hi: int) -> int:
    """
    Prompt the user and return a validated integer in [lo, hi].

    ASM equivalent:
        print_cstr  → prints the prompt
        read_line   → SYS_READ into inbuf (up to 63 bytes, strips newline)
        parse_int   → hand-written digit scanner with range check via r8/r9
        (loops back on failure just like the .bad: labels in ASM)
    """
    while True:
        raw = input(prompt).strip()
        try:
            value = int(raw)
            if lo <= value <= hi:
                return value
        except ValueError:
            pass
        print(ERR)


def read_choice(prompt: str, valid: str) -> str:
    """
    Prompt the user and return a single character that is in `valid`.

    ASM equivalent:
        read_line → reads inbuf
        cmp [inbuf], 'X' / je .ok  (repeated for each valid char)
        jmp <label>  on mismatch → error message → loop
    """
    while True:
        raw = input(prompt).strip().upper()
        if raw and raw[0] in valid:
            return raw[0]
        print(ERR)


def apply_color(code: str, text: str) -> str:
    """Wrap text in an ANSI color code and reset. Mirrors print_cstr(color_addr)."""
    return f"{code}{text}{RESET}"


def print_reset():
    """
    ASM: mov rdi, clr_reset / call print_cstr
    Flushes the ANSI reset code so the terminal returns to default color.
    """
    print(RESET, end="", flush=True)


# =============================================================================
# CIRCLE
# ASM sections: c_select_color, c_select_size, c_select_qty,
#               c_rand_gap, c_calc_bounds, c_draw_all
# =============================================================================

def circle_select_color() -> str:
    """
    ASM: c_select_color
        Prints msg_color, reads 1-5, stores into chosen_color, calls resolve_color.
    """
    choice = read_int(
        "Choose a color: (1) White  (2) Blue  (3) Red  (4) Yellow  (5) Green\n> ",
        1, 5
    )
    return COLORS[choice]


def circle_select_size() -> int:
    """
    ASM: c_select_size
        Reads 1-3, maps to c_radius: 1→4, 2→8, 3→10
    """
    choice = read_int(
        "Choose circle size: (1) Small  (2) Medium  (3) Large\n> ",
        1, 3
    )
    return {1: 4, 2: 8, 3: 10}[choice]


def circle_select_qty() -> int:
    """
    ASM: c_select_qty
        Reads 1-3, stores into c_count.
    """
    return read_int(
        "Choose quantity: (1) One  (2) Two  (3) Three\n> ",
        1, 3
    )


def circle_rand_gap() -> int:
    """
    ASM: c_rand_gap
        Uses RDTSC (CPU timestamp counter), XORs high/low halves, masks to 0-7,
        clamps to 0-4, stores into c_gap.
    Python uses random.randint as the equivalent randomness source.
    """
    return random.randint(0, 4)


def circle_draw_one(radius: int, color: str):
    """
    ASM: c_draw_all inner loop (row_loop / col_loop)
        Iterates y from -radius to +radius, x from -radius to +radius.
        Prints '**' if (x²+y²) is between (r-1)² and r² (the ring condition),
        otherwise '  ' (two spaces to keep aspect ratio since px_star is 2 bytes wide).
    """
    r_sq = radius * radius
    r_inner_sq = (radius - 1) * (radius - 1)
    for y in range(-radius, radius + 1):
        row = ""
        for x in range(-radius, radius + 1):
            dist_sq = x * x + y * y
            if r_inner_sq <= dist_sq <= r_sq:
                row += "**"
            else:
                row += "  "
        print(f"{color}{row}{RESET}")


def run_circle():
    """
    ASM: run_circle
        call c_select_color / c_select_size / c_select_qty /
             c_rand_gap / c_calc_bounds / c_draw_all / print_reset
    """
    color  = circle_select_color()
    radius = circle_select_size()
    count  = circle_select_qty()
    gap    = circle_rand_gap()

    for i in range(count):
        circle_draw_one(radius, color)
        if i < count - 1:
            print("\n" * gap, end="")   # ASM: .gap_loop / print_newline × gap

    print_reset()


# =============================================================================
# DIAMOND
# ASM sections: d_select_color, d_select_size, d_select_qty, d_select_pos,
#               d_draw_all, d_draw_one, d_print_margin
# =============================================================================

def diamond_select_color() -> str:
    """ASM: d_select_color — same 1-5 color table as circle."""
    choice = read_int(
        "Choose a color: (1) White  (2) Blue  (3) Red  (4) Yellow  (5) Green\n> ",
        1, 5
    )
    return COLORS[choice]


def diamond_select_size() -> int:
    """ASM: d_select_size — reads msg_d_size, validates 2..30."""
    return read_int("Enter diamond size (2..30): ", 2, 30)


def diamond_select_qty() -> int:
    """ASM: d_select_qty — reads msg_d_qty, validates 1..20."""
    return read_int("How many diamonds? (1..20): ", 1, 20)


def diamond_select_pos() -> int:
    """
    ASM: d_select_pos — reads 1-3, stores into d_pos (byte).
    Margin used in d_print_margin: 1→0, 2→20, 3→40 spaces.
    """
    return read_int(
        "Choose diamond position: (1) Left  (2) Center  (3) Right: ",
        1, 3
    )


def diamond_draw_one(size: int, color: str, pos: int):
    """
    ASM: d_draw_one + d_print_margin + build_line
        Upper half: row r=0..size-1 → spaces=(size-1-r), stars=(2r+1)
        Lower half: row r=size-2..0 → spaces=(size-1-r), stars=(2r+1)
        d_print_margin: pos=1→0 spaces, pos=2→20 spaces, pos=3→40 spaces
    """
    margin = {1: 0, 2: 20, 3: 40}[pos]
    pad = " " * margin

    # Upper half (ASM .upper loop: r14 from 0 to size-1)
    for r in range(size):
        spaces = " " * (size - 1 - r)
        stars  = "*" * (2 * r + 1)
        print(f"{color}{pad}{spaces}{stars}{RESET}")

    # Lower half (ASM .lower loop: r14 from size-2 down to 0)
    for r in range(size - 2, -1, -1):
        spaces = " " * (size - 1 - r)
        stars  = "*" * (2 * r + 1)
        print(f"{color}{pad}{spaces}{stars}{RESET}")


def run_diamond():
    """
    ASM: run_diamond
        call d_select_color / d_select_size / d_select_qty / d_select_pos /
             d_draw_all / print_reset
    """
    color = diamond_select_color()
    size  = diamond_select_size()
    count = diamond_select_qty()
    pos   = diamond_select_pos()

    for _ in range(count):           # ASM: d_draw_all .loop
        diamond_draw_one(size, color, pos)
        print()                      # ASM: print_newline after each diamond

    print_reset()


# =============================================================================
# TRIANGLE
# ASM sections: t_select_count, t_select_color, t_apply_color,
#               t_select_size, t_select_pos, t_draw_all, t_draw_one
# =============================================================================

def triangle_select_count() -> int:
    """ASM: t_select_count — msg_t_count, validates 1..9."""
    return read_int("How many triangles? (1..9): ", 1, 9)


def triangle_select_color() -> int:
    """
    ASM: t_select_color
        Reads single char '1'-'4', stores into t_color (byte).
        Calls t_apply_color which maps to clr_red/green/yellow/blue.
    Returns the integer choice (1-4) so shade variants can be looked up.
    """
    choice = read_int(
        "Choose color: (1) Red  (2) Green  (3) Yellow  (4) Blue: ",
        1, 4
    )
    return choice


def triangle_select_size() -> int:
    """ASM: t_select_size — msg_t_size, validates 2..15."""
    return read_int("Choose triangle size (2..15): ", 2, 15)


def triangle_select_pos() -> int:
    """
    ASM: t_select_pos
        '1'→t_margin=0, '2'→t_margin=15, '3'→t_margin=30
    """
    choice = read_int(
        "Choose position: (1) Left  (2) Middle  (3) Right: ",
        1, 3
    )
    return {1: 0, 2: 15, 3: 30}[choice]


def triangle_draw_one(size: int, color_code: str, margin: int):
    """
    ASM: t_draw_one
        r13 = current row (1..size)
        leading spaces = margin + (size - r13)  ← shape centering
        stars          = 2*r13 - 1
    """
    pad = " " * margin
    for row in range(1, size + 1):
        indent = " " * (size - row)
        stars  = "*" * (2 * row - 1)
        print(f"{color_code}{pad}{indent}{stars}{RESET}")


def run_triangle():
    """
    ASM: run_triangle
        call t_select_count / t_select_color / t_select_size /
             t_select_pos / t_draw_all / print_reset

    Shade randomisation mirrors ASM's RDTSC trick:
        rdtsc → xor eax, edx → shr 16 → and 1 → picks dim or bright variant
    """
    count  = triangle_select_count()
    color_choice = triangle_select_color()
    size   = triangle_select_size()
    margin = triangle_select_pos()

    shades = TRIANGLE_SHADES[color_choice]  # [dim, bright]

    for _ in range(count):                  # ASM: t_draw_all .loop
        shade = random.choice(shades)       # ASM: RDTSC → pick 0 or 1
        triangle_draw_one(size, shade, margin)
        print()                             # ASM: print_newline

    print_reset()


# =============================================================================
# RECTANGLE
# ASM sections: r_select_color, r_select_size, r_draw
# =============================================================================

def rectangle_select_color() -> str:
    """
    ASM: r_select_color — only 3 options (Red/Green/Blue).
    In ASM the mapping is:
        choice=1 → chosen_color=3 (Red,  index into colors_tbl)
        choice=2 → chosen_color=5 (Green)
        choice=3 → chosen_color=2 (Blue)
    """
    choice = read_int(
        "Choose color: (1) Red  (2) Green  (3) Blue: ",
        1, 3
    )
    return {1: COLORS[3], 2: COLORS[5], 3: COLORS[2]}[choice]


def rectangle_select_size() -> tuple[int, int]:
    """
    ASM: r_select_size
        1 → r_rows=5,  r_cols=20
        2 → r_rows=10, r_cols=40
        3 → r_rows=15, r_cols=60
    Returns (rows, cols).
    """
    choice = read_int(
        "Choose size: (1) Small  (2) Medium  (3) Large: ",
        1, 3
    )
    return {1: (5, 20), 2: (10, 40), 3: (15, 60)}[choice]


def rectangle_draw(rows: int, cols: int, color: str):
    """
    ASM: r_draw
        .row_loop: build_line(spaces=0, stars=cols) → write_buf → print_newline
        build_line fills linebuf with `cols` asterisks (no leading spaces).
    """
    row = color + "*" * cols + RESET
    for _ in range(rows):
        print(row)


def run_rectangle():
    """
    ASM: run_rectangle
        call r_select_color / r_select_size / r_draw / print_reset
    """
    color        = rectangle_select_color()
    rows, cols   = rectangle_select_size()
    rectangle_draw(rows, cols, color)
    print_reset()


# =============================================================================
# SQUARE
# ASM sections: s_select_color, s_select_size, s_select_count,
#               s_select_pos, s_draw_all, s_draw_one
# =============================================================================

def square_select_color() -> str:
    """ASM: s_select_color — same 1-5 table as circle/diamond."""
    choice = read_int(
        "Choose color: (1) White  (2) Blue  (3) Red  (4) Yellow  (5) Green: ",
        1, 5
    )
    return COLORS[choice]


def square_select_size() -> int:
    """ASM: s_select_size — validates 2..30."""
    return read_int("Enter square size (2..30): ", 2, 30)


def square_select_count() -> int:
    """ASM: s_select_count — validates 1..9."""
    return read_int("How many squares? (1..9): ", 1, 9)


def square_select_pos() -> str:
    """
    ASM: s_select_pos
        Reads a single char: 'L', 'C', or 'R'.
        In ASM: cmp [inbuf], 'L' / je .ok  etc.
    Returns the character itself (used to compute margin in s_draw_one).
    """
    return read_choice(
        "Choose position: (L) Left  (C) Center  (R) Right: ",
        "LCR"
    )


def square_draw_one(size: int, color: str, pos: str):
    """
    ASM: s_draw_one
        size is halved (shr r12, 1) because px_star is 2 bytes wide ('**').
        margin:
            L → 0
            C → (60 - size*2) // 2
            R → 60 - size*2
        Each row: margin spaces + (size//2) repetitions of '**'
    """
    half = max(1, size // 2)          # ASM: shr r12,1 ; cmp r12,1 ; jge .size_ok
    star_width = half * 2             # visual width of one row

    if pos == 'L':
        margin = 0
    elif pos == 'C':
        margin = max(0, (60 - star_width) // 2)
    else:                             # 'R'
        margin = max(0, 60 - star_width)

    pad = " " * margin
    row = color + pad + "**" * half + RESET
    for _ in range(half):             # ASM: .draw_rows loops r12 times (halved size)
        print(row)


def run_square():
    """
    ASM: run_square
        call s_select_color / s_select_size / s_select_count /
             s_select_pos / s_draw_all / print_reset
    """
    color = square_select_color()
    size  = square_select_size()
    count = square_select_count()
    pos   = square_select_pos()

    for _ in range(count):            # ASM: s_draw_all .loop
        square_draw_one(size, color, pos)
        print()                       # ASM: print_newline

    print_reset()


# =============================================================================
# MAIN MENU  (ASM: _start / main_menu / dispatch labels)
# =============================================================================

MENU = """\
***********************************
   Shape Drawing Program
***********************************
 (1) Draw Circle
 (2) Draw Diamond
 (3) Draw Triangle
 (4) Draw Rectangle
 (5) Draw Square
 (6) Exit
-----------------------------------
Choose: """

# Dispatch table — in ASM this was a chain of CMP/JE instructions:
#   cmp al,'1' / je run_circle
#   cmp al,'2' / je run_diamond  …etc.
DISPATCH = {
    "1": run_circle,
    "2": run_diamond,
    "3": run_triangle,
    "4": run_rectangle,
    "5": run_square,
}


def main():
    """
    ASM: _start / main_menu loop
        Prints menu, reads one char from inbuf, dispatches or prints msg_err.
        '6' → do_exit (SYS_EXIT syscall 60).
        Any other char → msg_err → jmp main_menu.
    Python equivalent: infinite while loop with sys.exit() for option 6.
    """
    while True:
        choice = input(MENU).strip()

        if choice == "6":
            sys.exit(0)                     # ASM: do_exit → mov rax,60 / syscall

        handler = DISPATCH.get(choice)
        if handler:
            handler()
        else:
            print(ERR)                      # ASM: mov rdi,msg_err / call print_cstr


if __name__ == "__main__":
    main()