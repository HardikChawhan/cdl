%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser.tab.h"

int line_num = 1;
%}

%option noyywrap

%%

[ \t\r]+              { /* Skip whitespace */ }
\n                    { line_num++; }

"{"                   { return LCURLY; }
"}"                   { return RCURLY; }
"["                   { return LBRAC; }
"]"                   { return RBRAC; }
","                   { return COMMA; }
":"                   { return COLON; }

"true"                { return VTRUE; }
"false"               { return VFALSE; }
"null"                { return VNULL; }

-?[0-9]+              { 
                        yylval.integer = atoi(yytext); 
                        return NUMBER_INTEGER; 
                      }

-?[0-9]+\.[0-9]+      { 
                        yylval.decimal = atof(yytext); 
                        return NUMBER_FLOAT; 
                      }

\"([^\\"\\]|\\.)*\"   { 
                        yylval.string = strdup(yytext); 
                        return STRING; 
                      }

.                     { 
                        fprintf(stderr, "Lexical error: Invalid character '%s' at line %d\n", 
                                yytext, line_num);
                        return -1; 
                      }

%%
