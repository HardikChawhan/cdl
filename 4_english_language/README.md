# Assignment 3: English Language Lexical Analyzer

## Overview
This is a lexical analyzer for a subset of the English language implemented using **Flex**. It tokenizes English text and identifies various parts of speech and linguistic elements.

## Concept

### Natural Language Processing (NLP) Basics
While full natural language processing is complex and typically requires machine learning, this lexer demonstrates basic pattern-based recognition of English language elements:
- **Morphological Analysis**: Identifying word forms based on patterns (e.g., words ending in "-ed" or "-ing")
- **Part-of-Speech Tagging**: Simple heuristic-based categorization of words

### How This Lexer Works
1. **Fixed Word Lists**: Articles, pronouns, prepositions, and conjunctions are identified from predefined lists
2. **Pattern-Based Recognition**: 
   - Verbs are identified by "-ed" or "-ing" suffixes
   - Proper nouns are words starting with capital letters
3. **Numbers**: Sequences of digits are identified
4. **Punctuation**: Common punctuation marks are recognized

## Files

| File | Description |
|------|-------------|
| `assignment3.l` | Flex source file containing lexer rules |
| `build.bat` | Windows batch script to compile the lexer |
| `lex.yy.c` | Generated C source (created after running Flex) |
| `english_lexer.exe` | Compiled executable (created after compilation) |

## Token Types Recognized

### Parts of Speech
| Token Type | Examples |
|------------|----------|
| ARTICLE | `a`, `an`, `the` |
| PRONOUN | `I`, `we`, `you`, `he`, `she`, `it`, `they` |
| POSSESSIVE_PRONOUN | `my`, `our`, `your`, `his`, `her`, `its`, `their` |
| PREPOSITION | `in`, `on`, `at`, `by`, `for`, `with`, `about`, `under`, `over` |
| CONJUNCTION | `and`, `but`, `or`, `nor`, `for`, `yet`, `so` |
| VERB | Words ending in `-ed` or `-ing` (e.g., `walked`, `running`) |
| NOUN | Words starting with capital letter (e.g., `John`, `London`) |
| NUMBER | Digit sequences (e.g., `123`, `42`) |
| PUNCTUATION | `.`, `,`, `?`, `!` |
| WORD | Any other alphabetic sequence |

## How to Execute

### Prerequisites
- **win_flex** (Flex for Windows) - Install via: `winget install WinFlexBison.win_flex_bison`
- **GCC** (MinGW or similar)

### Step-by-Step Execution

#### Option 1: Using Build Script
```powershell
cd "c:\Compiler Design\Lex\4_english_language"
.\build.bat
```

#### Option 2: Manual Commands
```powershell
# Step 1: Navigate to the folder
cd "c:\Compiler Design\Lex\4_english_language"

# Step 2: Generate C code from Flex file
win_flex assignment3.l

# Step 3: Compile with GCC
gcc lex.yy.c -o english_lexer.exe

# Step 4: Run the lexer
.\english_lexer.exe
```

### Running the Lexer
```powershell
# Interactive mode - type text and see results
.\english_lexer.exe

# Using input from a file
Get-Content sample_text.txt | .\english_lexer.exe
```

## Sample Input/Output

### Input:
```
The quick brown fox jumped over the lazy dog.
John walked to his house in London.
I am running and she is walking.
```

### Expected Output:
```
English Language Lexical Analyzer
Enter text:
ARTICLE: The
WORD: quick
WORD: brown
WORD: fox
VERB: jumped
PREPOSITION: over
ARTICLE: the
WORD: lazy
WORD: dog
PUNCTUATION: .
NOUN: John
VERB: walked
PREPOSITION: to
POSSESSIVE_PRONOUN: his
WORD: house
PREPOSITION: in
NOUN: London
PUNCTUATION: .
PRONOUN: I
WORD: am
VERB: running
CONJUNCTION: and
PRONOUN: she
WORD: is
VERB: walking
PUNCTUATION: .

Lexical analysis complete.
```

## Pattern Matching Rules

### Priority Order
The order of rules in Flex matters. Here's the priority:
1. **Articles** - Fixed list: `a`, `an`, `the`
2. **Pronouns** - Fixed list: `I`, `we`, `you`, `he`, `she`, `it`, `they`
3. **Possessive Pronouns** - Fixed list: `my`, `our`, `your`, etc.
4. **Prepositions** - Fixed list: `in`, `on`, `at`, `by`, etc.
5. **Conjunctions** - Fixed list: `and`, `but`, `or`, etc.
6. **Numbers** - Pattern: `[0-9]+`
7. **Punctuation** - Characters: `.`, `,`, `?`, `!`
8. **Proper Nouns** - Pattern: `[A-Z][a-zA-Z]*` (capitalized words)
9. **Verbs** - Patterns: `*ed`, `*ing` (suffix-based)
10. **Generic Words** - Pattern: `[a-zA-Z]+` (catch-all)

### Limitations
This is a simplified lexer and has limitations:
- Case sensitivity matters (different results for "the" vs "The")
- Verb detection is suffix-based only (misses irregular verbs like "ran", "went")
- Proper noun detection based solely on capitalization
- No context awareness (can't distinguish between different uses of same word)

## Regular Expressions Used

| Pattern | Matches |
|---------|---------|
| `[0-9]+` | Numbers |
| `[A-Z][a-zA-Z]*` | Capitalized words (Proper nouns) |
| `[a-zA-Z]*ed` | Words ending in "ed" (Past tense verbs) |
| `[a-zA-Z]*ing` | Words ending in "ing" (Present participle verbs) |
| `[a-zA-Z]+` | Any word (catch-all) |
| `[ \t\n]+` | Whitespace (ignored) |

## Educational Value
This assignment demonstrates:
1. How lexical analyzers can process natural language (not just programming languages)
2. The limitations of pure pattern matching for NLP
3. The importance of rule ordering in Flex
4. Simple morphological analysis using suffixes

## Author
Compiler Design Course Assignment
