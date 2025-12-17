%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void yyerror(const char *s);
int yylex(void);
extern int yylineno;

#define MAX_QUADS 100
#define MAX_VARS 50

typedef struct {
    char op[10];
    char arg1[20];
    char arg2[20];
    char result[20];
    int is_valid;
} Quadruple;

typedef struct {
    char name[20];
    int value;
    int is_constant;
} Variable;

Quadruple quads[MAX_QUADS];
Quadruple optimized_quads[MAX_QUADS];
Variable var_table[MAX_VARS];
int quad_count = 0;
int opt_quad_count = 0;
int var_count = 0;

void add_quadruple(char *op, char *arg1, char *arg2, char *result);
void print_quadruples();
void print_optimized_quadruples();
void constant_folding();
void constant_propagation();
int is_number(char *str);
int get_var_value(char *var);
void set_var_value(char *var, int value, int is_const);
int get_var_index(char *var);

%}

%union {
    int num;
    char *str;
}

%token <num> NUMBER
%token <str> IDENTIFIER
%token PLUS MINUS MULT DIV ASSIGN COMMA LPAREN RPAREN NEWLINE

%type <str> operand

%%

program:
    | program statement
    ;

statement:
    quad NEWLINE
    | NEWLINE
    ;

quad:
    IDENTIFIER ASSIGN operand PLUS operand {
        add_quadruple("+", $3, $5, $1);
    }
    | IDENTIFIER ASSIGN operand MINUS operand {
        add_quadruple("-", $3, $5, $1);
    }
    | IDENTIFIER ASSIGN operand MULT operand {
        add_quadruple("*", $3, $5, $1);
    }
    | IDENTIFIER ASSIGN operand DIV operand {
        add_quadruple("/", $3, $5, $1);
    }
    | IDENTIFIER ASSIGN operand {
        add_quadruple("=", $3, "", $1);
    }
    ;

operand:
    IDENTIFIER { $$ = $1; }
    | NUMBER {
        char *num_str = (char *)malloc(20);
        sprintf(num_str, "%d", $1);
        $$ = num_str;
    }
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Error at line %d: %s\n", yylineno, s);
}

int is_number(char *str) {
    if (str == NULL || *str == '\0') return 0;
    if (*str == '-' || *str == '+') str++;
    while (*str) {
        if (*str < '0' || *str > '9') return 0;
        str++;
    }
    return 1;
}

int get_var_index(char *var) {
    for (int i = 0; i < var_count; i++) {
        if (strcmp(var_table[i].name, var) == 0) {
            return i;
        }
    }
    return -1;
}

int get_var_value(char *var) {
    int idx = get_var_index(var);
    if (idx != -1 && var_table[idx].is_constant) {
        return var_table[idx].value;
    }
    return 0;
}

void set_var_value(char *var, int value, int is_const) {
    int idx = get_var_index(var);
    if (idx == -1) {
        strcpy(var_table[var_count].name, var);
        var_table[var_count].value = value;
        var_table[var_count].is_constant = is_const;
        var_count++;
    } else {
        var_table[idx].value = value;
        var_table[idx].is_constant = is_const;
    }
}

void add_quadruple(char *op, char *arg1, char *arg2, char *result) {
    if (quad_count >= MAX_QUADS) {
        fprintf(stderr, "Error: Maximum quadruples exceeded\n");
        return;
    }
    
    strcpy(quads[quad_count].op, op);
    strcpy(quads[quad_count].arg1, arg1);
    strcpy(quads[quad_count].arg2, arg2);
    strcpy(quads[quad_count].result, result);
    quads[quad_count].is_valid = 1;
    quad_count++;
}

void constant_folding() {
    for (int i = 0; i < quad_count; i++) {
        if (!quads[i].is_valid) continue;
        
        int arg1_is_num = is_number(quads[i].arg1);
        int arg2_is_num = is_number(quads[i].arg2);
        
        if (strcmp(quads[i].op, "=") == 0) {
            if (arg1_is_num) {
                int val = atoi(quads[i].arg1);
                set_var_value(quads[i].result, val, 1);
            } else {
                int idx = get_var_index(quads[i].arg1);
                if (idx != -1 && var_table[idx].is_constant) {
                    set_var_value(quads[i].result, var_table[idx].value, 1);
                } else {
                    set_var_value(quads[i].result, 0, 0);
                }
            }
        } else if (arg1_is_num && arg2_is_num) {
            int val1 = atoi(quads[i].arg1);
            int val2 = atoi(quads[i].arg2);
            int result_val = 0;
            
            if (strcmp(quads[i].op, "+") == 0) {
                result_val = val1 + val2;
            } else if (strcmp(quads[i].op, "-") == 0) {
                result_val = val1 - val2;
            } else if (strcmp(quads[i].op, "*") == 0) {
                result_val = val1 * val2;
            } else if (strcmp(quads[i].op, "/") == 0) {
                if (val2 != 0) {
                    result_val = val1 / val2;
                } else {
                    fprintf(stderr, "Warning: Division by zero in quadruple %d\n", i);
                    continue;
                }
            }
            
            // Replace with assignment
            strcpy(optimized_quads[opt_quad_count].op, "=");
            sprintf(optimized_quads[opt_quad_count].arg1, "%d", result_val);
            strcpy(optimized_quads[opt_quad_count].arg2, "");
            strcpy(optimized_quads[opt_quad_count].result, quads[i].result);
            optimized_quads[opt_quad_count].is_valid = 1;
            opt_quad_count++;
            
            set_var_value(quads[i].result, result_val, 1);
        } else {
            // Copy as is
            optimized_quads[opt_quad_count] = quads[i];
            opt_quad_count++;
            set_var_value(quads[i].result, 0, 0);
        }
    }
}

