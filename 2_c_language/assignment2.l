%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int lexical_errors = 0;
%}

%option noyywrap

/* Regular expression definitions */
DIGIT       [0-9]
LETTER      [a-zA-Z_]
IDENTIFIER  {LETTER}({LETTER}|{DIGIT})*
INTEGER     {DIGIT}+
FLOAT       {DIGIT}+\.{DIGIT}+
WHITESPACE  [ \t]+
NEWLINE     \n
FUNCTION    {IDENTIFIER}[ \t]*\(

%x COMMENT

%%

"/*"                { BEGIN(COMMENT); }
<COMMENT>"*/"       { BEGIN(INITIAL); }
<COMMENT>\n         { /* ignore comment newlines */ }
<COMMENT>.          { /* ignore comment content */ }
"//".*              { /* single line comment */ }

"auto"|"break"|"case"|"char"|"const"|"continue"|"default"|"do"|"double"|"else"|"enum"|"extern"|"float"|"for"|"goto"|"if"|"int"|"long"|"register"|"return"|"short"|"signed"|"sizeof"|"static"|"struct"|"switch"|"typedef"|"union"|"unsigned"|"void"|"volatile"|"while" {
    printf("KEYWORD: %s\n", yytext);
}

{FUNCTION}          { 
    /* Extract function name by removing the opening parenthesis and whitespace */
    char func_name[256];
    int i = 0, j = 0;
    while (yytext[i] != '(' && yytext[i] != ' ' && yytext[i] != '\t') {
        func_name[j++] = yytext[i++];
    }
    func_name[j] = '\0';
    printf("FUNCTION: %s\n", func_name);
    /* Put back the opening parenthesis for later processing */
    yyless(strlen(func_name));
    printf("DELIMITER: (\n");
}

"++"|"--"|"+="|"-="|"*="|"/="|"%="|"=="|"!="|"<="|">="|"&&"|"||"|"<<"|">>"|"->"|"+"|"-"|"*"|"/"|"%"|"="|"<"|">"|"!"|"&"|"\\|"|"^"|"~" {
    printf("OPERATOR: %s\n", yytext);
}

"("|")"|"{"|"}"|"["|"]"|";"|","|"." {
    printf("DELIMITER: %s\n", yytext);
}

{INTEGER}           { printf("INTEGER_LITERAL: %s\n", yytext); }
{FLOAT}             { printf("FLOAT_LITERAL: %s\n", yytext); }
\"([^\\\"]|\\.)*\"  { printf("STRING_LITERAL: %s\n", yytext); }
\'([^\\\']|\\.)?\'  { printf("CHAR_LITERAL: %s\n", yytext); }

{IDENTIFIER}        { printf("IDENTIFIER: %s\n", yytext); }

^[ \t]*#.*          { printf("PREPROCESSOR: %s\n", yytext); }

{WHITESPACE}        { /* ignore whitespace */ }
{NEWLINE}           { /* ignore newlines */ }

.                   { 
    printf("UNKNOWN: %s\n", yytext); 
    lexical_errors++; 
}

%%

int main(int argc, char **argv) {
    FILE *fp;
    char filename[256] = "ass2.c"; // Default filename
    
    // If filename provided as argument, use it
    if (argc >= 2) {
        strcpy(filename, argv[1]);
    }
    
    fp = fopen(filename, "r");
    if (!fp) {
        perror("Error opening file");
        exit(1);
    }

    yyin = fp;
    printf("=== LEXICAL ANALYSIS ===\n");
    yylex(); // This will scan the file and populate lexical_errors
    fclose(fp);

    if (lexical_errors > 0) {
        printf("\nLexical analysis completed with %d errors.\n", lexical_errors);
    } else {
        printf("\nLexical analysis completed successfully.\n");
    }

    return 0;
}