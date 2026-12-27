@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
cd /d "%~dp0"

set "REPO=https://github.com/TTCHAOS-123/NIMBY-Rails.git"

echo ========================================
echo   协作者同步脚本
echo   工作目录：%~dp0
echo ========================================
echo.

if not exist ".git" (
    echo 当前目录尚未关联 Git，正在初始化并连接远程仓库...
    git init -b main
    git remote add origin %REPO%
    git fetch origin main
    if errorlevel 1 (
        echo.
        echo 连接远程仓库失败，请检查网络后重试。
        pause
        exit /b 1
    )
    git reset --mixed origin/main
    git branch --set-upstream-to=origin/main main
    git checkout origin/main -- .gitignore
    echo 已关联远程仓库，并载入仓库的 .gitignore 排除规则。
    echo 注意：接下来会提交当前目录里所有未被 .gitignore 排除的文件，
    echo       请先确认目录中没有不想上传的私人文件。
    echo.
)

echo [1/3] 提交本地改动...
git add -A
git diff --cached --quiet
if errorlevel 1 (
    if "%~1"=="" (
        for /f %%a in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd_HH-mm-ss"') do set "MSG=Doc update %%a"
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
    echo 拉取失败（可能是网络问题或文件冲突），已停止同步。
    echo 冲突时请先手动解决冲突，再重新运行本脚本。
    pause
    exit /b 1
)
echo.

echo [3/3] 推送到 GitHub...
git push origin main
if errorlevel 1 (
    echo.
    echo 推送失败。需要写权限才能推送到这个仓库，请按以下方式之一处理：
    echo   1. 请仓库所有者到 GitHub 仓库 Settings - Collaborators 添加你的账号
    echo   2. 首次推送时按提示登录 GitHub，密码使用 Personal Access Token
    echo   3. 或者 Fork 仓库后通过 Pull Request 提交文档
    pause
    exit /b 1
)
echo.

echo ========================================
echo   同步完成
echo ========================================
pause