void constant_propagation() {
    Quadruple temp_quads[MAX_QUADS];
    int temp_count = 0;
    
    // Multiple passes until no more changes
    int changed = 1;
    int iterations = 0;
    
    while (changed && iterations < 10) {
        changed = 0;
        iterations++;
        temp_count = 0;
        
        for (int i = 0; i < opt_quad_count; i++) {
            temp_quads[temp_count] = optimized_quads[i];
            
            // Propagate constants in arg1
            if (!is_number(optimized_quads[i].arg1) && strlen(optimized_quads[i].arg1) > 0) {
                int idx = get_var_index(optimized_quads[i].arg1);
                if (idx != -1 && var_table[idx].is_constant) {
                    sprintf(temp_quads[temp_count].arg1, "%d", var_table[idx].value);
                    changed = 1;
                }
            }
            
            // Propagate constants in arg2
            if (!is_number(optimized_quads[i].arg2) && strlen(optimized_quads[i].arg2) > 0) {
                int idx = get_var_index(optimized_quads[i].arg2);
                if (idx != -1 && var_table[idx].is_constant) {
                    sprintf(temp_quads[temp_count].arg2, "%d", var_table[idx].value);
                    changed = 1;
                }
            }
            
            temp_count++;
        }
        
        // Copy back
        for (int i = 0; i < temp_count; i++) {
            optimized_quads[i] = temp_quads[i];
        }
        opt_quad_count = temp_count;
        
        // Apply constant folding again on propagated constants
        Quadruple final_quads[MAX_QUADS];
        int final_count = 0;
        
        for (int i = 0; i < opt_quad_count; i++) {
            int arg1_is_num = is_number(optimized_quads[i].arg1);
            int arg2_is_num = is_number(optimized_quads[i].arg2);
            
            if (strcmp(optimized_quads[i].op, "=") != 0 && arg1_is_num && arg2_is_num) {
                int val1 = atoi(optimized_quads[i].arg1);
                int val2 = atoi(optimized_quads[i].arg2);
                int result_val = 0;
                
                if (strcmp(optimized_quads[i].op, "+") == 0) {
                    result_val = val1 + val2;
                } else if (strcmp(optimized_quads[i].op, "-") == 0) {
                    result_val = val1 - val2;
                } else if (strcmp(optimized_quads[i].op, "*") == 0) {
                    result_val = val1 * val2;
                } else if (strcmp(optimized_quads[i].op, "/") == 0) {
                    if (val2 != 0) {
                        result_val = val1 / val2;
                    } else {
                        final_quads[final_count++] = optimized_quads[i];
                        continue;
                    }
                }
                
                strcpy(final_quads[final_count].op, "=");
                sprintf(final_quads[final_count].arg1, "%d", result_val);
                strcpy(final_quads[final_count].arg2, "");
                strcpy(final_quads[final_count].result, optimized_quads[i].result);
                final_quads[final_count].is_valid = 1;
                final_count++;
                
                // Update symbol table with new constant
                set_var_value(optimized_quads[i].result, result_val, 1);
                changed = 1;
            } else {
                final_quads[final_count++] = optimized_quads[i];
            }
        }
        
        for (int i = 0; i < final_count; i++) {
            optimized_quads[i] = final_quads[i];
        }
        opt_quad_count = final_count;
    }
}

void print_quadruples() {
    printf("\n========== Original Quadruples ==========\n");
    printf("%-5s %-10s %-10s %-10s %-10s\n", "No.", "Op", "Arg1", "Arg2", "Result");
    printf("--------------------------------------------------\n");
    for (int i = 0; i < quad_count; i++) {
        if (strlen(quads[i].arg2) > 0) {
            printf("%-5d %-10s %-10s %-10s %-10s\n", 
                   i+1, quads[i].op, quads[i].arg1, quads[i].arg2, quads[i].result);
        } else {
            printf("%-5d %-10s %-10s %-10s %-10s\n", 
                   i+1, quads[i].op, quads[i].arg1, "-", quads[i].result);
        }
    }
}

void print_optimized_quadruples() {
    printf("\n========== Optimized Quadruples ==========\n");
    printf("%-5s %-10s %-10s %-10s %-10s\n", "No.", "Op", "Arg1", "Arg2", "Result");
    printf("--------------------------------------------------\n");
    for (int i = 0; i < opt_quad_count; i++) {
        if (strlen(optimized_quads[i].arg2) > 0) {
            printf("%-5d %-10s %-10s %-10s %-10s\n", 
                   i+1, optimized_quads[i].op, optimized_quads[i].arg1, 
                   optimized_quads[i].arg2, optimized_quads[i].result);
        } else {
            printf("%-5d %-10s %-10s %-10s %-10s\n", 
                   i+1, optimized_quads[i].op, optimized_quads[i].arg1, 
                   "-", optimized_quads[i].result);
        }
    }
}

int main() {
    printf("Enter quadruples (format: result = arg1 op arg2 or result = arg1):\n");
    printf("Example: t1 = 5 + 3\n");
    printf("         t2 = t1 * 2\n");
    printf("Press Ctrl+Z (Windows) or Ctrl+D (Unix) to end input.\n\n");
    
    yyparse();
    
    print_quadruples();
    
    printf("\n========== Applying Optimizations ==========\n");
    constant_folding();
    constant_propagation();
    
    print_optimized_quadruples();
    
    printf("\n========== Optimization Summary ==========\n");
    printf("Original quadruples: %d\n", quad_count);
    printf("Optimized quadruples: %d\n", opt_quad_count);
    printf("Quadruples eliminated: %d\n", quad_count - opt_quad_count);
    
    return 0;
}
