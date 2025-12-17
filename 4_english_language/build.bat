@echo off
echo === Building English Language Lexer ===
echo.

echo Step 1: Running Flex (win_flex)...
win_flex assignment3.l
if %ERRORLEVEL% NEQ 0 (
    echo Flex failed!
    pause
    exit /b 1
)
echo Flex completed successfully.
echo.

echo Step 2: Compiling with GCC...
gcc lex.yy.c -o english_lexer.exe
if %ERRORLEVEL% NEQ 0 (
    echo GCC compilation failed!
    pause
    exit /b 1
)
echo Compilation successful!
echo.

echo === Build Complete ===
echo.
echo To run: .\english_lexer.exe
echo Then enter English text (Ctrl+Z to end on Windows)
echo.
pause
