#!/bin/bash
# 環境チェックと Docker ビルドテスト

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

echo "========================================"
echo "Bitbake環境 セットアップチェック"
echo "========================================"
echo ""

# Docker確認
echo "1️⃣  Docker インストール確認..."
if ! command -v docker &> /dev/null; then
    echo "❌ Docker がインストールされていません"
    echo "   https://www.docker.com/products/docker-desktop から インストール"
    exit 1
fi
echo "✓ Docker バージョン: $(docker --version)"
echo ""

# Docker Compose確認
echo "2️⃣  Docker Compose インストール確認..."
if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose がインストールされていません"
    exit 1
fi
echo "✓ Docker Compose バージョン: $(docker-compose --version)"
echo ""

# Git確認
echo "3️⃣  Git インストール確認..."
if ! command -v git &> /dev/null; then
    echo "❌ Git がインストールされていません"
    exit 1
fi
echo "✓ Git バージョン: $(git --version)"
echo ""

# ディレクトリ構造確認
echo "4️⃣  ディレクトリ構造確認..."
required_files=(
    "Dockerfile"
    "docker-compose.yml"
    "QUICKSTART.md"
    "LEARNING_GUIDE.md"
    "meta-custom-template/conf/layer.conf"
    "meta-custom-template/recipes-apps/my-app/my-app_1.0.bb"
)

for file in "${required_files[@]}"; do
    if [ -f "$SCRIPT_DIR/$file" ]; then
        echo "  ✓ $file"
    else
        echo "  ⚠️  $file (見つかりません)"
    fi
done
echo ""

# ディスク容量確認
echo "5️⃣  ディスク容量確認..."
available=$(df "$SCRIPT_DIR" | tail -1 | awk '{print $4}')
available_gb=$((available / 1024 / 1024))
echo "✓ 利用可能な容量: ${available_gb}GB"
if [ "$available_gb" -lt 20 ]; then
    echo "⚠️  警告: 最低20GB推奨（ビルド中に50GB以上必要な場合あり）"
fi
echo ""

# Docker イメージビルドテスト
echo "6️⃣  Docker イメージビルドテスト..."
echo "   (初回は3〜5分かかります)"
echo ""

if docker-compose build; then
    echo ""
    echo "✓ Docker イメージビルド成功"
else
    echo ""
    echo "❌ Docker イメージビルド失敗"
    echo "   以下をチェック:"
    echo "   1. Docker Desktop が起動しているか"
    echo "   2. インターネット接続状況"
    echo "   3. ファイアウォール設定"
    exit 1
fi
echo ""

# コンテナ起動テスト
echo "7️⃣  コンテナ起動テスト..."
if docker-compose run --rm bitbake echo "✓ Container works!"; then
    echo "✓ コンテナ正常起動確認"
else
    echo "❌ コンテナ起動テスト失敗"
    exit 1
fi
echo ""

echo "========================================"
echo "✅ すべてのチェックが完了しました！"
echo ""
echo "次のステップ:"
echo ""
echo "1. コンテナに入る:"
echo "   docker-compose run --rm bitbake /bin/bash"
echo ""
echo "2. Pokyをクローン（コンテナ内）:"
echo "   git clone -b langdale https://git.yoctoproject.org/git/poky"
echo ""
echo "3. 詳細は README.md を参照："
echo "   cat README.md"
echo ""
echo "========================================"
