# Jetson Nano用Docker Bitbake クイックスタートガイド

## 環境構築手順

### 1. 初期化スクリプトを実行

```bash
chmod +x setup.sh
./setup.sh
```

### 2. コンテナに入る

```bash
docker-compose run --rm bitbake /bin/bash
```

### 3. Pokyリポジトリをクローン（コンテナ内）

```bash
# Langdale バージョンをクローン（2023年4月時点の推奨版）
git clone -b langdale https://git.yoctoproject.org/git/poky
cd poky
```

### 4. Jetson Nano対応メタレイヤーをクローン（コンテナ内）

```bash
# OE4Tの meta-tegra レイヤーをクローン
git clone https://github.com/OE4T/meta-tegra.git

# または特定のブランチ
git clone -b dunfell https://github.com/OE4T/meta-tegra.git
```

### 5. ビルド環境をセットアップ（コンテナ内）

```bash
# ビルドディレクトリを初期化
source oe-init-build-env ../build
```

これで以下が自動生成されます:
- `conf/local.conf`
- `conf/bblayers.conf`

### 6. 設定ファイルを編集（コンテナ内）

```bash
# サンプルコンフィグをコピー
cp ../../local.conf.sample conf/local.conf
cp ../../bblayers.conf.sample conf/bblayers.conf
```

または手動編集:

```bash
# local.confを編集
nano conf/local.conf
# または vi conf/local.conf

# bblayers.confを編集
nano conf/bblayers.conf
```

**重要な設定ポイント:**

- `MACHINE = "jetson-nano"` - ターゲットマシン
- `DISTRO = "poky"` - ディストリビューション
- `BB_NUMBER_THREADS` - ビルドスレッド数（4推奨）
- `PARALLEL_MAKE` - 並列メイクジョブ数（-j 4推奨）

### 7. ビルドを実行

```bash
# 最小限のイメージをビルド（テスト用）
bitbake core-image-minimal

# またはフルイメージ（15〜30分かかる可能性）
bitbake core-image-full-cmdline
```

### 8. ビルド結果を確認

```bash
# イメージの生成場所
ls tmp/deploy/images/jetson-nano/
```

## 設定の詳細

### MACHINE 設定
Jetson Nanoの各バリアント:
- `jetson-nano` - 標準版（推奨）
- `jetson-nano-devkit` - 開発キット版
- `jetson-orin-nano` - Orin Nano版

### DISTRO 設定
- `poky` - Yoctoプロジェクト標準
- `poky-tiny` - 最小限（リソース制限環境向け）

### よく使われるイメージレシピ
- `core-image-minimal` - 最小限（テスト用）
- `core-image-base` - ベースシステム
- `core-image-full-cmdline` - フルコマンドライン環境
- `core-image-weston` - Westonデスクトップ環境含む

## トラブルシューティング

### ビルドが遅い場合
```bash
# local.confを編集して並列数を増やす
BB_NUMBER_THREADS = "8"
PARALLEL_MAKE = "-j 8"
```

### キャッシュをクリア
```bash
# ビルドディレクトリのキャッシュをクリア
rm -rf tmp sstate-cache*
```

### 特定のパッケージだけをビルド
```bash
bitbake virtual/kernel  # カーネルのみ
bitbake u-boot          # ブートローダーのみ
```

## 次のステップ

1. **カスタムレシピの追加**: meta-custom層を作成
2. **カスタムディストロの作成**: 独自のディストロ設定
3. **イメージへのパッケージ追加**: local.confの`IMAGE_INSTALL`を編集
4. **マイコンボードへの書き込み**: SDカード/eMMCに書き込み

## 参考リンク

- Yocto Project: https://www.yoctoproject.org/
- OE4T meta-tegra: https://github.com/OE4T/meta-tegra
- Bitbake Manual: https://docs.yoctoproject.org/bitbake/

---

**作成日**: 2026-12-27
**対象**: Jetson Nano / Docker環境
