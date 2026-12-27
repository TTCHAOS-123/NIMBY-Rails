@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
cd /d "%~dp0"

set "PREFIX=Sync"
set "SEL="
set "MSG="
set "ARG=%~1"

if defined ARG (
    if "!ARG!"=="1" set "SEL=1"
    if "!ARG!"=="2" set "SEL=2"
    if "!ARG!"=="3" set "SEL=3"
    if "!ARG!"=="4" set "SEL=4"
    if "!ARG!"=="5" set "SEL=5"
    if not defined SEL (
        set "MSG=!ARG!"
        set "SEL=4"
    )
) else (
    goto :MENU
)
goto :RUN

:MENU
echo ========================================
echo   NIMBY Rails 仓库同步
echo   工作目录：%~dp0
echo ========================================
echo.
echo   1. 仅提交本地改动（不联网）
echo   2. 仅拉取远程更新
echo   3. 仅推送到 GitHub
echo   4. 完整同步（提交 + 拉取 + 推送）
echo   5. 退出
echo.
set /p "SEL=请选择 [1-5]："
echo.

:RUN
if "!SEL!"=="1" goto :OPT_COMMIT
if "!SEL!"=="2" goto :OPT_PULL
if "!SEL!"=="3" goto :OPT_PUSH
if "!SEL!"=="4" goto :OPT_ALL
if "!SEL!"=="5" goto :DONE
echo 无效选择，请重新输入。
set "SEL="
goto :MENU

:OPT_COMMIT
call :COMMIT
goto :DONE

:OPT_PULL
call :PULL
goto :DONE

:OPT_PUSH
call :PUSH
goto :DONE

:OPT_ALL
call :COMMIT
if errorlevel 1 goto :DONE
call :PULL
if errorlevel 1 goto :DONE
call :PUSH
goto :DONE

:COMMIT
echo [提交] 检查本地改动...
git add -A
git diff --cached --quiet
if errorlevel 1 (
    if not defined MSG (
        for /f %%a in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd_HH-mm-ss"') do set "MSG=!PREFIX! %%a"
    )
    echo 提交说明：!MSG!
    git commit -m "!MSG!"
    if errorlevel 1 (
        echo.
        echo 提交失败，未执行后续操作。
        exit /b 1
    )
) else (
    echo 没有需要提交的改动。
)
echo.
exit /b 0

:PULL
echo [拉取] 获取远程更新...
set "STASHED=0"
git status --porcelain | findstr /r "." >nul
if not errorlevel 1 (
    echo 检测到未提交改动，先临时保存，拉取后自动恢复...
    git stash push -u -m "sync-auto-stash" >nul
    if not errorlevel 1 set "STASHED=1"
)
git pull --rebase origin main
set "PULLERR=!ERRORLEVEL!"
if "!STASHED!"=="1" (
    echo 恢复本地改动...
    git stash pop
    if errorlevel 1 (
        echo 注意：恢复时发生冲突，请手动解决；暂存的改动仍在 stash 中。
    )
)
if not "!PULLERR!"=="0" (
    echo.
    echo 拉取失败（可能是网络问题或文件冲突），未执行后续操作。
    echo 冲突时请先手动解决，再重新运行本脚本。
    exit /b 1
)
echo.
exit /b 0

:PUSH
echo [推送] 上传到 GitHub...
git push origin main
if errorlevel 1 (
    echo.
    echo 推送失败，请检查网络或凭据。
    exit /b 1
)
echo.
exit /b 0

:DONE
echo ========================================
echo   操作结束
echo ========================================
pause
exit /b 0
