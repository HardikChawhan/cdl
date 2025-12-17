CC = gcc
CFLAGS = -Wall -g
BISON = win_bison
FLEX = win_flex

TARGET = optimizer.exe
OBJS = lex.yy.o optimizer.tab.o

all: $(TARGET)

$(TARGET): $(OBJS)
	$(CC) $(CFLAGS) -o $(TARGET) $(OBJS)

optimizer.tab.c optimizer.tab.h: optimizer.y
	$(BISON) -d optimizer.y

lex.yy.c: optimizer.l optimizer.tab.h
	$(FLEX) optimizer.l

lex.yy.o: lex.yy.c
	$(CC) $(CFLAGS) -c lex.yy.c

optimizer.tab.o: optimizer.tab.c
	$(CC) $(CFLAGS) -c optimizer.tab.c

clean:
	del /f $(TARGET) $(OBJS) optimizer.tab.c optimizer.tab.h lex.yy.c 2>nul

.PHONY: all clean
