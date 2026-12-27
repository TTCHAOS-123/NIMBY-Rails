@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
cd /d "%~dp0"

echo ========================================
echo   NIMBY Rails 仓库同步
echo ========================================
echo.

echo [1/3] 检查并提交本地改动...
git add -A
git diff --cached --quiet
if errorlevel 1 (
    if "%~1"=="" (
        for /f %%a in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd_HH-mm-ss"') do set "MSG=Sync %%a"
    ) else (
        set "MSG=%~1"
    )
    echo 提交说明：!MSG!
    git commit -m "!MSG!"
    if errorlevel 1 (
        echo.
        echo 提交失败，已停止同步。
        pause
        exit /b 1
    )
) else (
    echo 没有需要提交的改动。
)
echo.

echo [2/3] 拉取远程更新...
git pull --rebase origin main
if errorlevel 1 (
    echo.
    echo 拉取失败（可能是网络问题或冲突），已停止同步。
    pause
    exit /b 1
)
echo.

echo [3/3] 推送到 GitHub...
git push origin main
if errorlevel 1 (
    echo.
    echo 推送失败，请检查网络或凭据。
    pause
    exit /b 1
)
echo.

echo ========================================
echo   同步完成
echo ========================================
pause
