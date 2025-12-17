CC = gcc
CFLAGS = -w
LEX = win_flex
YACC = win_bison

all: cse

cse: lex.yy.c cse.tab.c
	$(CC) $(CFLAGS) -o cse.exe lex.yy.c cse.tab.c

cse.tab.c cse.tab.h: cse.y
	$(YACC) -d cse.y

lex.yy.c: cse.l cse.tab.h
	$(LEX) cse.l

clean:
	del /f cse.exe lex.yy.c cse.tab.c cse.tab.h 2>nul

.PHONY: all clean
