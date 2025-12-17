%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_QUADS 100
#define MAX_EXPR 100

extern int yylex();
extern int yyparse();
extern FILE *yyin;
void yyerror(const char *s);

typedef struct {
    char op[10];
    char arg1[20];
    char arg2[20];
    char result[20];
} Quadruple;

typedef struct {
    char op[10];
    char arg1[20];
    char arg2[20];
    char temp[20];
    int quad_index;
} Expression;

Quadruple quads[MAX_QUADS];
Expression expr_table[MAX_EXPR];
int quad_count = 0;
int expr_count = 0;

void add_quadruple(char *op, char *arg1, char *arg2, char *result);
int find_common_expr(char *op, char *arg1, char *arg2);
void add_expression(char *op, char *arg1, char *arg2, char *temp, int index);
void eliminate_common_subexpressions();
void print_quadruples();
void print_optimized_quadruples();

%}

%union {
    char *str;
}

%token <str> IDENTIFIER NUMBER
%token PLUS MINUS MULTIPLY DIVIDE ASSIGN COMMA LPAREN RPAREN NEWLINE

%type <str> operand operator

%%

program:
    statements {
        eliminate_common_subexpressions();
    }
    ;

statements:
    statement
    | statements statement
    ;

statement:
    quadruple
    | NEWLINE
    ;

quadruple:
    LPAREN operator COMMA operand COMMA operand COMMA IDENTIFIER RPAREN {
        add_quadruple($2, $4, $6, $8);
        free($2); free($4); free($6); free($8);
    }
    | LPAREN ASSIGN COMMA operand COMMA COMMA IDENTIFIER RPAREN {
        add_quadruple("=", $4, "", $7);
        free($4); free($7);
    }
    ;

operator:
    PLUS     { $$ = strdup("+"); }
    | MINUS  { $$ = strdup("-"); }
    | MULTIPLY { $$ = strdup("*"); }
    | DIVIDE { $$ = strdup("/"); }
    ;

operand:
    IDENTIFIER { $$ = $1; }
    | NUMBER   { $$ = $1; }
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Error: %s\n", s);
}

void add_quadruple(char *op, char *arg1, char *arg2, char *result) {
    strcpy(quads[quad_count].op, op);
    strcpy(quads[quad_count].arg1, arg1);
    strcpy(quads[quad_count].arg2, arg2);
    strcpy(quads[quad_count].result, result);
    quad_count++;
}

int find_common_expr(char *op, char *arg1, char *arg2) {
    for (int i = 0; i < expr_count; i++) {
        if (strcmp(expr_table[i].op, op) == 0 &&
            strcmp(expr_table[i].arg1, arg1) == 0 &&
            strcmp(expr_table[i].arg2, arg2) == 0) {
            return i;
        }
    }
    return -1;
}

void add_expression(char *op, char *arg1, char *arg2, char *temp, int index) {
    strcpy(expr_table[expr_count].op, op);
    strcpy(expr_table[expr_count].arg1, arg1);
    strcpy(expr_table[expr_count].arg2, arg2);
    strcpy(expr_table[expr_count].temp, temp);
    expr_table[expr_count].quad_index = index;
    expr_count++;
}

void eliminate_common_subexpressions() {
    printf("\n--- Input Quadruples ---\n");
    print_quadruples();
    
    // Build expression table and detect common subexpressions
    for (int i = 0; i < quad_count; i++) {
        if (strcmp(quads[i].op, "=") != 0 && strlen(quads[i].arg2) > 0) {
            // This is a binary operation
            int expr_idx = find_common_expr(quads[i].op, quads[i].arg1, quads[i].arg2);
            
            if (expr_idx != -1) {
                // Common subexpression found
                printf("\nCommon subexpression detected at quadruple %d:\n", i);
                printf("  Expression: %s %s %s\n", quads[i].arg1, quads[i].op, quads[i].arg2);
                printf("  Previously computed at quadruple %d as %s\n", 
                       expr_table[expr_idx].quad_index, expr_table[expr_idx].temp);
                printf("  Replacing %s with %s\n", quads[i].result, expr_table[expr_idx].temp);
                
                // Replace with assignment
                strcpy(quads[i].op, "=");
                strcpy(quads[i].arg1, expr_table[expr_idx].temp);
                strcpy(quads[i].arg2, "");
            } else {
                // New expression, add to table
                add_expression(quads[i].op, quads[i].arg1, quads[i].arg2, quads[i].result, i);
            }
        }
    }
    
    printf("\n--- Optimized Quadruples (After CSE) ---\n");
    print_optimized_quadruples();
    
    // Reset for next input
    quad_count = 0;
    expr_count = 0;
}

void print_quadruples() {
    for (int i = 0; i < quad_count; i++) {
        if (strcmp(quads[i].op, "=") == 0) {
            printf("%d: (%s, %s, , %s)\n", i, quads[i].op, quads[i].arg1, quads[i].result);
        } else {
            printf("%d: (%s, %s, %s, %s)\n", i, quads[i].op, quads[i].arg1, 
                   quads[i].arg2, quads[i].result);
        }
    }
}

void print_optimized_quadruples() {
    for (int i = 0; i < quad_count; i++) {
        if (strcmp(quads[i].op, "=") == 0) {
            printf("%d: (%s, %s, , %s)\n", i, quads[i].op, quads[i].arg1, quads[i].result);
        } else {
            printf("%d: (%s, %s, %s, %s)\n", i, quads[i].op, quads[i].arg1, 
                   quads[i].arg2, quads[i].result);
        }
    }
}

int main(int argc, char **argv) {
    printf("Common Sub-expression Elimination Optimizer\n");
    printf("===========================================\n");
    printf("Enter quadruples in format: (op, arg1, arg2, result)\n");
    printf("Example: (+, a, b, t1)\n");
    printf("For assignment: (=, a, , t1)\n");
    printf("Enter one or more quadruples per line, press Enter after each set.\n");
    printf("Press Ctrl+D (Linux/Mac) or Ctrl+Z (Windows) to exit.\n\n");
    
    if (argc > 1) {
        FILE *file = fopen(argv[1], "r");
        if (!file) {
            perror("Error opening file");
            return 1;
        }
        yyin = file;
    }
    
    yyparse();
    
    if (argc > 1) {
        fclose(yyin);
    }
    
    return 0;
}
