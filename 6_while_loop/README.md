# Assignment 6: While Loop Syntax Checker

## Overview
This is a syntax checker for `while`, `if`, and `for` loop statements implemented using **Flex** and **Bison**. It validates the syntax of control flow statements and reports errors with helpful messages.

## Concept

### What is Syntax Analysis?
Syntax analysis (parsing) is the second phase of a compiler. It takes the tokens produced by the lexer and checks whether they form a valid program according to the grammar rules.

### Grammar for Control Flow Statements
```
program        → statements
statements     → ε | statements statement
statement      → while_statement | if_statement | for_statement 
               | expression_statement | compound_statement

while_statement → WHILE '(' expression ')' statement
if_statement    → IF '(' expression ')' statement
                | IF '(' expression ')' statement ELSE statement
for_statement   → FOR '(' expr_stmt expr_stmt ')' statement
                | FOR '(' expr_stmt expr_stmt expression ')' statement

compound_statement → '{' '}' | '{' statements '}'
expression_statement → ';' | expression ';'
```

### Error Recovery
The parser includes error recovery mechanisms:
- Missing parentheses are detected
- Invalid conditions are reported
- Missing semicolons are caught
- Errors in compound statements are handled

## Files

| File | Description |
|------|-------------|
| `while_syntax.l` | Flex lexer - tokenizes C-like statements |
| `while_syntax.y` | Bison parser - validates syntax |
| `compile_and_run.bat` | Build and test script |
| `test_while.c` | Sample test file with valid/invalid code |
| `lex.yy.c` | Generated lexer |
| `while_syntax.tab.c` | Generated parser |
| `while_syntax.tab.h` | Generated token definitions |
| `while_syntax.exe` | Compiled syntax checker |

## Tokens Recognized

| Token | Examples |
|-------|----------|
| WHILE | `while` |
| IF | `if` |
| ELSE | `else` |
| FOR | `for` |
| IDENTIFIER | `i`, `count`, `myVar` |
| INTEGER | `0`, `10`, `100` |
| Operators | `+`, `-`, `*`, `/`, `=`, `==`, `!=`, `<`, `>`, `<=`, `>=`, `&&`, `\|\|`, `!` |
| Delimiters | `(`, `)`, `{`, `}`, `;` |

## How to Execute

### Prerequisites
- **win_flex** and **win_bison** - Install via: `winget install WinFlexBison.win_flex_bison`
- **GCC** (MinGW or similar)

### Step-by-Step Execution

#### Option 1: Using Build Script
```powershell
cd "c:\Compiler Design\Lex\6_while_loop"
.\compile_and_run.bat
```

#### Option 2: Manual Commands
```powershell
# Step 1: Navigate to the folder
cd "c:\Compiler Design\Lex\6_while_loop"

# Step 2: Generate parser from Bison file
win_bison -d while_syntax.y

# Step 3: Generate lexer from Flex file
win_flex while_syntax.l

# Step 4: Compile
gcc -o while_syntax.exe lex.yy.c while_syntax.tab.c -Wl,--allow-multiple-definition

# Step 5: Run on a test file
.\while_syntax.exe test_while.c
```

### Testing Custom Code
```powershell
# Create your own test file and check it
.\while_syntax.exe your_code.c
```

## Test File Contents (test_while.c)

```c
// Valid statements
i = 0;
while (i < 10) i = i + 1;

count = 0;
while (count <= 50) {
    count = count + 1;
}

// Nested while with logical operators
a = 5;
b = 8;
while (a == 5 && b != 10) {
    a = a + 1;
    b = b - 1;
}

// Nested loops
x = 3;
while (x > 0) {
    y = 0;
    while (y < 10) {
        y = y + 1;
    }
    x = x - 1;
}

// Invalid statements (errors will be reported)
while i < 10) i = i + 1;        // Missing opening parenthesis
while (i < 10 i = i + 1;        // Missing closing parenthesis
while (i < 10) i = i + 1        // Missing semicolon
while () {                       // Empty condition
    count = count + 1;
}
```

## Expected Output

```
Valid while statement
Valid while statement
Valid while statement
Valid while statement
Valid while statement
Error: Missing or invalid condition opening parenthesis
Error: Missing closing parenthesis in while statement
Error: Missing semicolon
Error: Invalid condition in while statement
```

## Grammar Features

### Operator Precedence
Defined in Bison for proper expression parsing:
```
%right ASSIGN           // Lowest precedence
%left OR
%left AND
%left EQ NEQ
%left LT LTE GT GTE
%left PLUS MINUS
%left MULTIPLY DIVIDE
%right NOT              // Highest precedence
```

### Dangling Else Problem
The grammar handles the dangling else ambiguity:
```
%nonassoc LOWER_THAN_ELSE
%nonassoc ELSE
```
This ensures `if (a) if (b) x; else y;` is parsed as `if (a) { if (b) x; else y; }`

### Error Productions
The grammar includes error handling rules:
```bison
while_statement: WHILE error RPAREN statement {
    yyerror("Missing or invalid condition opening parenthesis");
}
```

## Implementation Details

### Lexer (while_syntax.l)
- Handles single-line comments (`//`)
- Handles multi-line comments (`/* ... */`)
- Tracks line numbers with `%option yylineno`
- Uses start conditions for comment handling

### Parser (while_syntax.y)
- Defines complete expression grammar
- Implements error recovery with `yyerrok`
- Counts and reports total errors
- Validates nested structures

## Error Types Detected

| Error | Description |
|-------|-------------|
| Missing `(` | `while i < 10)` |
| Missing `)` | `while (i < 10` |
| Missing `;` | `i = i + 1` (at end of statement) |
| Invalid condition | `while () { }` |
| Compound statement errors | `{ i = }` |

## Educational Value
This assignment demonstrates:
1. Complete lexer-parser integration for C-like syntax
2. Grammar design for control flow statements
3. Error recovery in parsing
4. Handling the dangling else problem
5. Operator precedence and associativity in expressions

## Author
Compiler Design Course Assignment
