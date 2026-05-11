import tkinter as tk
import turtle

# -------------------- Setup Tkinter Window --------------------
root = tk.Tk()
root.title("Circle Drawer - Inputs Inside GUI")

# Layout frames
controls = tk.Frame(root, padx=10, pady=10)
controls.pack(side=tk.LEFT, fill=tk.Y)

canvas = tk.Canvas(root, width=900, height=650, highlightthickness=0)
canvas.pack(side=tk.RIGHT, fill=tk.BOTH, expand=True)

# Turtle screen inside Tk canvas
screen = turtle.TurtleScreen(canvas)

pen = turtle.RawTurtle(screen)
pen.hideturtle()
pen.speed(0)
pen.width(2)

screen.tracer(0, 0)

# -------------------- Theme State --------------------
THEMES = {
    "light": {
        "ui_bg": "#f3f3f3",
        "ui_fg": "#111111",
        "canvas_bg": "white",
        "axis": "#555555",
        "status": "#1f5fff",
        "outline": "black",
        "button_bg": "#ffffff",
    },
    "dark": {
        "ui_bg": "#1e1e1e",
        "ui_fg": "#eeeeee",
        "canvas_bg": "#101215",
        "axis": "#aaaaaa",
        "status": "#6aa9ff",
        "outline": "#e6e6e6",
        "button_bg": "#2a2a2a",
    },
}

current_theme = "light"
axis_turtle = None  # will hold the axis turtle so we can clear/redraw


# -------------------- Drawing Helpers --------------------
def draw_circle_at(x, y, radius, color):
    outline = THEMES[current_theme]["outline"]
    pen.penup()
    pen.goto(x, y - radius)
    pen.pendown()

    pen.color(outline, color)
    pen.begin_fill()
    pen.circle(radius)
    pen.end_fill()


def draw_many(x, y, radius, color, qty):
    spacing = radius * 2 + 10
    for i in range(qty):
        draw_circle_at(x + i * spacing, y, radius, color)
    screen.update()


def read_inputs():
    x = float(x_entry.get())
    y = float(y_entry.get())
    radius = int(radius_entry.get())
    qty = int(quantity_entry.get())
    color = color_entry.get().strip()

    if radius <= 0 or qty <= 0:
        raise ValueError

    return x, y, radius, color, qty


