%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int line_num;
extern FILE *yyin;

void yyerror(const char *s);
int yylex(void);

typedef enum {
    OBJECT_TYPE,
    ARRAY_TYPE,
    STRING_TYPE,
    NUMBER_TYPE,
    INTEGER_TYPE,
    BOOLEAN_TYPE,
    NULL_TYPE
} VALUE_TYPE;

typedef struct value_type {
    VALUE_TYPE type;
    void *data;
} value_type;

typedef struct member_type {
    char *name;
    struct value_type *value;
} member_type;

typedef struct list_node {
    void *data;
    struct list_node *next;
} list_node;

typedef struct {
    list_node *head;
    list_node *tail;
    int size;
} List;

value_type *json_root = NULL;

// Function prototypes
List* new_list();
void list_add(List *list, void *data);
value_type* new_value_object(List *members);
value_type* new_value_array(List *elements);
value_type* new_value_string(char *str);
value_type* new_value_integer(int i);
value_type* new_value_float(float f);
value_type* new_value_boolean(int b);
value_type* new_value_null();
member_type* new_member(char *name, value_type *val);
void print_json(value_type *value);
char* strip_quotes(char *str);
%}

%union {
    char *string;
    float decimal;
    int integer;
    struct value_type *v;
    struct member_type *memb;
    struct List *list;
}

%token LCURLY RCURLY LBRAC RBRAC COMMA COLON
%token VTRUE VFALSE VNULL
%token <string> STRING
%token <decimal> NUMBER_FLOAT
%token <integer> NUMBER_INTEGER

%type <v> value object array json element
%type <memb> member
%type <list> members elements

%start json

%%

json:
    /* empty */         { $$ = NULL; json_root = $$; }
    | value             { $$ = $1; json_root = $$; }
    ;

value:
    object              { $$ = $1; }
    | array             { $$ = $1; }
    | STRING            { $$ = new_value_string($1); }
    | NUMBER_FLOAT      { $$ = new_value_float($1); }
    | NUMBER_INTEGER    { $$ = new_value_integer($1); }
    | VTRUE             { $$ = new_value_boolean(1); }
    | VFALSE            { $$ = new_value_boolean(0); }
    | VNULL             { $$ = new_value_null(); }
    ;

object:
    LCURLY RCURLY       { $$ = new_value_object(NULL); }
    | LCURLY members RCURLY { $$ = new_value_object($2); }
    ;

members:
    member              { 
                          $$ = new_list(); 
                          list_add($$, $1); 
                        }
    | members COMMA member { 
                          list_add($1, $3); 
                          $$ = $1; 
                        }
    ;

member:
    STRING COLON value  { $$ = new_member($1, $3); }
    ;

array:
    LBRAC RBRAC         { $$ = new_value_array(NULL); }
    | LBRAC elements RBRAC { $$ = new_value_array($2); }
    ;

elements:
    element             { 
                          $$ = new_list(); 
                          list_add($$, $1); 
                        }
    | elements COMMA element { 
                          list_add($1, $3); 
                          $$ = $1; 
                        }
    ;

element:
    value               { $$ = $1; }
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Parse error at line %d: %s\n", line_num, s);
}

// List implementation
List* new_list() {
    List *list = (List*)malloc(sizeof(List));
    list->head = NULL;
    list->tail = NULL;
    list->size = 0;
    return list;
}

void list_add(List *list, void *data) {
    list_node *node = (list_node*)malloc(sizeof(list_node));
    node->data = data;
    node->next = NULL;
    
    if (list->tail == NULL) {
        list->head = node;
        list->tail = node;
    } else {
        list->tail->next = node;
        list->tail = node;
    }
    list->size++;
}

// AST creation functions
value_type* new_value_object(List *members) {
    value_type *v = (value_type*)malloc(sizeof(value_type));
    v->type = OBJECT_TYPE;
    v->data = members;
    return v;
}

