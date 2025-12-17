%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "optimizer.tab.h"

extern int yylineno;
%}

%option noyywrap
%option yylineno

%%

[0-9]+                  { yylval.num = atoi(yytext); return NUMBER; }
[a-zA-Z_][a-zA-Z0-9_]*  { yylval.str = strdup(yytext); return IDENTIFIER; }
"+"                     { return PLUS; }
"-"                     { return MINUS; }
"*"                     { return MULT; }
"/"                     { return DIV; }
"="                     { return ASSIGN; }
","                     { return COMMA; }
"("                     { return LPAREN; }
")"                     { return RPAREN; }
[ \t]+                  { /* skip whitespace */ }
\n                      { return NEWLINE; }
.                       { /* ignore other characters */ }

%%
