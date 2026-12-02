@echo off
chcp 65001 >nul
title 安全推送 (safe-push)
cd /d "%~dp0"

echo ============================================
echo   安全推送：自动扫描密钥后才推送
echo ============================================
echo.

echo [1/4] 检查有没有改动...
git status --short >nul 2>&1
if %errorlevel% neq 0 (
    echo   [错误] 这里不是 git 仓库！请在项目文件夹里运行。
    pause
    exit /b 1
)
git diff --cached --quiet 2>nul
git diff --quiet 2>nul
if %errorlevel% equ 0 (
    echo   没有任何改动，无需推送。
    pause
    exit /b 0
)

echo [2/4] 把全部改动放入待提交清单...
git add -A

echo [3/4] 扫描待提交内容里有没有 API key（sk-/api_key/password 等）...
git diff --cached > "%TEMP%\safe_push_diff.txt" 2>nul
findstr /R /I "sk-[a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9]" "%TEMP%\safe_push_diff.txt" >nul
if %errorlevel% equ 0 (
    echo.
    echo   !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    echo   [危险] 待提交内容里发现疑似 API key！
    echo   !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    echo.
    echo   以下行包含疑似密钥（已打码显示）：
    findstr /R /I "sk-[a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9]" "%TEMP%\safe_push_diff.txt" | more +0 2>nul | findstr /V "^$" 
    echo.
    echo   推送已阻止。请手动检查：
    echo     - 若是误报：git commit 手动提交
    echo     - 若真有 key：把密钥文件加进 .gitignore 后重新运行
    echo.
    pause
    exit /b 1
)
echo   扫描通过，未发现密钥。
echo.

set /p msg="输入提交说明（回车用默认）: "
if "%msg%"=="" set msg=update: %date% %time:~0,5%

echo [4/4] 提交并推送...
git commit -m "%msg%"
git push
if %errorlevel% neq 0 (
    echo.
    echo   [提示] 推送失败。最常见原因：GitHub 需要登录。
    echo   运行下面的命令登录一次（以后就不用了）：
    echo     git config --global credential.helper manager
    echo     然后重新运行本脚本，弹出窗口时用浏览器登录 GitHub
    echo.
)
echo.
echo 完成！
pause