value_type* new_value_array(List *elements) {
    value_type *v = (value_type*)malloc(sizeof(value_type));
    v->type = ARRAY_TYPE;
    v->data = elements;
    return v;
}

char* strip_quotes(char *str) {
    int len = strlen(str);
    char *result = (char*)malloc(len - 1);
    strncpy(result, str + 1, len - 2);
    result[len - 2] = '\0';
    return result;
}

value_type* new_value_string(char *str) {
    value_type *v = (value_type*)malloc(sizeof(value_type));
    v->type = STRING_TYPE;
    v->data = strip_quotes(str);
    free(str);
    return v;
}

value_type* new_value_integer(int i) {
    value_type *v = (value_type*)malloc(sizeof(value_type));
    int *ii = (int*)malloc(sizeof(int));
    *ii = i;
    v->type = INTEGER_TYPE;
    v->data = ii;
    return v;
}

value_type* new_value_float(float f) {
    value_type *v = (value_type*)malloc(sizeof(value_type));
    float *ff = (float*)malloc(sizeof(float));
    *ff = f;
    v->type = NUMBER_TYPE;
    v->data = ff;
    return v;
}

value_type* new_value_boolean(int b) {
    value_type *v = (value_type*)malloc(sizeof(value_type));
    int *bb = (int*)malloc(sizeof(int));
    *bb = b;
    v->type = BOOLEAN_TYPE;
    v->data = bb;
    return v;
}

value_type* new_value_null() {
    value_type *v = (value_type*)malloc(sizeof(value_type));
    v->type = NULL_TYPE;
    v->data = NULL;
    return v;
}

member_type* new_member(char *name, value_type *val) {
    member_type *m = (member_type*)malloc(sizeof(member_type));
    m->name = strip_quotes(name);
    m->value = val;
    free(name);
    return m;
}

// Print JSON AST
void print_json(value_type *value) {
    if (value == NULL) {
        printf("(empty)");
        return;
    }
    
    List *list;
    list_node *node;
    member_type *member;
    int first;
    
    switch(value->type) {
        case OBJECT_TYPE:
            list = (List*)value->data;
            printf("{");
            if (list != NULL) {
                node = list->head;
                first = 1;
                while (node != NULL) {
                    if (!first) printf(", ");
                    member = (member_type*)node->data;
                    printf("\"%s\": ", member->name);
                    print_json(member->value);
                    node = node->next;
                    first = 0;
                }
            }
            printf("}");
            break;
            
        case ARRAY_TYPE:
            list = (List*)value->data;
            printf("[");
            if (list != NULL) {
                node = list->head;
                first = 1;
                while (node != NULL) {
                    if (!first) printf(", ");
                    print_json((value_type*)node->data);
                    node = node->next;
                    first = 0;
                }
            }
            printf("]");
            break;
            
        case STRING_TYPE:
            printf("\"%s\"", (char*)value->data);
            break;
            
        case INTEGER_TYPE:
            printf("%d", *(int*)value->data);
            break;
            
        case NUMBER_TYPE:
            printf("%f", *(float*)value->data);
            break;
            
        case BOOLEAN_TYPE:
            printf("%s", *(int*)value->data ? "true" : "false");
            break;
            
        case NULL_TYPE:
            printf("null");
            break;
    }
}

int main(int argc, char **argv) {
    FILE *file;
    
    if (argc > 1) {
        file = fopen(argv[1], "r");
        if (!file) {
            perror("Error opening file");
            return 1;
        }
        yyin = file;
    } else {
        yyin = stdin;
    }
    
    printf("Parsing JSON...\n");
    int result = yyparse();
    
    if (result == 0) {
        printf("Parse successful!\n");
        if (json_root) {
            printf("JSON content: ");
            print_json(json_root);
            printf("\n");
        }
    } else {
        printf("Parse failed!\n");
    }
    
    if (argc > 1) {
        fclose(file);
    }
    
    return result;
}
