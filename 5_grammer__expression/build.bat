@echo off
echo === Building Expression Grammar Parser ===
echo.

echo Step 1: Running Bison (win_bison)...
win_bison -d cal.y
if %ERRORLEVEL% NEQ 0 (
    echo Bison failed!
    pause
    exit /b 1
)
echo Bison completed successfully.
echo.

echo Step 2: Running Flex (win_flex)...
win_flex cal.l
if %ERRORLEVEL% NEQ 0 (
    echo Flex failed!
    pause
    exit /b 1
)
echo Flex completed successfully.
echo.

echo Step 3: Compiling with GCC...
gcc cal.tab.c lex.yy.c -o calculator.exe
if %ERRORLEVEL% NEQ 0 (
    echo GCC compilation failed!
    pause
    exit /b 1
)
echo Compilation successful!
echo.

echo === Build Complete ===
echo.
echo To run: .\calculator.exe
echo Enter arithmetic expressions (press Enter after each)
echo Example: 3 + 4 * 2
echo Press Ctrl+Z then Enter to exit
echo.
pause
