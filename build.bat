@ECHO OFF
SETLOCAL ENABLEDELAYEDEXPANSION

TITLE Flutter Build

REM Check for Flutter in PATH early
WHERE flutter >NUL 2>&1
IF ERRORLEVEL 1 (
	ECHO [ERROR] 'flutter' command not found in PATH. Open a Flutter-enabled Developer Command Prompt or add Flutter to PATH.
	PAUSE
	EXIT /B 1
)

ECHO.
ECHO Enter build version identifier (example: 0.5.1-beta). This will be inserted after 'v' in archive filenames.
:askversion
SET /P VERSION=Version: 
IF "%VERSION%"=="" (
	ECHO Version cannot be empty. Please enter a value.
	GOTO :askversion
)
REM Replace spaces with underscores for safety
SET "VERSION=%VERSION: =_%"
ECHO Using version: %VERSION%

ECHO.
ECHO [0/6] Running flutter clean...
CALL flutter clean
IF ERRORLEVEL 1 GOTO :error

ECHO.
ECHO [1/6] Getting Flutter dependencies...
CALL flutter pub get
IF ERRORLEVEL 1 GOTO :error

ECHO.
ECHO [2/6] Running build_runner code generation... SKIP
REM CALL dart run build_runner build --delete-conflicting-outputs
IF ERRORLEVEL 1 GOTO :error

ECHO.
ECHO [3/6] Building Web and Windows in PARALLEL (High Priority)...
REM Clean up any previous status/log files
IF EXIST build_web.status DEL /F /Q build_web.status >NUL 2>&1
IF EXIST build_windows.status DEL /F /Q build_windows.status >NUL 2>&1
REM (No longer generating log files; output will stream in build windows)

REM Ensure debug symbols directory exists for windows
IF NOT EXIST dbg_symbols\windows (
	MKDIR dbg_symbols\windows
)

REM Start both builds concurrently at HIGH priority WITH VERBOSE OUTPUT
START "Web Build" /HIGH cmd /c "(flutter build web --release --wasm --no-tree-shake-icons --verbose) && (echo SUCCESS>build_web.status) || (echo FAIL>build_web.status)"
START "Windows Build" /HIGH cmd /c "(flutter build windows --release --split-debug-info=dbg_symbols\windows --obfuscate --verbose) && (echo SUCCESS>build_windows.status) || (echo FAIL>build_windows.status)"

ECHO Started parallel builds. Monitoring progress...

:wait_builds
IF NOT EXIST build_web.status GOTO wait_continue
IF NOT EXIST build_windows.status GOTO wait_continue
GOTO builds_done

:wait_continue
REM Adjust the sleep duration (seconds) if you want more/less frequent polling
TIMEOUT /T 2 /NOBREAK >NUL
GOTO wait_builds

:builds_done
ECHO.
ECHO Parallel builds finished. Evaluating results...
FIND /I "SUCCESS" build_web.status >NUL 2>&1
IF ERRORLEVEL 1 (
	ECHO [ERROR] Web build failed. Check the 'Web Build' window output above.
	GOTO :error
)
FIND /I "SUCCESS" build_windows.status >NUL 2>&1
IF ERRORLEVEL 1 (
	ECHO [ERROR] Windows build failed. Check the 'Windows Build' window output above.
	GOTO :error
)
ECHO Both builds completed successfully.

ECHO.
ECHO [4/6] Verifying artifacts...
IF NOT EXIST build\web (
	ECHO [ERROR] Web build output directory missing.
	GOTO :error
)
IF NOT EXIST build\windows\x64\runner\Release (
	ECHO [ERROR] Windows build output directory missing.
	GOTO :error
)

ECHO.
ECHO [5/6] Build artifacts created. Preparing archives...
IF NOT EXIST builds (
	MKDIR builds
)

ECHO.
ECHO [6/6] Creating RAR archives (version %VERSION%)...
CALL "C:\Program Files\WinRAR\Rar.exe" a -r -ep1 "builds\%VERSION%_Web.rar" "build\web\*"
CALL "C:\Program Files\WinRAR\Rar.exe" a -r -ep1 "builds\%VERSION%_Win64.rar" "build\windows\x64\runner\Release\*"
IF ERRORLEVEL 1 GOTO :error

REM --------------------
REM Post-build cleanup
REM --------------------
SET CLEAN_OUTPUT=1
IF "%CLEAN_OUTPUT%"=="1" (
	ECHO Performing cleanup of build artifacts (set CLEAN_OUTPUT=0 to skip)
	IF EXIST build_web.status DEL /F /Q build_web.status >NUL 2>&1
	IF EXIST build_windows.status DEL /F /Q build_windows.status >NUL 2>&1
	REM Remove build output directories now that archives are created
	RMDIR /S /Q build\web >NUL 2>&1
	RMDIR /S /Q build\windows >NUL 2>&1
	ECHO Cleanup complete.
)

ECHO DONE.
PAUSE
EXIT /B 0

:error
ECHO.
ECHO ************************************
ECHO BUILD FAILED (errorlevel %ERRORLEVEL%)
ECHO ************************************
ECHO See the scrollback above for details.
PAUSE
EXIT /B %ERRORLEVEL%