# Guess the Number — 8086 Assembly

A console-based number guessing game developed as a Computer Organization and Assembly Language (COAL) semester project at Air University Islamabad.

## Features

- Three difficulty levels: Easy (1–50), Medium (1–100), Hard (1–500)
- Timer-based pseudo-random secret number generation
- Too High and Too Low hints
- Numeric input and range validation
- Attempt counting and score management
- Play again, return to main menu, or exit

## How to run

1. Open `GuessTheNumber_LabStyle.asm` in EMU8086.
2. Compile and emulate the program.
3. Run the program, choose Start Game, select a difficulty, and enter guesses.

The program uses MASM-style syntax and the small memory model for 8086 DOS executables.

## How scoring works

The score starts at 100. Every valid incorrect guess deducts 10 points, with a minimum score of zero. Invalid inputs do not count toward attempts or affect the score. A correct guess counts as an attempt without reducing the score.

## Screenshots

### Main menu
![Main menu](screenshots/main-menu.webp)

### Difficulty selection
![Difficulty selection](screenshots/difficulty-selection.webp)

### High and low hints
![High and low hints](screenshots/too-high.webp)

### Input validation
![Invalid input](screenshots/invalid-input.webp)

### Winning screen
![Winning screen](screenshots/winning-screen.webp)

## COAL concepts

- 8086 registers and memory addressing
- Comparison instructions, CPU flags, conditional and unconditional jumps
- Arithmetic, loops, and ASCII conversion
- BIOS interrupt (INT 1Ah) and DOS interrupt (INT 21h)
- Macros, procedures and stack operations

## Team contributions

| Member | Module |
| --- | --- |
| Muhammad Nouman Ashraf | Game logic, timer-based number generation, game loop and comparisons |
| Abdul Kareem Shahid | Input validation, ASCII conversion, attempts, hints and scoring |
| Muhammad Kamran Saleem | Menus, output display, replay and integration |
