%{
/*
 * Lexical Analyzer for a subset of English language
 */
#include <stdio.h>
#include <string.h>
%}

/* Regular definitions */
DIGIT       [0-9]
LETTER      [a-zA-Z]
WHITESPACE  [ \t\n]

%%

"a"|"an"|"the"        { printf("ARTICLE: %s\n", yytext); }

"I"|"we"|"you"|"he"|"she"|"it"|"they"    { printf("PRONOUN: %s\n", yytext); }

"my"|"our"|"your"|"his"|"her"|"its"|"their"    { printf("POSSESSIVE_PRONOUN: %s\n", yytext); }

"in"|"on"|"at"|"by"|"for"|"with"|"about"|"under"|"over"    { printf("PREPOSITION: %s\n", yytext); }

"and"|"but"|"or"|"nor"|"for"|"yet"|"so"    { printf("CONJUNCTION: %s\n", yytext); }

{DIGIT}+              { printf("NUMBER: %s\n", yytext); }

[.,?!]                { printf("PUNCTUATION: %s\n", yytext); }

[A-Z]{LETTER}*        { printf("NOUN: %s\n", yytext); }

{LETTER}*"ed"         { printf("VERB: %s\n", yytext); }
{LETTER}*"ing"        { printf("VERB: %s\n", yytext); }

{LETTER}+             { printf("WORD: %s\n", yytext); }

{WHITESPACE}+         { /* ignore whitespace */ }

.                     { printf("UNKNOWN: %s\n", yytext); }

%%

int main() {
  printf("English Language Lexical Analyzer\n");
  printf("Enter text:\n");
  yylex();
  printf("\nLexical analysis complete.\n");
  return 0;
}

int yywrap() {
  return 1;
}
