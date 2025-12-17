%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "cse.tab.h"

extern int yylex();
%}

%%

[a-zA-Z_][a-zA-Z0-9_]*  { yylval.str = strdup(yytext); return IDENTIFIER; }
[0-9]+                   { yylval.str = strdup(yytext); return NUMBER; }
"+"                      { return PLUS; }
"-"                      { return MINUS; }
"*"                      { return MULTIPLY; }
"/"                      { return DIVIDE; }
"="                      { return ASSIGN; }
","                      { return COMMA; }
"("                      { return LPAREN; }
")"                      { return RPAREN; }
[ \t]+                   { /* ignore whitespace */ }
\n                       { return NEWLINE; }
.                        { return yytext[0]; }

%%

int yywrap() {
    return 1;
}
