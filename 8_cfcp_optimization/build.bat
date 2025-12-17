@echo off
echo === Building Constant Folding and Propagation Optimizer ===
echo.

echo Step 1: Running Bison (win_bison)...
win_bison -d optimizer.y
if %ERRORLEVEL% NEQ 0 (
    echo Bison failed!
    pause
    exit /b 1
)
echo Bison completed successfully.
echo.

echo Step 2: Running Flex (win_flex)...
win_flex optimizer.l
if %ERRORLEVEL% NEQ 0 (
    echo Flex failed!
    pause
    exit /b 1
)
echo Flex completed successfully.
echo.

echo Step 3: Compiling with GCC...
gcc -o optimizer.exe optimizer.tab.c lex.yy.c -w
if %ERRORLEVEL% NEQ 0 (
    echo GCC compilation failed!
    pause
    exit /b 1
)
echo Compilation successful!
echo.

echo === Build Complete ===
echo.
echo To run interactively: .\optimizer.exe
echo To run with input file: Get-Content input.txt ^| .\optimizer.exe
echo.
pause
