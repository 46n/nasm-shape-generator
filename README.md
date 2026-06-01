<div align="center">

# ICS Shape Drawing Program

![NASM](https://img.shields.io/badge/NASM-x86--64%20Assembly-4B5563)
![Linux](https://img.shields.io/badge/Linux-System%20Calls-FCC624?logo=linux&logoColor=black)
![Python](https://img.shields.io/badge/Includes-Python%20Comparison-3776AB?logo=python&logoColor=white)

**Integrated Computer Systems (ICS) Group Assignment**  
**Asia Pacific University of Technology and Innovation (APU)**

</div>

---

This repository presents a low-level systems programming coursework project developed for the Integrated Computer Systems module. The core implementation is written in NASM x86-64 Assembly and interacts with the operating system through Linux system calls rather than high-level runtime libraries. The program demonstrates algorithmic ASCII shape generation, menu-driven terminal interaction, parameter-based rendering, and terminal formatting using ANSI escape codes. To support comparison between low-level and high-level approaches, the repository also includes a Python reference implementation that mirrors the same overall assignment concept.

---

## Project Summary

This project is a university coursework portfolio version of an Integrated Computer Systems assignment centered on low-level shape generation in NASM x86-64 Assembly. The system allows users to draw Circle, Diamond, Triangle, Rectangle, and Square outputs dynamically in the terminal through a menu-driven workflow, with each shape rendered through algorithmic logic rather than hardcoded ASCII patterns.

From a technical perspective, the project helped develop practical skills in Linux syscall usage, memory section organization, register-based control flow, loop construction, branching, reusable procedure design, input validation, and terminal formatting with ANSI color codes. It also reinforced the difference between programming close to the hardware and working in a higher-level language where input handling, string processing, and control abstractions are built in.

The coursework also included a Python comparison implementation so the same assignment idea could be examined from both low-level and high-level perspectives. This made it possible to compare direct syscall-based assembly programming with a more concise Python approach that uses standard language features such as `input()`, `print()`, and higher-level control structures to achieve similar visible results with less implementation overhead.

The group project combined multiple shape-generation components into one integrated assembly program. The Circle component, together with the other shape modules, demonstrates parameter selection, algorithmic terminal rendering, and coordinated low-level implementation across the team.

---

## Project Overview

This assignment was designed to strengthen practical understanding of how software behaves at a lower systems level, particularly when user input, memory layout, control flow, and output formatting must be managed directly. Shape generation was an appropriate problem for this purpose because it requires visible algorithmic logic: each rendered result depends on user-provided parameters, repeated iteration, branching decisions, spacing calculations, and procedural decomposition.

The educational value of the project lies in the need to work with concepts that are foundational in assembly language development, including Linux syscalls, memory sections, loops, branching, labels, and reusable procedures. Unlike high-level languages, where input, output, string formatting, and flow control are heavily abstracted, assembly programming requires explicit handling of register usage, memory access, control transfer, and system interaction. This creates a more direct connection between program logic and machine-level execution.

The assignment specifically required algorithmic shape generation instead of hardcoded ASCII art. For that reason, the program computes shape dimensions dynamically rather than printing fixed prewritten patterns. Users can generate Circle, Diamond, Triangle, Rectangle, and Square shapes through parameter-driven input, allowing each output to change according to the selected size, quantity, positioning, and color options supported by the implementation.

---

## Assignment Objectives

- Implement a menu-driven system in assembly language.
- Practice Linux x86-64 syscall programming.
- Use loops, labels, procedures, and branching logic.
- Generate shapes algorithmically.
- Implement reusable helper procedures.
- Handle terminal formatting and ANSI colors.
- Compare low-level and high-level implementations.

---

## Technologies Used

- NASM x86-64 Assembly
- Linux System Calls
- Python 3
- ANSI Escape Codes
- Terminal-Based User Interface
- Git & GitHub

---

## NASM and Python Comparison

The NASM implementation emphasizes low-level execution control. Input and output must be handled explicitly through Linux system calls, memory must be planned through `.data` and `.bss` sections, and rendering behavior depends on carefully managed loops, labels, registers, and procedure calls. This makes the assembly version more detailed and more demanding, but also more educational from a systems perspective.

The Python version serves as a reference implementation for the same assignment theme. It expresses equivalent shape-generation behavior with far less code by relying on built-in string handling, standard input/output functions, and more readable flow-control constructs. Comparing the two versions highlights the tradeoff between low-level control and development efficiency, which was one of the key learning goals of the assignment.

---

## Program Features

### Shape Generation

- Circle generation using radius-based iterative rendering.
- Diamond generation using calculated spacing and mirrored expansion/contraction.
- Triangle generation using incremental row growth and configurable placement.
- Rectangle generation using user-defined row and column dimensions.
- Square generation using equal side-length rendering with repeat support.

### User Interaction

- Menu navigation for selecting available shape operations.
- Input validation for numeric and character-based menu choices.
- Dynamic parameter input for size, count, dimension, and placement values.
- Shape quantity selection for shapes that support repeated output.
- Positioning support for left, middle/center, and right-aligned rendering where implemented.
- Terminal color selection using ANSI escape code output.

### Technical Features

- Shared helper procedures for printing, reading input, parsing values, and color handling.
- ASCII rendering based on loops and spacing logic rather than fixed art blocks.
- Dynamic loops and branching to calculate each row of output.
- Linux syscall handling for direct terminal I/O and process termination.
- Structured modular procedures for menu dispatch and per-shape workflows.

---

## System Architecture

The assembly implementation is organized around the standard NASM section model so that code, initialized values, and runtime buffers remain clearly separated.

The `.data` section stores initialized constants such as menu messages, prompts, error text, newline values, shape drawing characters, and ANSI color escape sequences. This section acts as the program's read-only style and prompt layer, allowing the rendering procedures to reuse common strings without rebuilding them at runtime.

The `.bss` section reserves memory for runtime state, including input buffers, parsed values, counters, dimensions, quantity selections, and temporary storage used during shape rendering. This separation is important in assembly because variables that do not need initial values can be allocated efficiently and filled during execution.

The `.text` section contains the executable logic of the program. It includes the entry point, menu loop, helper procedures, shape-specific selection procedures, and rendering procedures. Labels and branch instructions control the movement between workflow stages, while calls to shared routines reduce repetition across the different shape handlers.

Shared procedures are used to keep the implementation more maintainable. Instead of duplicating the same low-level output or parsing logic for every shape, the program centralizes repeated tasks such as printing strings, reading terminal input, parsing simple numeric values, resetting terminal formatting, and resolving selected colors.

The menu dispatch mechanism is built around a main loop that prints the menu, reads the user's choice, and branches to the corresponding shape routine. Invalid input returns control to the menu rather than terminating the program immediately, which supports a more complete terminal-based user experience.

The shape rendering workflow follows a consistent structure: prompt for required parameters, validate the input range, resolve formatting options such as color or position, execute the drawing logic through loops and conditional branches, print the generated output, and return to the main menu for the next operation.

---

## Project Structure

```text
ics-shape-drawing-program
|-- README.md
|-- .gitignore
|-- docs
|-- screenshots
`-- src
```

- `README.md` contains the portfolio-style project overview, assignment context, and usage notes.
- `.gitignore` excludes Python caches, build outputs, executables, object files, editor files, and temporary artifacts.
- `docs` contains supporting academic documentation such as the assignment brief summary and the project report PDF.
- `screenshots` contains genuine exported screenshots from the project outputs used in the portfolio documentation.
- `src` contains the main source implementations for both the NASM assembly version and the Python comparison version.

The current source layout inside `src` is:

```text
src
|-- assembly
|   |-- shapes.asm
|   |-- shapes.o
|   `-- shapes
`-- python
    `-- shapes.py
```

---

## How to Build and Run

### NASM Assembly Version

The assembly implementation targets Linux x86-64 system calls such as `SYS_READ`, `SYS_WRITE`, and `SYS_EXIT`. For that reason, it should be assembled and executed in a Linux environment such as a native Linux installation, virtual machine, or Windows Subsystem for Linux (WSL).

In this repository, the main NASM source file is stored at `src/assembly/shapes.asm`. Build and run it with:

```bash
nasm -f elf64 src/assembly/shapes.asm -o shapes.o
ld shapes.o -o shapes
./shapes
```

If the file is later relocated to `src/shapes.asm`, the build command would follow the shorter path variant shown in some coursework examples.

### Python Comparison Version

The Python implementation is included as a reference for comparing low-level and high-level solutions to the same assignment problem. Run it with:

```bash
python src/python/shapes.py
```

---

## Screenshots

The following screenshots are actual captures from the project outputs currently included in this repository.

### Circle

![Circle Output](screenshots/circle-output.png)

### Diamond

![Diamond Output](screenshots/diamond-output.png)

### Triangle

![Triangle Output](screenshots/triangle-output.png)

### Rectangle

![Rectangle Output](screenshots/rectangle-output.png)

### Square

![Square Output](screenshots/square-output.png)

---

## Documentation Mapping

- `src/assembly/shapes.asm` is the main NASM submission source.
- `src/python/shapes.py` is the primary Python counterpart for the high-level comparison section.
- `docs/assignment-brief.md` summarizes the official assignment expectations and how the repository maps to them.
- `docs/Project Report.pdf` is the current project report artifact preserved in PDF form.
- `screenshots/` contains the captured outputs used in the README gallery.

---

## Academic Notes

This repository is intentionally focused on assignment-relevant deliverables rather than on general repository packaging alone. It preserves the technical context of the coursework, including the low-level NASM implementation, the high-level Python comparison version, the original brief, and the final report. No screenshot images have been fabricated; only real project files currently present in the assignment materials are documented here.
