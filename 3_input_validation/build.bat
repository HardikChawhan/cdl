@echo off
echo === Building Input Validation Lexer ===
echo.

echo Step 1: Running Flex (win_flex)...
win_flex assignment1.l
if %ERRORLEVEL% NEQ 0 (
    echo Flex failed!
    pause
    exit /b 1
)
echo Flex completed successfully.
echo.

echo Step 2: Compiling with GCC...
gcc lex.yy.c -o input_validator.exe
if %ERRORLEVEL% NEQ 0 (
    echo GCC compilation failed!
    pause
    exit /b 1
)
echo Compilation successful!
echo.

echo === Build Complete ===
echo.
echo To run: .\input_validator.exe
echo Then enter input (Ctrl+Z to end on Windows)
echo.
pause
