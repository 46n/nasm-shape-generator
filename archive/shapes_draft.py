
import random
import time


CLR_WHITE = "\033[37m"
CLR_BLUE = "\033[34m"
CLR_RED = "\033[31m"
CLR_YELLOW = "\033[33m"
CLR_GREEN = "\033[32m"
CLR_RESET = "\033[0m"


COLORS_TBL = {
    1: CLR_WHITE,
    2: CLR_BLUE,
    3: CLR_RED,
    4: CLR_YELLOW,
    5: CLR_GREEN,
}

PX_SPACE = "  "
PX_STAR = "**"

MSG_MENU = (
    "================================\n"
    "   Shape Drawing Program\n"
    "================================\n"
    " (1) Draw Circle\n"
    " (2) Draw Diamond\n"
    " (3) Draw Triangle\n"
    " (4) Draw Rectangle\n"
    " (5) Draw Square\n"
    " (6) Exit\n"
    "================================\n"
    "Choose: "
)

MSG_COLOR = "Choose a color: (1) White  (2) Blue  (3) Red  (4) Yellow  (5) Green\n"
MSG_ERR = "Invalid input. Please try again."

MSG_C_SIZE = "Choose circle size: (1) Small  (2) Medium  (3) Large\n"
MSG_C_QTY = "Choose quantity: (1) One  (2) Two  (3) Three\n"

MSG_D_SIZE = "Enter diamond size (2..30): "
MSG_D_QTY = "How many diamonds? (1..20): "
MSG_D_POS = "Choose diamond position: (1) Left  (2) Center  (3) Right: "

MSG_T_COUNT = "How many triangles? (1..9): "
MSG_T_COLOR = "Choose color: (1) Red  (2) Green  (3) Yellow  (4) Blue: "
MSG_T_SIZE = "Choose triangle size (2..15): "
MSG_T_POS = "Choose position: (1) Left  (2) Middle  (3) Right: "

MSG_R_COLOR = "Choose color: (1) Red  (2) Green  (3) Blue: "
MSG_R_SIZE = "Choose size: (1) Small  (2) Medium  (3) Large: "

MSG_S_COLOR = "Choose color: (1) Red  (2) Green  (3) Yellow  (4) Blue  (5) White: "
MSG_S_SIZE = "Enter square size (2..30): "
MSG_S_COUNT = "How many squares? (1..9): "
MSG_S_POS = "Choose position: (L) Left  (C) Center  (R) Right: "


def print_reset() -> None:
    print(CLR_RESET, end="")


def parse_int_in_range(prompt: str, low: int, high: int) -> int:
    while True:
        raw = input(prompt)
        raw = raw.strip()
        if raw.isdigit():
            value = int(raw)
            if low <= value <= high:
                return value
        print(MSG_ERR)


def build_line(spaces: int, stars: int) -> str:
    return (" " * spaces) + ("*" * stars)


def resolve_color(choice: int) -> str:
    return COLORS_TBL[choice]

def c_select_color() -> str:
    while True:
        try:
            value = int(input(MSG_COLOR).strip())
            if 1 <= value <= 5:
                return resolve_color(value)
        except ValueError:
            pass
        print(MSG_ERR)


def c_select_size() -> int:
    value = parse_int_in_range(MSG_C_SIZE, 1, 3)
    if value == 1:
        return 4
    if value == 2:
        return 8
    return 10


def c_select_qty() -> int:
    return parse_int_in_range(MSG_C_QTY, 1, 3)


def c_rand_gap() -> int:
    # same range effect as asm: 0..4
    return min(random.randint(0, 7), 4)


def c_draw_all(color: str, radius: int, count: int, gap: int) -> None:
    r2 = radius * radius
    inner2 = (radius - 1) * (radius - 1)

    for idx in range(count):
        for y in range(-radius, radius + 1):
            print(color, end="")
            for x in range(-radius, radius + 1):
                dist2 = x * x + y * y
                if inner2 <= dist2 <= r2:
                    print(PX_STAR, end="")
                else:
                    print(PX_SPACE, end="")
            print_reset()
            print()

        if idx != count - 1:
            for _ in range(gap):
                print()



def d_select_color() -> str:
    while True:
        try:
            value = int(input(MSG_COLOR).strip())
            if 1 <= value <= 5:
                return resolve_color(value)
        except ValueError:
            pass
        print(MSG_ERR)


def d_select_size() -> int:
    return parse_int_in_range(MSG_D_SIZE, 2, 30)


def d_select_qty() -> int:
    return parse_int_in_range(MSG_D_QTY, 1, 20)


def d_select_pos() -> int:
    return parse_int_in_range(MSG_D_POS, 1, 3)


def d_margin(pos: int) -> str:
    if pos == 1:
        return ""
    if pos == 2:
        return " " * 20
    return " " * 40


def d_draw_one(size: int, color: str, pos: int) -> None:
    margin = d_margin(pos)

    for row in range(size):
        spaces = size - 1 - row
        stars = row * 2 + 1
        line = build_line(spaces, stars)
        print(f"{color}{margin}{line}{CLR_RESET}")

    for row in range(size - 2, -1, -1):
        spaces = size - 1 - row
        stars = row * 2 + 1
        line = build_line(spaces, stars)
        print(f"{color}{margin}{line}{CLR_RESET}")


