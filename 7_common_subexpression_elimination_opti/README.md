# Assignment 7: Common Sub-expression Elimination (CSE) Optimizer

## Overview
This program implements **Common Sub-expression Elimination (CSE)**, a compiler optimization technique that identifies and eliminates redundant computations in code.

## Concept

### What is Common Sub-expression Elimination?
CSE is a code optimization technique that:
1. Identifies expressions that are computed multiple times with the same operands
2. Computes the expression once and stores the result
3. Replaces subsequent occurrences with the stored result

### Why is CSE Important?
- **Reduces computation time**: Avoids redundant calculations
- **Improves performance**: Fewer operations mean faster execution
- **Common in compilers**: Used in most optimizing compilers (GCC, LLVM, etc.)

### Example
```
Before CSE:
t1 = a + b
t2 = t1 * c
t3 = a + b      ← Same as t1!
t4 = t3 - d

After CSE:
t1 = a + b
t2 = t1 * c
t3 = t1         ← Reuse t1 instead of recomputing
t4 = t3 - d
```

## Files

| File | Description |
|------|-------------|
| `cse.l` | Flex lexer - tokenizes quadruples |
| `cse.y` | Bison parser - parses and optimizes |
| `build.bat` | Windows build script (uses win_flex/win_bison) |
| `Makefile` | Alternative build configuration |
| `input.txt` | Sample input with quadruples |
| `lex.yy.c` | Generated lexer |
| `cse.tab.c` | Generated parser |
| `cse.tab.h` | Generated token definitions |
| `cse.exe` | Compiled optimizer |

## Input Format

Quadruples are entered in the format:
```
(operator, arg1, arg2, result)
```

### Supported Operations
| Format | Meaning |
|--------|---------|
| `(+, a, b, t1)` | t1 = a + b |
| `(-, a, b, t1)` | t1 = a - b |
| `(*, a, b, t1)` | t1 = a * b |
| `(/, a, b, t1)` | t1 = a / b |
| `(=, a, , t1)` | t1 = a (assignment) |

## How to Execute

### Prerequisites
- **win_flex** and **win_bison** - Install via: `winget install WinFlexBison.win_flex_bison`
- **GCC** (MinGW or similar)

### Step-by-Step Execution

#### Option 1: Using Build Script
```powershell
cd "c:\Compiler Design\Lex\7_common_subexpression_elimination_opti"
.\build.bat
```

#### Option 2: Manual Commands
```powershell
# Step 1: Navigate to the folder
cd "c:\Compiler Design\Lex\7_common_subexpression_elimination_opti"

# Step 2: Generate parser from Bison file
win_bison -d cse.y

# Step 3: Generate lexer from Flex file
win_flex cse.l

# Step 4: Compile
gcc -o cse.exe lex.yy.c cse.tab.c -w

# Step 5: Run with input file
.\cse.exe input.txt
```

### Running the Optimizer
```powershell
# With input file
.\cse.exe input.txt

# Interactive mode
.\cse.exe
# Then enter quadruples manually, press Ctrl+Z to process
```

## Sample Input (input.txt)

```
(+, a, b, t1)
(*, t1, c, t2)
(+, a, b, t3)
(-, t3, d, t4)

(*, x, y, t1)
(+, t1, z, t2)
(*, x, y, t3)
(/, t3, w, t4)

(+, p, q, t1)
(*, t1, r, t2)
(+, p, q, t3)
(+, t3, s, t4)
(*, t1, r, t5)
```

## Expected Output

```
Common Sub-expression Elimination Optimizer
===========================================
Enter quadruples in format: (op, arg1, arg2, result)
Example: (+, a, b, t1)

--- Input Quadruples ---
0: (+, a, b, t1)
1: (*, t1, c, t2)
2: (+, a, b, t3)
3: (-, t3, d, t4)

Common subexpression detected at quadruple 2:
  Expression: a + b
  Previously computed at quadruple 0 as t1
  Replacing t3 with t1

--- Optimized Quadruples (After CSE) ---
0: (+, a, b, t1)
1: (*, t1, c, t2)
2: (=, t1, , t3)
3: (-, t3, d, t4)
```

## Algorithm

### CSE Detection Algorithm
```
1. Initialize empty expression table
2. For each quadruple Q:
   a. If Q is a binary operation (op, arg1, arg2, result):
      - Search expression table for (op, arg1, arg2)
      - If found:
        * Mark Q as common subexpression
        * Replace Q with assignment from previous result
      - If not found:
        * Add (op, arg1, arg2, result) to expression table
   b. If Q is an assignment:
      - Track the value for propagation (optional)
3. Output optimized quadruples
```

### Data Structures
- **Quadruple Array**: Stores all input quadruples
- **Expression Table**: Maps (op, arg1, arg2) → (temp_var, quad_index)

## Implementation Details

### Lexer Tokens (cse.l)
| Token | Pattern |
|-------|---------|
| IDENTIFIER | `[a-zA-Z_][a-zA-Z0-9_]*` |
| NUMBER | `[0-9]+` |
| PLUS, MINUS, etc. | Operator characters |
| LPAREN, RPAREN | `(`, `)` |
| COMMA | `,` |
| NEWLINE | `\n` |

### Parser Structure (cse.y)
- Parses quadruple format
- Builds internal representation
- Detects common subexpressions
- Outputs optimized code

## Optimization Cases

### Case 1: Simple CSE
```
Input:                      Output:
(+, a, b, t1)              (+, a, b, t1)
(+, a, b, t2)              (=, t1, , t2)  ← Replaced!
```

### Case 2: CSE with Intervening Operations
```
Input:                      Output:
(+, a, b, t1)              (+, a, b, t1)
(*, t1, c, t2)             (*, t1, c, t2)
(+, a, b, t3)              (=, t1, , t3)  ← Still detected!
```

### Case 3: Multiple CSEs
```
Input:                      Output:
(+, p, q, t1)              (+, p, q, t1)
(*, t1, r, t2)             (*, t1, r, t2)
(+, p, q, t3)              (=, t1, , t3)  ← CSE 1
(*, t1, r, t5)             (=, t2, , t5)  ← CSE 2
```

## Limitations
- Does not handle algebraic equivalences (a+b ≠ b+a in this implementation)
- No dead code elimination
- Assumes operands don't change between uses

## Educational Value
This assignment demonstrates:
1. Compiler optimization techniques
2. Three-address code (quadruple) representation
3. Hash-based expression matching
4. The importance of code optimization in compilers

## Author
Compiler Design Course Assignment
