%{
  #include <stdio.h>
  #include <stdlib.h>
  #include <string.h>

  int is_keyword(char *str){
    char *keywords[] = {
        "auto", "break", "case", "char", "const", "continue", "default", "do",
        "double", "else", "enum", "extern", "float", "for", "goto", "if",
        "int", "long", "register", "return", "short", "signed", "sizeof", "static",
        "struct", "switch", "typedef", "union", "unsigned", "void", "volatile", "while"
    };

    int num_keywords = sizeof(keywords)/ sizeof(keywords[0]);
    for(int i = 0; i < num_keywords; i++){
      if(strcmp(str, keywords[i])==0){
        return 1; // is a keyword
      }
    }
    return 0; // not a keyword
  }
%}

/* Defining patterns for different number format*/
DIGIT      [0-9]
INTEGER    {DIGIT}+
NEG_INT    -{INTEGER}
FLOAT      {INTEGER}\.{INTEGER}
NEG_FLOAT  -{FLOAT}
EXPONENT   ({INTEGER}|{FLOAT})[eE][+-]?{INTEGER}
NEG_EXPONENT -{EXPONENT}

/* Defining patterns for identifiers*/
LETTER     [a-zA-Z_]
IDENTIFIER {LETTER}({LETTER}|{DIGIT})*

/* Defining patterns for email*/
EMAIL      [a-zA-Z0-9._-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}

/* Defining whitespaces*/
WHITESPACE [ \t]+

%%
{NEG_EXPONENT}  { printf("Negative Exponent: %s\n", yytext); }
{EXPONENT}      { printf("Exponent: %s\n", yytext); }
{NEG_FLOAT}     { printf("Negative Float: %s\n", yytext); }
{FLOAT}         { printf("Float: %s\n", yytext); }
{NEG_INT}       { printf("Negative Integer: %s\n", yytext); }
{INTEGER}       { printf("Integer: %s\n", yytext); }

"=="            { printf("Equality Operator: %s\n", yytext); }
"!="            { printf("Inequality Operator: %s\n", yytext); }
"<="            { printf("Less than or equal to Operator: %s\n", yytext); }
">="            { printf("Greater than or equal to Operator: %s\n", yytext); }
"<"             { printf("Less than Operator: %s\n", yytext); }
">"             { printf("Greater than Operator: %s\n", yytext); }

"&&"            { printf("Logical AND Operator: %s\n", yytext); }
"||"            { printf("Logical OR Operator: %s\n", yytext); }
"!"             { printf("Logical NOT Operator: %s\n", yytext); }

"+"             { printf("Addition Operator: %s\n", yytext); }
"-"             { printf("Subtraction Operator: %s\n", yytext); }
"*"             { printf("Multiplication Operator: %s\n", yytext); }
"/"             { printf("Division Operator: %s\n", yytext); }

{EMAIL}         { printf("Email: %s\n", yytext); }

{IDENTIFIER}    {
                    if(is_keyword(yytext)) {
                        printf("Keyword: %s\n", yytext);
                    } else {
                        printf("Identifier: %s\n", yytext);
                    }
                }

{WHITESPACE}    { /* ignore whitespace */ }
.               { printf("Other character: %s\n", yytext); }
\n              { /* ignore newlines */ }

%%

int yywrap(){
  return 1;
}

int main(){
  printf("=== LEX ANALYZER FOR C TOKENS ===\n");
  printf("Enter input (Ctrl+Z on Windows or Ctrl+D on Unix to end):\n\n");
    
  printf("This analyzer recognizes:\n");
  printf("1. Numbers: integers, negative integers, floating-point, exponential\n");
  printf("2. Operators: arithmetic (+,-,*,/), relational (==,!=,<,>,<=,>=), logical (&&,||,!)\n");
  printf("3. Email addresses\n");
  printf("4. C keywords and identifiers\n");
  printf("5. General text\n\n");
  printf("Enter your input:\n");
    
  yylex();
    
  printf("\nAnalysis complete!\n");
  return 0;
}
