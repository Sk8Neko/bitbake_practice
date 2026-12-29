#!/bin/bash
# 初期セットアップスクリプト - Jetson Nano用

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
POKY_DIR="${SCRIPT_DIR}/poky"
BUILD_DIR="${SCRIPT_DIR}/build"
DL_DIR="${SCRIPT_DIR}/downloads"
SSTATE_DIR="${SCRIPT_DIR}/sstate-cache"

echo "========================================"
echo "Bitbake Jetson Nano環境 初期化"
echo "========================================"

# ディレクトリ作成
mkdir -p "$POKY_DIR" "$BUILD_DIR" "$DL_DIR" "$SSTATE_DIR"

echo "✓ ディレクトリを作成しました"

# Dockerイメージをビルド
echo ""
echo "Dockerイメージをビルド中..."
docker-compose build

echo ""
echo "========================================"
echo "✓ 環境セットアップが完了しました"
echo ""
echo "次のステップ:"
echo ""
echo "1. コンテナに入る:"
echo "   docker-compose run --rm bitbake /bin/bash"
echo ""
echo "2. Pokyクローン（コンテナ内）:"
echo "   git clone -b langdale https://git.yoctoproject.org/git/poky"
echo ""
echo "3. Jetson Nanoレイヤーを追加（コンテナ内）:"
echo "   cd poky"
echo "   git clone https://github.com/OE4T/meta-tegra.git"
echo ""
echo "4. ビルド環境をセットアップ（コンテナ内）:"
echo "   source oe-init-build-env ../build"
echo ""
echo "5. Jetson Nano用にconf/local.confを設定"
echo "========================================"
