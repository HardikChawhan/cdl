@echo off
echo === Building C Language Lexical Analyzer ===
echo.

echo Step 1: Running Flex (win_flex)...
win_flex assignment2.l
if %ERRORLEVEL% NEQ 0 (
    echo Flex failed!
    pause
    exit /b 1
)
echo Flex completed successfully.
echo.

echo Step 2: Compiling with GCC...
gcc lex.yy.c -o c_lexer.exe
if %ERRORLEVEL% NEQ 0 (
    echo GCC compilation failed!
    pause
    exit /b 1
)
echo Compilation successful!
echo.

echo === Build Complete ===
echo.
echo To run: .\c_lexer.exe [filename]
echo Example: .\c_lexer.exe ass2.c
echo.
pause
