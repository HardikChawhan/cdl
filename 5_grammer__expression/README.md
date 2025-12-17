# Assignment 5: Expression Grammar Parser (Calculator)

## Overview
This is an arithmetic expression parser and evaluator implemented using **Flex** and **Bison**. It parses mathematical expressions following a formal grammar and evaluates them according to proper operator precedence rules.

## Concept

### What is an Expression Grammar?
An expression grammar defines the syntax rules for mathematical expressions. This implementation uses a context-free grammar (CFG) to parse arithmetic expressions.

### Grammar Definition
```
program → program expr '\n' | ε
expr    → NUMBER
        | expr '+' expr
        | expr '-' expr
        | expr '*' expr
        | expr '/' expr
        | '-' expr          (unary minus)
        | '(' expr ')'
```

### Operator Precedence and Associativity
| Precedence | Operators | Associativity |
|------------|-----------|---------------|
| Highest | `( )` | N/A |
| High | `-` (unary) | Right |
| Medium | `*`, `/` | Left |
| Low | `+`, `-` | Left |

This means:
- `3 + 4 * 2` evaluates as `3 + (4 * 2) = 11` (not `(3 + 4) * 2 = 14`)
- `10 - 3 - 2` evaluates as `(10 - 3) - 2 = 5` (left associative)
- `-5 * 3` evaluates as `(-5) * 3 = -15` (unary minus has high precedence)

## Files

| File | Description |
|------|-------------|
| `cal.l` | Flex lexer - tokenizes input |
| `cal.y` | Bison parser - defines grammar and evaluation |
| `build.bat` | Windows batch script to compile |
| `lex.yy.c` | Generated lexer (created after running Flex) |
| `cal.tab.c` | Generated parser (created after running Bison) |
| `cal.tab.h` | Generated header with token definitions |
| `calculator.exe` | Compiled executable |

## How Flex and Bison Work Together

```
Input: "3 + 4 * 2"
         │
         ▼
┌─────────────────┐
│   Flex Lexer    │  Tokenizes input
│    (cal.l)      │
└────────┬────────┘
         │ Tokens: NUMBER(3), '+', NUMBER(4), '*', NUMBER(2)
         ▼
┌─────────────────┐
│  Bison Parser   │  Parses according to grammar
│    (cal.y)      │  Evaluates expressions
└────────┬────────┘
         │
         ▼
    Result: 11
```

## How to Execute

### Prerequisites
- **win_flex** and **win_bison** - Install via: `winget install WinFlexBison.win_flex_bison`
- **GCC** (MinGW or similar)

### Step-by-Step Execution

#### Option 1: Using Build Script
```powershell
cd "c:\Compiler Design\Lex\5_grammer__expression"
.\build.bat
```

#### Option 2: Manual Commands
```powershell
# Step 1: Navigate to the folder
cd "c:\Compiler Design\Lex\5_grammer__expression"

# Step 2: Generate parser from Bison file
win_bison -d cal.y

# Step 3: Generate lexer from Flex file
win_flex cal.l

# Step 4: Compile both together
gcc cal.tab.c lex.yy.c -o calculator.exe

# Step 5: Run the calculator
.\calculator.exe
```

### Running the Calculator
```powershell
# Interactive mode
.\calculator.exe

# Then type expressions:
3 + 4
10 - 3 * 2
(5 + 3) * 2
-5 + 10
100 / 4 / 2

# Press Ctrl+Z then Enter to exit
```

## Sample Session

### Input:
```
3 + 4
5 * 2
10 - 3
20 / 4
3 + 4 * 2
(3 + 4) * 2
10 / 2 + 3 * 4
-5 + 10
```

### Expected Output:
```
Result: 7
Result: 10
Result: 7
Result: 5
Result: 11
Result: 14
Result: 17
Result: 5
```

## Error Handling

The parser handles errors gracefully:
- **Division by zero**: Detected and reported
- **Syntax errors**: Reported with error message
- **Unknown characters**: Reported by lexer

### Example Error Cases:
```
10 / 0          → Error: Division by zero
3 + + 4         → Error: syntax error
3 @ 4           → Unknown character: @
```

## Implementation Details

### Lexer Tokens (cal.l)
| Token | Pattern | Description |
|-------|---------|-------------|
| NUMBER | `[0-9]+` | Integer literals |
| `+` | `"+"` | Addition operator |
| `-` | `"-"` | Subtraction/negation |
| `*` | `"*"` | Multiplication |
| `/` | `"/"` | Division |
| `(` | `"("` | Left parenthesis |
| `)` | `")"` | Right parenthesis |
| `\n` | `"\n"` | End of expression |

### Parser Rules (cal.y)
- Uses `%left` and `%right` declarations for operator precedence
- `%prec UMINUS` gives unary minus higher precedence
- Semantic actions `{ $$ = $1 + $3; }` perform calculations

## Grammar Analysis

### Why This Grammar Works
1. **Unambiguous**: Operator precedence/associativity resolve all ambiguities
2. **Left-Recursive**: `expr '+' expr` - Bison handles this efficiently
3. **Complete**: Handles all basic arithmetic operations

### Parse Tree Example
For `3 + 4 * 2`:
```
        expr
       / | \
    expr '+' expr
     |      / | \
   NUMBER expr '*' expr
     |     |       |
     3   NUMBER  NUMBER
           |       |
           4       2
```

## Educational Value
This assignment demonstrates:
1. How Flex and Bison work together (lexer-parser integration)
2. Grammar specification using BNF-like notation
3. Operator precedence and associativity
4. Semantic actions for expression evaluation
5. Error handling in parsers

## Author
Compiler Design Course Assignment
