# Assignment 1: Input Validation Lexer

## Overview
This is a lexical analyzer for validating and categorizing different types of input including numbers, operators, email addresses, and C language tokens. It demonstrates pattern recognition using **Flex**.

## Concept

### What is Input Validation?
Input validation is the process of verifying that user input conforms to expected formats. This lexer recognizes various input patterns and categorizes them appropriately.

### How This Lexer Works
1. **Pattern Priority**: Patterns are defined in order of specificity (most specific first)
2. **Number Recognition**: Handles integers, negatives, floats, and scientific notation
3. **Operator Recognition**: Identifies arithmetic, relational, and logical operators
4. **Email Validation**: Uses regex pattern to identify valid email formats
5. **Keyword Detection**: Distinguishes C keywords from regular identifiers

## Files

| File | Description |
|------|-------------|
| `assignment1.l` | Flex source file containing lexer rules |
| `build.bat` | Windows batch script to compile the lexer |
| `lex.yy.c` | Generated C source (created after running Flex) |
| `input_validator.exe` | Compiled executable (created after compilation) |

## Input Types Recognized

### Numbers
| Type | Pattern | Examples |
|------|---------|----------|
| Integer | `[0-9]+` | `42`, `100`, `0` |
| Negative Integer | `-[0-9]+` | `-5`, `-100` |
| Float | `[0-9]+\.[0-9]+` | `3.14`, `0.5` |
| Negative Float | `-[0-9]+\.[0-9]+` | `-3.14`, `-0.001` |
| Exponent | `[0-9]+[eE][+-]?[0-9]+` | `1e10`, `3.14E-5` |
| Negative Exponent | `-[0-9]+[eE][+-]?[0-9]+` | `-1e10` |

### Operators
| Category | Operators |
|----------|-----------|
| Arithmetic | `+`, `-`, `*`, `/` |
| Relational | `==`, `!=`, `<`, `>`, `<=`, `>=` |
| Logical | `&&`, `\|\|`, `!` |

### Other Patterns
| Type | Pattern | Examples |
|------|---------|----------|
| Email | `[a-zA-Z0-9._-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}` | `user@example.com` |
| C Keywords | 32 reserved words | `int`, `if`, `while`, `return` |
| Identifiers | `[a-zA-Z_][a-zA-Z0-9_]*` | `myVar`, `count`, `_temp` |

## How to Execute

### Prerequisites
- **win_flex** (Flex for Windows) - Install via: `winget install WinFlexBison.win_flex_bison`
- **GCC** (MinGW or similar)

### Step-by-Step Execution

#### Option 1: Using Build Script
```powershell
cd "c:\Compiler Design\Lex\3_input_validation"
.\build.bat
```

#### Option 2: Manual Commands
```powershell
# Step 1: Navigate to the folder
cd "c:\Compiler Design\Lex\3_input_validation"

# Step 2: Generate C code from Flex file
win_flex assignment1.l

# Step 3: Compile with GCC
gcc lex.yy.c -o input_validator.exe

# Step 4: Run the lexer
.\input_validator.exe
```

### Running the Lexer
```powershell
# Interactive mode - type input and see results
.\input_validator.exe

# Using input redirection from a file
Get-Content input.txt | .\input_validator.exe
```

## Sample Input/Output

### Input:
```
42
-3.14
1.5e10
test@email.com
int x = 5 + 3;
a == b && c != d
```

### Expected Output:
```
=== LEX ANALYZER FOR C TOKENS ===
Enter input (Ctrl+Z on Windows or Ctrl+D on Unix to end):

This analyzer recognizes:
1. Numbers: integers, negative integers, floating-point, exponential
2. Operators: arithmetic (+,-,*,/), relational (==,!=,<,>,<=,>=), logical (&&,||,!)
3. Email addresses
4. C keywords and identifiers
5. General text

Enter your input:
Integer: 42
Negative Float: -3.14
Exponent: 1.5e10
Email: test@email.com
Keyword: int
Identifier: x
Other character: =
Integer: 5
Addition Operator: +
Integer: 3
Other character: ;
Identifier: a
Equality Operator: ==
Identifier: b
Logical AND Operator: &&
Identifier: c
Inequality Operator: !=
Identifier: d
```

## C Keywords Recognized
```
auto     break    case     char     const    continue  default   do
double   else     enum     extern   float    for       goto      if
int      long     register return   short    signed    sizeof    static
struct   switch   typedef  union    unsigned void      volatile  while
```

## Implementation Details

### Pattern Priority (Order Matters!)
1. **Negative Exponent** (most specific) - `-1.5e10`
2. **Exponent** - `1.5e10`
3. **Negative Float** - `-3.14`
4. **Float** - `3.14`
5. **Negative Integer** - `-5`
6. **Integer** - `5`
7. **Multi-character operators** - `==`, `!=`, `<=`, `>=`, `&&`, `||`
8. **Single-character operators** - `+`, `-`, `*`, `/`, `<`, `>`, `!`
9. **Email**
10. **Identifier/Keyword** (checked at runtime)

### Why Order Matters
Flex uses the "longest match" rule, but when matches are equal length, the first pattern wins. For example:
- `-3.14` could match as "minus" + "float" or as "negative float"
- By placing negative patterns first, we ensure correct matching

## Author
Compiler Design Course Assignment
