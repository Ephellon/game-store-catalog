@echo off
setlocal EnableDelayedExpansion
REM ============================================================
REM  Auto-updater for metadata + README, one branch per run
REM  Works regardless of current working directory
REM  Usage: update_readme.bat [main|json|jsonl]   (default: main)
REM    Each branch is built in its own git worktree:
REM      main  = this folder                 README.md source,         *.json (MAIN_FORMAT)
REM      json  = ..\game-store-catalog-json  INITIAL_README.md source, *.json
REM      jsonl = ..\game-store-catalog-jsonl README.md source,         *.jsonl
REM    Scripts, README sources and <branch>.gitignore templates live
REM    here only. push_catalog.py <branch> uses the same folders.
REM ============================================================

for /F %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"

REM --- main publishes *.json until 2027-01-31; then set this to jsonl
REM     and switch main.gitignore's catalog rules to match jsonl.gitignore
set "MAIN_FORMAT=json"

REM --- Branch (optional argument, default main)
set "BRANCH=%~1"
if "%BRANCH%"=="" set "BRANCH=main"

REM --- Resolve to this script's directory
set "SCRIPT_DIR=%~dp0"
for %%I in ("%SCRIPT_DIR%.") do set "REPO_NAME=%%~nxI"

if "%BRANCH%"=="main" (
    set "TARGET=%SCRIPT_DIR%."
    set "FORMAT=%MAIN_FORMAT%"
    set "README_SRC=%SCRIPT_DIR%README.md"
) else if "%BRANCH%"=="json" (
    set "TARGET=%SCRIPT_DIR%..\%REPO_NAME%-json"
    set "FORMAT=json"
    set "README_SRC=%SCRIPT_DIR%INITIAL_README.md"
) else if "%BRANCH%"=="jsonl" (
    set "TARGET=%SCRIPT_DIR%..\%REPO_NAME%-jsonl"
    set "FORMAT=jsonl"
    set "README_SRC=%SCRIPT_DIR%README.md"
) else (
    echo %ESC%[91mInvalid branch: "%BRANCH%" ^(expected main, json or jsonl^)%ESC%[0m
    exit /b 1
)
for %%I in ("%TARGET%") do set "TARGET=%%~fI"

pushd "%SCRIPT_DIR%"

REM --- Configurable paths (relative to this script)
set "PYTHON=python"
REM Git for Windows: the first git on PATH is devkitPro's MSYS2 git
set "GIT=C:\Program Files\Git\cmd\git.exe"
set "SCRAPER_OUT=\Users\ephel\Development\store-scraper\out"
set "METADATA_SCRIPT=%SCRIPT_DIR%build_metadata.py"
set "README_SCRIPT=%SCRIPT_DIR%update_readme.py"
set "CLEANUP_SCRIPT=%SCRIPT_DIR%clean_names.py"
set "GITIGNORE_SRC=%SCRIPT_DIR%%BRANCH%.gitignore"
set "METADATA_FILE=%TARGET%\metadata.json"
set "README_FILE=%TARGET%\README.md"

set "JSONL_FLAG="
if "%FORMAT%"=="jsonl" set "JSONL_FLAG=--jsonl"

echo.
echo %ESC%[94mChecking for required files (branch: %BRANCH%, format: %FORMAT%)...%ESC%[0m
echo.
REM --- Sanity checks
if not exist "%SCRAPER_OUT%\" (
    echo %ESC%[91mMissing folder: "%SCRAPER_OUT%"%ESC%[0m
    popd
    exit /b 1
)
for %%F in ("%METADATA_SCRIPT%" "%README_SCRIPT%" "%CLEANUP_SCRIPT%" "%README_SRC%" "%GITIGNORE_SRC%" "%GIT%") do (
    if not exist "%%~F" (
        echo %ESC%[91mMissing file: "%%~F"%ESC%[0m
        popd
        exit /b 1
    )
)
if not exist "%TARGET%\.git" (
    echo %ESC%[91mMissing worktree for %BRANCH%: "%TARGET%"%ESC%[0m
    popd
    exit /b 1
)
set "HEAD_BRANCH="
for /F "delims=" %%b in ('call "%GIT%" -C "%TARGET%" rev-parse --abbrev-ref HEAD') do set "HEAD_BRANCH=%%b"
if /I not "%HEAD_BRANCH%"=="%BRANCH%" (
    echo %ESC%[91m"%TARGET%" has "%HEAD_BRANCH%" checked out, not "%BRANCH%"%ESC%[0m
    popd
    exit /b 1
)

echo.
echo %ESC%[92m[1/5] Copying scraper output into "%TARGET%"%ESC%[0m
REM /E copies real files and never deletes from the destination.
REM Never use /MIR here: it deletes everything not in out\ (.git, scripts).
REM robocopy: 0-7 = success (1 = files copied), 8+ = failure
robocopy "%SCRAPER_OUT%" "%TARGET%" /E /NFL /NDL /NJH /NP
if errorlevel 8 (
    echo %ESC%[91mCopy failed%ESC%[0m
    popd
    exit /b 1
)
REM --- xbox-console and xbox-pc mirror out\xbox (they used to be junctions to it)
for %%D in (xbox-console xbox-pc) do (
    robocopy "%SCRAPER_OUT%\xbox" "%TARGET%\%%D" /E /NFL /NDL /NJH /NJS /NP >nul
    if errorlevel 8 (
        echo %ESC%[91mCopy to %%D failed%ESC%[0m
        popd
        exit /b 1
    )
)

echo.
echo %ESC%[92m[2/5] Cleaning names in JSON files (format: %FORMAT%)%ESC%[0m
"%PYTHON%" "%CLEANUP_SCRIPT%" -r "%TARGET%" %JSONL_FLAG%
if errorlevel 1 (
    echo %ESC%[91mName cleanup failed%ESC%[0m
    popd
    exit /b 1
)

echo.
echo %ESC%[92m[3/5] Building metadata.json%ESC%[0m
"%PYTHON%" "%METADATA_SCRIPT%" -r "%TARGET%" -o "%METADATA_FILE%"
if errorlevel 1 (
    echo %ESC%[91mMetadata build failed%ESC%[0m
    popd
    exit /b 1
)

echo.
echo %ESC%[92m[4/5] Updating README markers (branch: %BRANCH%)%ESC%[0m
"%PYTHON%" "%README_SCRIPT%" "%README_SRC%" -o "%README_FILE%" -v "%METADATA_FILE%" -f --warn-missing --sync-branch %BRANCH% --catalog-format %FORMAT%
if errorlevel 1 (
    echo %ESC%[91mREADME update failed%ESC%[0m
    popd
    exit /b 1
)

echo.
echo %ESC%[92m[5/5] Applying %BRANCH%.gitignore%ESC%[0m
copy /Y "%GITIGNORE_SRC%" "%TARGET%\.gitignore" >nul
if errorlevel 1 (
    echo %ESC%[91mCopying %BRANCH%.gitignore failed%ESC%[0m
    popd
    exit /b 1
)
REM INITIAL_README.md is main's template for the json README; never publish it elsewhere
if /I not "%BRANCH%"=="main" if exist "%TARGET%\INITIAL_README.md" del /Q "%TARGET%\INITIAL_README.md"

echo.
echo %ESC%[92mAll updates complete (branch: %BRANCH%)%ESC%[0m
popd
endlocal
exit /b 0