# -------------------- Axes --------------------
def draw_axes(step=50):
    global axis_turtle

    # Create axis turtle once, then reuse it
    if axis_turtle is None:
        axis_turtle = turtle.RawTurtle(screen)
        axis_turtle.hideturtle()
        axis_turtle.speed(0)
        axis_turtle.width(1)

    axis_turtle.clear()
    axis_turtle.color(THEMES[current_theme]["axis"])

    root.update_idletasks()
    w = canvas.winfo_width() // 2
    h = canvas.winfo_height() // 2

    # If canvas isn't ready yet, try again shortly
    if w < 50 or h < 50:
        root.after(100, lambda: draw_axes(step))
        return

    a = axis_turtle

    # Main axes
    a.penup()
    a.goto(-w, 0)
    a.pendown()
    a.goto(w, 0)

    a.penup()
    a.goto(0, -h)
    a.pendown()
    a.goto(0, h)

    a.penup()

    # Clean multiples
    start_x = -(w // step) * step
    end_x = (w // step) * step
    start_y = -(h // step) * step
    end_y = (h // step) * step

    # X ticks + labels
    for x in range(start_x, end_x + step, step):
        a.goto(x, -6)
        a.pendown()
        a.goto(x, 6)
        a.penup()
        if x != 0:
            a.goto(x, -22)
            a.write(str(x), align="center", font=("Arial", 9, "normal"))

    # Y ticks + labels
    for y in range(start_y, end_y + step, step):
        a.goto(-6, y)
        a.pendown()
        a.goto(6, y)
        a.penup()
        if y != 0:
            a.goto(12, y - 6)
            a.write(str(y), font=("Arial", 9, "normal"))

    # Origin label
    a.goto(8, -18)
    a.write("0", font=("Arial", 9, "bold"))

    screen.update()


# -------------------- UI Actions --------------------
def draw_using_xy_inputs():
    try:
        x, y, radius, color, qty = read_inputs()
        draw_many(x, y, radius, color, qty)
        status_label.config(text=f"Drew {qty} circle(s) using X/Y ✅", fg="green")
    except ValueError:
        status_label.config(text="X/Y must be numbers. Radius/Qty must be > 0 ❌", fg="red")
    except turtle.TurtleGraphicsError:
        status_label.config(text="Invalid color name ❌ (try: red, blue, yellow...)", fg="red")


def clear_canvas():
    pen.clear()
    screen.update()
    status_label.config(text="Cleared circles 🧽 (axes stay)", fg=THEMES[current_theme]["status"])


use_mouse = tk.BooleanVar(value=True)

def on_click(x, y):
    if not use_mouse.get():
        status_label.config(text="Mouse mode is OFF (enable it ✅)", fg="orange")
        return

    try:
        radius = int(radius_entry.get())
        qty = int(quantity_entry.get())
        color = color_entry.get().strip()

        if radius <= 0 or qty <= 0:
            status_label.config(text="Radius/Qty must be > 0 ❌", fg="red")
            return

        draw_many(x, y, radius, color, qty)
        status_label.config(text=f"Drew {qty} circle(s) at click ✅", fg="green")

    except ValueError:
        status_label.config(text="Radius/Qty must be integers > 0 ❌", fg="red")
    except turtle.TurtleGraphicsError:
        status_label.config(text="Invalid color name ❌ (try: red, blue, yellow...)", fg="red")


screen.onclick(on_click)


def apply_theme():
    theme = THEMES[current_theme]

    # Root + control panel colors
    root.configure(bg=theme["ui_bg"])
    controls.configure(bg=theme["ui_bg"])

    # Update all widgets in controls
    for w in controls.winfo_children():
        cls = w.winfo_class()

        if cls in ("Label", "Checkbutton"):
            w.configure(bg=theme["ui_bg"], fg=theme["ui_fg"])
        elif cls == "Entry":
            w.configure(bg=theme["button_bg"], fg=theme["ui_fg"], insertbackground=theme["ui_fg"])
        elif cls == "Button":
            w.configure(bg=theme["button_bg"], fg=theme["ui_fg"], activebackground=theme["ui_bg"])

    # Canvas / turtle background
    screen.bgcolor(theme["canvas_bg"])

    # Re-draw axes to match the theme
    draw_axes()


def toggle_theme():
    global current_theme
    current_theme = "dark" if current_theme == "light" else "light"
    theme_btn.config(text=f"Theme: {current_theme.title()}")
    apply_theme()


# -------------------- UI Widgets --------------------
tk.Label(controls, text="X position:").pack(anchor="w")
x_entry = tk.Entry(controls)
x_entry.insert(0, "0")
x_entry.pack(fill="x", pady=4)

tk.Label(controls, text="Y position:").pack(anchor="w")
y_entry = tk.Entry(controls)
y_entry.insert(0, "0")
y_entry.pack(fill="x", pady=4)

tk.Label(controls, text="Radius:").pack(anchor="w")
radius_entry = tk.Entry(controls)
radius_entry.insert(0, "50")
radius_entry.pack(fill="x", pady=4)

tk.Label(controls, text="Fill Color:").pack(anchor="w")
color_entry = tk.Entry(controls)
color_entry.insert(0, "yellow")
color_entry.pack(fill="x", pady=4)

tk.Label(controls, text="Quantity:").pack(anchor="w")
quantity_entry = tk.Entry(controls)
quantity_entry.insert(0, "1")
quantity_entry.pack(fill="x", pady=4)

tk.Checkbutton(controls, text="Use Mouse Click for Location", variable=use_mouse).pack(anchor="w", pady=8)

tk.Button(controls, text="Draw using X/Y inputs", command=draw_using_xy_inputs).pack(fill="x", pady=6)
tk.Button(controls, text="Clear", command=clear_canvas).pack(fill="x", pady=6)

theme_btn = tk.Button(controls, text="Theme: Light", command=toggle_theme)
theme_btn.pack(fill="x", pady=10)

status_label = tk.Label(
    controls,
    text="✅ Tip: Mouse mode ON → click canvas. Or enter X/Y and press the button.",
    fg=THEMES[current_theme]["status"],
    wraplength=220
)
status_label.pack(pady=10)

# -------------------- Start GUI --------------------
apply_theme()          # set initial theme
root.after(200, draw_axes)  # ensure axes show after layout
root.mainloop()
