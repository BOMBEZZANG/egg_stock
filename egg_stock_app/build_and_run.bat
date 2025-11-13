@echo off
echo ====================================
echo EGG Stock App - Build and Run
echo ====================================
echo.

echo Step 1: Generating Freezed code...
call flutter pub run build_runner build --delete-conflicting-outputs

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo ERROR: Code generation failed!
    pause
    exit /b 1
)

echo.
echo Step 2: Running the app...
call flutter run

pause
