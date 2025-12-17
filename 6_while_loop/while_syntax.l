%{
#include <stdio.h>
#include <stdlib.h>
#include "while_syntax.tab.h"
%}

%option yylineno

%x COMMENT
%x LINE_COMMENT

%%

"//".*                  { /* Single line comment - ignore */ }
"/*"                    { BEGIN(COMMENT); }
<COMMENT>"*/"           { BEGIN(INITIAL); }
<COMMENT>.|\n           { /* Ignore comment content */ }
"while"             { return WHILE; }
"if"                { return IF; }
"else"              { return ELSE; }
"for"               { return FOR; }
"("                 { return LPAREN; }
")"                 { return RPAREN; }
"{"                 { return LBRACE; }
"}"                 { return RBRACE; }
";"                 { return SEMICOLON; }
"+"                 { return PLUS; }
"-"                 { return MINUS; }
"*"                 { return MULTIPLY; }
"/"                 { return DIVIDE; }
"="                 { return ASSIGN; }
"=="                { return EQ; }
"!="                { return NEQ; }
"<"                 { return LT; }
"<="                { return LTE; }
">"                 { return GT; }
">="                { return GTE; }
"&&"                { return AND; }
"||"                { return OR; }
"!"                 { return NOT; }
[0-9]+              { return INTEGER; }
[a-zA-Z][a-zA-Z0-9_]*  { return IDENTIFIER; }
[ \t\n]+            { /* ignore whitespace */ }
.                   { printf("Unrecognized character: %s\n", yytext); }
%%

int yywrap() {
    return 1;
}
