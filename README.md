# NASM Shape Generator

This repository packages the main deliverables for an Integrated Computer Systems group assignment on algorithmic shape generation.

## Assignment Context

The assignment required:

- a NASM assembly shape-generation program
- a comparable high-level implementation
- analysis of hardware interaction, randomness, and system behavior
- organized submission files, not screenshots of code

The brief specifically requires algorithmic shape generation using loops, parameters, and logic-based rules. Hard-coded ASCII art is not allowed.

## Included Files

- `src/assembly/shapes.asm`
  Main NASM assembly implementation copied from the submitted `shapes.asm.txt` source.
- `src/python/shapes.py`
  Primary Python counterpart for the high-level comparison section.
- `docs/Assignment_Question.pdf`
  Original assignment question.
- `docs/Group10_Report.pdf`
  Final group report PDF found in the assignment folder.
- `prototypes/`
  Supporting Python GUI prototype files kept for project context.
- `archive/shapes_draft.py`
  Earlier Python draft kept as reference, separate from the main implementation.

## Project Structure

```text
nasm-shape-generator
|-- README.md
|-- .gitignore
|-- archive
|   `-- shapes_draft.py
|-- docs
|   |-- assignment-brief.md
|   |-- Assignment_Question.pdf
|   `-- Group10_Report.pdf
|-- prototypes
|   |-- ICS26.ico
|   |-- icsCircle.py
|   `-- icsCircle.spec
|-- screenshots
|   `-- README.md
`-- src
    |-- assembly
    |   `-- shapes.asm
    `-- python
        `-- shapes.py
```

## How to Run

### NASM Assembly Version

This assembly source uses Linux x86-64 system calls such as `SYS_READ`, `SYS_WRITE`, and `SYS_EXIT`, so it is intended for a Linux environment rather than native Windows execution.

Typical build flow:

```bash
nasm -f elf64 src/assembly/shapes.asm -o shapes.o
ld shapes.o -o shapes
./shapes
```

### Python Version

Run the main Python comparison version with:

```bash
python src/python/shapes.py
```

## Notes

- No screenshot image files were found in the current project materials, so the repository includes a screenshot placeholder instead of fabricated images.
- The repository is intentionally scoped to assignment-relevant deliverables and excludes unrelated study materials, build artifacts, and meeting recordings.

