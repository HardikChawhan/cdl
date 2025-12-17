@echo off
echo === Building While Statement Syntax Checker ===
echo.

echo Step 1: Running Bison (win_bison)...
win_bison -d while_syntax.y
if %ERRORLEVEL% NEQ 0 (
    echo Bison failed!
    pause
    exit /b 1
)
echo Bison completed successfully.
echo.

echo Step 2: Running Flex (win_flex)...
win_flex while_syntax.l
if %ERRORLEVEL% NEQ 0 (
    echo Flex failed!
    pause
    exit /b 1
)
echo Flex completed successfully.
echo.

echo Step 3: Compiling with GCC...
gcc -o while_syntax.exe lex.yy.c while_syntax.tab.c "-Wl,--allow-multiple-definition"
if %ERRORLEVEL% NEQ 0 (
    echo GCC compilation failed!
    pause
    exit /b 1
)
echo Compilation successful!
echo.

echo === Build Complete ===
echo.
echo Running test with test_while.c...
echo ================================
.\while_syntax.exe test_while.c
echo.
pause
