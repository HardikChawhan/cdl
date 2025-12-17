# Constant Folding and Constant Propagation Optimizer

This program implements **Constant Folding** and **Constant Propagation** optimization on input quadruples using **Flex** and **Bison**.

## Concept

### What is Constant Folding?
Constant folding evaluates constant expressions at **compile time** rather than runtime.

**Example:**
```
Before: t1 = 5 + 3
After:  t1 = 8
```

### What is Constant Propagation?
Constant propagation replaces variable uses with their known constant values.

**Example:**
```
Before: a = 5
        b = a + 3
After:  a = 5
        b = 5 + 3  →  b = 8
```

### Why Are These Optimizations Important?
- **Faster execution**: Fewer runtime computations
- **Smaller code**: Simplified expressions
- **Enable other optimizations**: Often prerequisite for other optimizations

## Features

- **Constant Folding**: Evaluates constant expressions at compile time
  - Example: `t1 = 5 + 3` becomes `t1 = 8`
  
- **Constant Propagation**: Replaces variable uses with their constant values
  - Example: If `a = 5`, then `b = a + 3` becomes `b = 5 + 3`, then `b = 8`

## Files

| File | Description |
|------|-------------|
| `optimizer.l` | Flex lexical analyzer |
| `optimizer.y` | Bison parser with optimization logic |
| `build.bat` | Windows build script (uses win_flex/win_bison) |
| `Makefile` | Alternative build configuration |
| `input.txt` | Sample input file |
| `lex.yy.c` | Generated lexer |
| `optimizer.tab.c` | Generated parser |
| `optimizer.tab.h` | Generated token definitions |
| `optimizer.exe` | Compiled optimizer |

## How to Execute

### Prerequisites
- **win_flex** and **win_bison** - Install via: `winget install WinFlexBison.win_flex_bison`
- **GCC** (MinGW or similar)

### Step-by-Step Execution

#### Option 1: Using Build Script
```powershell
cd "c:\Compiler Design\Lex\8_cfcp_optimization"
.\build.bat
```

#### Option 2: Manual Commands
```powershell
# Step 1: Navigate to the folder
cd "c:\Compiler Design\Lex\8_cfcp_optimization"

# Step 2: Generate parser from Bison file
win_bison -d optimizer.y

# Step 3: Generate lexer from Flex file
win_flex optimizer.l

# Step 4: Compile
gcc -o optimizer.exe optimizer.tab.c lex.yy.c -w

# Step 5: Run with input file
Get-Content input.txt | .\optimizer.exe
```

## Usage

### Interactive Mode:
```powershell
.\optimizer.exe
```
Then enter quadruples in the format:
```
t1 = 5 + 3
t2 = t1 * 2
t3 = 10 - 4
```
Press `Ctrl+Z` then Enter (Windows) to end input.

### With Input File:
```powershell
Get-Content input.txt | .\optimizer.exe
```

## Input Format

Supported operations:
| Format | Meaning |
|--------|---------|
| `result = operand` | Assignment |
| `result = arg1 + arg2` | Addition |
| `result = arg1 - arg2` | Subtraction |
| `result = arg1 * arg2` | Multiplication |
| `result = arg1 / arg2` | Division |

Operands can be:
- Numbers: `5`, `10`, `123`
- Identifiers: `t1`, `a`, `temp`

## Sample Input (input.txt)

```
t1 = 5 + 3
t2 = t1 * 2
t3 = 10 - 4
t4 = t2 + t3
t5 = 7 * 8
t6 = t5 / 2
a = 15
b = a + 5
c = b * 2
```

## Expected Output

```
========== Original Quadruples ==========
No.   Op         Arg1       Arg2       Result    
--------------------------------------------------
1     +          5          3          t1        
2     *          t1         2          t2        
3     -          10         4          t3        
4     +          t2         t3         t4        
5     *          7          8          t5
6     /          t5         2          t6
7     =          15         -          a
8     +          a          5          b
9     *          b          2          c

========== Optimized Quadruples ==========
No.   Op         Arg1       Arg2       Result    
--------------------------------------------------
1     =          8          -          t1        
2     =          16         -          t2        
3     =          6          -          t3        
4     =          22         -          t4
5     =          56         -          t5
6     =          28         -          t6
7     =          15         -          a
8     =          20         -          b
9     =          40         -          c

========== Optimization Summary ==========
Original quadruples: 9
All constant expressions folded
All variables propagated
```

## Algorithm

### Constant Folding Algorithm
```
For each quadruple (op, arg1, arg2, result):
    If arg1 and arg2 are both constants:
        Compute value = arg1 op arg2
        Replace quadruple with (=, value, -, result)
        Mark result as constant with computed value
```

### Constant Propagation Algorithm
```
Repeat until no changes:
    For each quadruple (op, arg1, arg2, result):
        If arg1 is a variable with known constant value:
            Replace arg1 with its constant value
        If arg2 is a variable with known constant value:
            Replace arg2 with its constant value
    Apply constant folding on modified quadruples
```

## Optimization Trace Example

```
Initial: t1 = 5 + 3
         t2 = t1 * 2

Step 1 - Constant Folding on t1:
         t1 = 8         (5 + 3 = 8)
         t2 = t1 * 2

Step 2 - Constant Propagation:
         t1 = 8
         t2 = 8 * 2     (t1 → 8)

Step 3 - Constant Folding on t2:
         t1 = 8
         t2 = 16        (8 * 2 = 16)
```

## Implementation Details

### Data Structures
- **Variable Table**: Stores variable name → (value, is_constant)
- **Quadruple Array**: Stores original quadruples
- **Optimized Array**: Stores optimized quadruples

### Multi-Pass Optimization
The optimizer uses multiple passes:
1. First pass: Initial constant folding
2. Propagation passes: Substitute known constants
3. Final pass: Fold any new constant expressions

## Cleanup
```powershell
# Using build system
del optimizer.exe, lex.yy.c, optimizer.tab.c, optimizer.tab.h
```

## Educational Value
This assignment demonstrates:
1. Classic compiler optimization techniques
2. Iterative dataflow analysis
3. Value numbering concepts
4. The interaction between different optimizations

## Author
Compiler Design Course Assignment
