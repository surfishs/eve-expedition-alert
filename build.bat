@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo === 打包 远征提示器.exe ===

if not exist "expedition_alert.py" (
  echo 找不到 expedition_alert.py，请在仓库根目录运行本脚本
  pause
  exit /b 1
)
if not exist "提醒音.wav" (
  echo 缺少 提醒音.wav（默认提示音），无法继续
  pause
  exit /b 1
)

rem ---- 挑一个装了 PyInstaller 的解释器 ----
rem PATH 上的 python 未必是它。可用环境变量覆盖，例如：set PYTHON=py -3.10
if not defined PYTHON set "PYTHON=python"
set "PY=%PYTHON%"
%PY% -c "import PyInstaller" >nul 2>&1
if errorlevel 1 if /i "%PYTHON%"=="python" set "PY=py -3.10"
%PY% -c "import PyInstaller" >nul 2>&1
if errorlevel 1 (
  echo 没有找到可用的 PyInstaller。
  echo 请先执行：pip install -r requirements.txt
  echo 或用 set PYTHON=python完整路径 指定一个已装 PyInstaller 的解释器
  pause
  exit /b 1
)
echo 使用解释器：%PY%

%PY% -m PyInstaller --noconfirm --clean --onefile --noconsole ^
  --name 远征提示器 ^
  --icon "icons\提醒器图标.ico" ^
  --distpath dist --workpath build --specpath . ^
  --exclude-module numpy --exclude-module matplotlib --exclude-module pandas ^
  --exclude-module scipy --exclude-module tkinter.test ^
  --hidden-import pystray._win32 ^
  expedition_alert.py
if errorlevel 1 (
  echo 打包失败
  pause
  exit /b 1
)

echo.
echo === 拷贝外部资源到 dist ===
copy /y "提醒音.wav" dist\ >nul
if errorlevel 1 goto :copyfail
if exist "config.json" (
  copy /y "config.json" dist\ >nul
) else (
  echo   未找到 config.json，改用 config.example.json 作为初始配置
  copy /y "config.example.json" dist\config.json >nul
  if errorlevel 1 goto :copyfail
)

echo 完成：dist\远征提示器.exe
echo 提示：图标已 base64 内嵌进代码，dist 目录无需额外图标文件
pause
exit /b 0

:copyfail
echo 资源拷贝失败，请检查文件是否齐全
pause
exit /b 1
