%{
#include "cal.tab.h"
#include <stdlib.h>
%}

%%

[0-9]+          { yylval = atoi(yytext); return NUMBER; }
"+"             { return '+'; }
"-"             { return '-'; }
"*"             { return '*'; }
"/"             { return '/'; }
"("             { return '('; }
")"             { return ')'; }
"\n"            { return '\n'; }
[ \t]           { /* ignore whitespace */ }
.               { printf("Unknown character: %s\n", yytext); }

%%

int yywrap() {
    return 1;
}
