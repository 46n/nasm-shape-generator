# ICS Assignment Brief Summary

## Module Context

This project was produced for the Integrated Computer Systems group assignment. The coursework focuses on low-level program design, algorithmic thinking, and understanding how software interacts with the operating system when fewer abstractions are available than in high-level languages.

## Core Requirement

Students were required to develop a shape-generation system in NASM assembly language. Each group member was expected to contribute a unique shape implementation, and the final deliverable had to combine those contributions into one integrated menu-driven program.

## Section A Expectations

- Generate shapes algorithmically using loops, parameters, counters, and logic-based rendering rules.
- Avoid hardcoded ASCII art or fixed prewritten shape outputs.
- Use registers and memory carefully within an assembly-language workflow.
- Include input validation and appropriate handling for invalid entries.
- Explain the shape-generation algorithm, Linux syscall usage, and validation strategy in the written report.

## Section B Expectations

- Build a comparable implementation in a high-level programming language such as Python, Java, C, or C++.
- Compare the low-level and high-level versions in terms of language characteristics, abstraction level, development efficiency, and suitability for the task.
- Discuss how random input, random placement, unpredictable runtime behavior, branch prediction, and cache behavior may affect execution or output.
- Propose how AI or machine learning concepts could support shape generation, optimization, prediction, or adaptation to changing input conditions.

## Submission Requirements

- Formal report
- Video demonstration
- Actual source files, including the assembly source and the high-level comparison implementation

## Repository Mapping

This repository preserves the main coursework artifacts in a portfolio-ready structure:

- `src/assembly/shapes.asm`
  Main NASM x86-64 Assembly implementation using Linux system calls.
- `src/python/shapes.py`
  Python comparison/reference implementation for the high-level section.
- `docs/Group10_Report.pdf`
  Final group report artifact.
- `docs/Assignment_Question.pdf`
  Original assignment question document.
- `prototypes/`
  Supporting prototype files retained for development context.
- `archive/shapes_draft.py`
  Earlier Python draft stored separately from the main comparison version.

## Academic Interpretation

The assignment is valuable because it forces the implementation of visible program logic without relying on high-level conveniences. Rendering shapes dynamically in assembly requires explicit work with control flow, memory allocation, terminal output, and repeated calculation. This makes the project a suitable demonstration of both algorithmic reasoning and low-level systems programming practice.
