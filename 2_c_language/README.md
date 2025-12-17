# Assignment 2: C Language Lexical Analyzer

## Overview
This is a lexical analyzer (scanner) for the C programming language implemented using **Flex**. It tokenizes C source code and identifies various lexical elements such as keywords, identifiers, operators, literals, and more.

## Concept

### What is Lexical Analysis?
Lexical analysis is the first phase of a compiler. It reads the source code character by character and groups them into meaningful sequences called **tokens**. Each token represents a category of lexical unit such as:
- Keywords (if, while, int, etc.)
- Identifiers (variable names, function names)
- Operators (+, -, *, /, ==, etc.)
- Literals (numbers, strings, characters)
- Delimiters (parentheses, braces, semicolons)

### How This Lexer Works
1. **Pattern Matching**: Uses regular expressions to define patterns for each token type
2. **Longest Match Rule**: When multiple patterns match, the longest match is chosen
3. **Priority Rule**: When matches are of equal length, the first pattern defined wins
4. **Comment Handling**: Uses start conditions to skip multi-line and single-line comments

## Files

| File | Description |
|------|-------------|
| `assignment2.l` | Flex source file containing lexer rules |
| `ass2.c` | Sample C source file for testing |
| `build.bat` | Windows batch script to compile the lexer |
| `lex.yy.c` | Generated C source (created after running Flex) |
| `c_lexer.exe` | Compiled executable (created after compilation) |

## Token Types Recognized

| Token Type | Examples |
|------------|----------|
| KEYWORD | `int`, `if`, `while`, `return`, `void` |
| IDENTIFIER | `main`, `sum`, `count`, `myVar` |
| FUNCTION | `printf(`, `main(`, `scanf(` |
| INTEGER_LITERAL | `10`, `255`, `0` |
| FLOAT_LITERAL | `3.14`, `0.5`, `100.0` |
| STRING_LITERAL | `"Hello World"`, `"text"` |
| CHAR_LITERAL | `'a'`, `'\\n'` |
| OPERATOR | `+`, `-`, `*`, `/`, `==`, `!=`, `&&` |
| DELIMITER | `(`, `)`, `{`, `}`, `;`, `,` |
| PREPROCESSOR | `#include`, `#define` |

## How to Execute

### Prerequisites
- **win_flex** (Flex for Windows) - Install via: `winget install WinFlexBison.win_flex_bison`
- **GCC** (MinGW or similar)

### Step-by-Step Execution

#### Option 1: Using Build Script
```powershell
cd "c:\Compiler Design\Lex\2_c_language"
.\build.bat
```

#### Option 2: Manual Commands
```powershell
# Step 1: Navigate to the folder
cd "c:\Compiler Design\Lex\2_c_language"

# Step 2: Generate C code from Flex file
win_flex assignment2.l

# Step 3: Compile with GCC
gcc lex.yy.c -o c_lexer.exe

# Step 4: Run the lexer on a C file
.\c_lexer.exe ass2.c
```

### Running the Lexer
```powershell
# Analyze the sample C file
.\c_lexer.exe ass2.c

# Analyze any other C file
.\c_lexer.exe path\to\your\file.c
```

## Expected Output

When running on `ass2.c`, you should see output like:
```
=== LEXICAL ANALYSIS ===
PREPROCESSOR: #include <stdio.h>
KEYWORD: int
FUNCTION: main
DELIMITER: (
DELIMITER: )
DELIMITER: {
KEYWORD: int
IDENTIFIER: a
OPERATOR: =
INTEGER_LITERAL: 10
DELIMITER: ;
...
Lexical analysis completed successfully.
```

## Regular Expressions Used

| Pattern | Description |
|---------|-------------|
| `[0-9]+` | Integer literals |
| `[0-9]+\.[0-9]+` | Floating-point literals |
| `[a-zA-Z_][a-zA-Z0-9_]*` | Identifiers |
| `\"([^\\\"]|\\.)*\"` | String literals with escape sequences |
| `\'([^\\\']|\\.)?\'` | Character literals |
| `"/*"..."*/"` | Multi-line comments (using start conditions) |
| `"//".*` | Single-line comments |

## Error Handling
- Unknown characters are reported with "UNKNOWN: ..." 
- A count of lexical errors is maintained and reported at the end

## Author
Compiler Design Course Assignment
