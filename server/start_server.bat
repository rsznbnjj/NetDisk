@echo off
rem ============================================================
rem  NetDisk Server 启动脚本（用相对路径定位 exe，无绝对路径依赖）
rem  前置要求：
rem    1) 已用 Qt Creator 构建出 NetDiskServer.exe
rem       （构建目录名保持默认：Desktop_Qt_<版本>_MinGW_<位>-Debug）
rem    2) Qt 的 bin 目录可被找到：设置环境变量 QTDIR，
rem       或在脚本中把下方默认 Qt 路径改成你自己的
rem ============================================================
set "SCRIPT_DIR=%~dp0"

taskkill /F /IM NetDiskServer.exe >nul 2>&1
timeout /t 2 /nobreak >nul

if "%QTDIR%"=="" set "QTDIR=D:\Qt\5.15.2\mingw81_64"
set "PATH=%QTDIR%\bin;%PATH%"

start "" "%SCRIPT_DIR%build\Desktop_Qt_5_15_2_MinGW_64_bit-Debug\debug\NetDiskServer.exe"
timeout /t 3 /nobreak >nul
netstat -ano | find "8899" >nul
if %errorlevel%==0 (echo [OK] Server running on port 8899) else (echo [FAIL] Check MySQL / config.ini)
pause
