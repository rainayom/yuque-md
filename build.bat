@echo off
rem 一键打包脚本（Windows）：双击运行即可，自动安装依赖并生成 yuque_md.exe
rem 产物: dist\yuque_md.exe，并复制到本脚本目录
chcp 65001 >nul
setlocal
cd /d "%~dp0"

echo [1/3] 安装依赖
python -m pip install --upgrade pip
python -m pip install -r requirements.txt beautifulsoup4 pyinstaller
if errorlevel 1 goto :err

echo [2/3] pyinstaller 打包
pyinstaller --onefile --clean --name yuque_md yuque_md.py
if errorlevel 1 goto :err

echo [3/3] 复制 exe 到当前目录
copy /Y "dist\yuque_md.exe" "%~dp0yuque_md.exe" >nul

echo.
echo ============================================
echo 完成! exe 位置: %~dp0yuque_md.exe
echo 双击运行，或命令行: yuque_md.exe [网址] [输出目录]
echo ============================================
pause
goto :eof

:err
echo.
echo 打包失败，请查看上方报错（需先安装 Python 3.8+ 并勾选 Add to PATH）。
pause
