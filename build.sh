#!/usr/bin/env bash
# 一键打包脚本（Linux / macOS）
# 用法: bash build.sh
# 产物: yuque_md（可执行文件，复制到脚本目录）
set -e
cd "$(dirname "$0")"

echo "[1/3] 安装依赖"
python3 -m pip install --upgrade pip >/dev/null
python3 -m pip install -r requirements.txt beautifulsoup4 pyinstaller

echo "[2/3] pyinstaller 打包"
pyinstaller --onefile --clean --name yuque_md yuque_md.py

echo "[3/3] 复制到当前目录"
cp -f dist/yuque_md ./yuque_md
chmod +x ./yuque_md

echo "完成! 可执行文件: $(pwd)/yuque_md"
