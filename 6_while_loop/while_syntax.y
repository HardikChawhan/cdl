%{
#include <stdio.h>
#include <stdlib.h>

extern int yylex();
extern int yyparse();
extern FILE *yyin;
extern char *yytext;
extern int yylineno;

void yyerror(const char *s);
int errorCount = 0;
%}

%token WHILE IF ELSE FOR
%token LPAREN RPAREN LBRACE RBRACE SEMICOLON
%token PLUS MINUS MULTIPLY DIVIDE ASSIGN
%token EQ NEQ LT LTE GT GTE AND OR NOT
%token INTEGER IDENTIFIER

/* Define precedence and associativity to resolve conflicts */
%right ASSIGN
%left OR
%left AND
%left EQ NEQ
%left LT LTE GT GTE
%left PLUS MINUS
%left MULTIPLY DIVIDE
%right NOT
%nonassoc LOWER_THAN_ELSE
%nonassoc ELSE

%%

program: statements
       ;

statements: /* empty */
         | statements statement
         ;

statement: while_statement
         | if_statement
         | for_statement
         | expression_statement
         | compound_statement
         | error SEMICOLON { 
             printf("Recovered from error at statement level\n"); 
             errorCount++; 
           }
         ;

while_statement: WHILE LPAREN expression RPAREN statement {
                   printf("Valid while statement\n");
                 }
               | WHILE error RPAREN statement {
                   yyerror("Missing or invalid condition opening parenthesis");
                   errorCount++;
                 }
               | WHILE LPAREN error RPAREN statement {
                   yyerror("Invalid condition in while statement");
                   errorCount++;
                 }
               | WHILE LPAREN expression error statement {
                   yyerror("Missing closing parenthesis in while statement");
                   errorCount++;
                 }
               ;

if_statement: IF LPAREN expression RPAREN statement %prec LOWER_THAN_ELSE
            | IF LPAREN expression RPAREN statement ELSE statement
            ;

for_statement: FOR LPAREN expression_statement expression_statement RPAREN statement
             | FOR LPAREN expression_statement expression_statement expression RPAREN statement
             ;

compound_statement: LBRACE RBRACE
                  | LBRACE statements RBRACE
                  | LBRACE error RBRACE { 
                      printf("Error in compound statement, recovered\n"); 
                      errorCount++;
                    }
                  ;

expression_statement: SEMICOLON
                    | expression SEMICOLON
                    | expression error { 
                        yyerror("Missing semicolon"); 
                        errorCount++;
                      }
                    ;

expression: assignment_expression
          ;

assignment_expression: IDENTIFIER ASSIGN assignment_expression
                     | logical_expression
                     ;
                     
logical_expression: equality_expression
                  | logical_expression AND equality_expression
                  | logical_expression OR equality_expression
                  ;

equality_expression: relational_expression
                   | equality_expression EQ relational_expression
                   | equality_expression NEQ relational_expression
                   ;

relational_expression: additive_expression
                     | relational_expression LT additive_expression
                     | relational_expression LTE additive_expression
                     | relational_expression GT additive_expression
                     | relational_expression GTE additive_expression
                     ;

additive_expression: multiplicative_expression
                   | additive_expression PLUS multiplicative_expression
                   | additive_expression MINUS multiplicative_expression
                   ;

multiplicative_expression: unary_expression
                         | multiplicative_expression MULTIPLY unary_expression
                         | multiplicative_expression DIVIDE unary_expression
                         ;

unary_expression: primary_expression
                | NOT unary_expression
                ;

primary_expression: IDENTIFIER
                  | INTEGER
                  | LPAREN expression RPAREN
                  ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Error: %s at line %d near '%s'\n", s, yylineno, yytext);
}

int main(int argc, char *argv[]) {
    FILE *file;
    
    if (argc > 1) {
        file = fopen(argv[1], "r");
        if (!file) {
            fprintf(stderr, "Cannot open file %s\n", argv[1]);
            return 1;
        }
        yyin = file;
    } else {
        printf("Enter C code with while statements (press Ctrl+D to end):\n");
        yyin = stdin;
    }
    
    printf("Parsing input...\n");
    yyparse();
    
    if (argc > 1) {
        fclose(file);
    }
    
    printf("\n--- Summary of Parsing Results ---\n");
    if (errorCount > 0) {
        printf("Parsing completed with %d syntax errors.\n", errorCount);
        printf("Please fix the errors and try again.\n");
    } else {
        printf("Parsing completed successfully. No syntax errors found.\n");
        printf("All while statements are syntactically correct.\n");
    }
    
    return errorCount;
}