def d_draw_all(color: str, size: int, count: int, pos: int) -> None:
    for _ in range(count):
        d_draw_one(size, color, pos)
        print()


def t_select_count() -> int:
    return parse_int_in_range(MSG_T_COUNT, 1, 9)


def t_select_color_and_shade() -> str:
    while True:
        raw = input(MSG_T_COLOR).strip()
        if raw in {"1", "2", "3", "4"}:
            shade = random.randint(0, 1)

            if raw == "1":
                return CLR_RED_BRIGHT if shade else CLR_RED_DIM
            if raw == "2":
                return CLR_GRN_BRIGHT if shade else CLR_GRN_DIM
            if raw == "3":
                return CLR_YEL_BRIGHT if shade else CLR_YEL_DIM
            return CLR_BLU_BRIGHT if shade else CLR_BLU_DIM


        print(MSG_ERR)


def t_select_size() -> int:
    return parse_int_in_range(MSG_T_SIZE, 2, 15)


def t_select_pos() -> int:
    while True:
        raw = input(MSG_T_POS).strip()
        if raw == "1":
            return 0
        if raw == "2":
            return 15
        if raw == "3":
            return 30
        print(MSG_ERR)
def t_draw_one(size: int, color: str, margin: int) -> None:
    for row in range(1, size + 1):
        align = size - row
        stars = row * 2 - 1
        print(f"{color}{' ' * margin}{' ' * align}{'*' * stars}{CLR_RESET}")


def t_draw_all(count: int, color: str, size: int, margin: int) -> None:
    for _ in range(count):
        t_draw_one(size, color, margin)
        print()



def r_select_color() -> str:
    while True:
        raw = input(MSG_R_COLOR).strip()
        if raw == "1":
            return CLR_RED
        if raw == "2":
            return CLR_GREEN
        if raw == "3":
            return CLR_BLUE
        print(MSG_ERR)


def r_select_size() -> tuple[int, int]:
    value = parse_int_in_range(MSG_R_SIZE, 1, 3)
    if value == 1:
        return 5, 20
    if value == 2:
        return 10, 40
    return 15, 60


def r_draw(color: str, rows: int, cols: int) -> None:
    for i in range(rows):
        print(f"{color}{'*' * cols}{CLR_RESET}")


def s_select_color() -> str:
    while True:
        raw = input(MSG_S_COLOR).strip()
        if raw == "1":
            return CLR_RED
        if raw == "2":
            return CLR_GREEN
        if raw == "3":
            return CLR_YELLOW
        if raw == "4":
            return CLR_BLUE
        if raw == "5":
            return CLR_WHITE
        print(MSG_ERR)


def s_select_size() -> int:
    return parse_int_in_range(MSG_S_SIZE, 2, 30)


def s_select_count() -> int:
    return parse_int_in_range(MSG_S_COUNT, 1, 9)


def s_select_pos() -> str:
    while True:
        raw = input(MSG_S_POS).strip()
        if raw.lower() == "l":
            return "L"
        if raw.lower() == "c":
            return "C"
        if raw.lower() == "r":
            return "R"
        print(MSG_ERR)


def s_alignment(size: int, pos: str) -> int:
    width = (size * 2) - 10
    if pos == "L":
        return 0
    if pos == "C":
        return max((60 - width) // 2, 0)
    return max(60 - width, 0)


def s_draw_one(color: str, size: int, pos: str) -> None:
    width = max(1, (size * 2) - 10)   # prevent negative/zero
    align = s_alignment(size, pos)

    row_text = (" " * align) + ("*" * width)

    height = size // 2

    for _ in range(height):
        print(f"{color}{row_text}{CLR_RESET}")


def s_draw_all(color: str, size: int, count: int, pos: str) -> None:
    for _ in range(count):
        s_draw_one(color, size, pos)
        print()



def main() -> None:
    random.seed(time.time_ns())

    while True:
        choice = input(MSG_MENU).strip()

        if choice == "1":
            color = c_select_color()
            radius = c_select_size()
            count = c_select_qty()
            gap = c_rand_gap()
            c_draw_all(color, radius, count, gap)
            print_reset()

        elif choice == "2":
            color = d_select_color()
            size = d_select_size()
            count = d_select_qty()
            pos = d_select_pos()
            d_draw_all(color, size, count, pos)
            print_reset()

        elif choice == "3":
            count = t_select_count()
            color = t_select_color_and_shade()
            size = t_select_size()
            margin = t_select_pos()
            t_draw_all(count, color, size, margin)
            print_reset()

        elif choice == "4":
            color = r_select_color()
            rows, cols = r_select_size()
            r_draw(color, rows, cols)
            print_reset()

        elif choice == "5":
            color = s_select_color()
            size = s_select_size()
            count = s_select_count()
            pos = s_select_pos()
            s_draw_all(color, size, count, pos)
            print_reset()

        elif choice == "6":
            print_reset()
            break

        else:
            print(MSG_ERR)


if __name__ == "__main__":
    main()