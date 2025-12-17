@echo off
echo === Building CSE Optimizer ===
echo.

echo Step 1: Generating parser with Bison (win_bison)...
win_bison -d cse.y
if %ERRORLEVEL% NEQ 0 (
    echo Error: Bison failed
    pause
    exit /b 1
)
echo Bison completed successfully.
echo.

echo Step 2: Generating lexer with Flex (win_flex)...
win_flex cse.l
if %ERRORLEVEL% NEQ 0 (
    echo Error: Flex failed
    pause
    exit /b 1
)
echo Flex completed successfully.
echo.

echo Step 3: Compiling with GCC...
gcc -o cse.exe lex.yy.c cse.tab.c -w
if %ERRORLEVEL% NEQ 0 (
    echo Error: GCC compilation failed
    pause
    exit /b 1
)
echo Compilation successful!
echo.

echo === Build Complete ===
echo.
echo To run interactively: .\cse.exe
echo To run with input file: .\cse.exe input.txt
echo.
pause
