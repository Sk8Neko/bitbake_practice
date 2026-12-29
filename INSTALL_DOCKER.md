# macOS に Docker Desktop をインストールする

## 📥 インストール手順

### 1. Docker Desktop for Mac をダウンロード

**Apple Silicon（M1/M2/M3など）の場合:**
- https://docs.docker.com/desktop/install/mac-install/ から **Apple Silicon** 版をダウンロード

**Intel Macの場合:**
- https://docs.docker.com/desktop/install/mac-install/ から **Intel Chip** 版をダウンロード

### 2. インストール

1. ダウンロードした `Docker.dmg` をダブルクリック
2. Docker アイコンを Applications フォルダにドラッグ
3. Applications フォルダから Docker を起動
4. パスワードを入力してインストール完了

### 3. 動作確認

```bash
# ターミナルで確認
docker --version
docker-compose --version
```

```bash
# Docker が正常に動作しているか確認
docker run hello-world
```

---

## 🚀 Bitbake環境セットアップ手順（Docker 後）

### Step 1: 環境チェック実行

```bash
cd /Users/wakataka/work/pra_bitbake
chmod +x check-env.sh
./check-env.sh
```

### Step 2: Docker イメージビルド

```bash
./setup.sh
```

### Step 3: Poky と Jetson レイヤーをセットアップ

```bash
docker-compose run --rm bitbake /bin/bash
```

**コンテナ内で:**
```bash
# Pokyクローン
git clone -b langdale https://git.yoctoproject.org/git/poky
cd poky

# Jetson Nanoレイヤー追加
git clone https://github.com/OE4T/meta-tegra.git

# ビルド環境初期化
source oe-init-build-env ../build

# 設定ファイルコピー
cp ../../local.conf.sample conf/local.conf
cp ../../bblayers.conf.sample conf/bblayers.conf

# テストビルド
bitbake core-image-minimal
```

---

## 🔧 Docker Desktop の設定推奨値

1. **メモリ**: 8GB以上（推奨: 16GB）
   - Docker Desktop 設定 → Resources → Memory

2. **CPU**: 4コア以上（推奨: 全コア）
   - Docker Desktop 設定 → Resources → CPUs

3. **ディスク**: 100GB 以上の空き容量
   - Bitbake ビルドは 50GB以上必要な場合あり

4. **ファイル共有**:
   - File Sharing で `/Users/wakataka/work/pra_bitbake` を追加

---

## 📱 M1/M2/M3 Mac での注意点

### Rosetta 互換性モード

ほとんどのパッケージは ARM64 ネイティブで動作しますが、問題が発生する場合：

```bash
# Dockerfile の FROM行を変更
# FROM ubuntu:20.04
# ↓
# FROM --platform=linux/amd64 ubuntu:20.04
```

ただし、Jetson Nano（ARM）向けのクロスビルドなので、通常は問題ありません。

---

## 🐛 トラブルシューティング

### Docker Desktop が起動しない

```bash
# Docker Daemonを再起動
killall Docker
open /Applications/Docker.app
```

### メモリ不足エラー

```bash
# Docker メモリ制限を増やす
# Docker Desktop 設定 → Resources → Memory を増やす（推奨: 16GB）
```

### ディスク容量不足

```bash
# Dockerキャッシュをクリア
docker system prune -a

# 未使用のイメージ削除
docker image prune -a
```

### インターネット接続エラー

```bash
# プロキシ設定が必要な場合
# Docker Desktop 設定 → Proxies で設定
```

### Git 認証エラー

Pokyをクローンできない場合は、Git の認証設定を確認：

```bash
# コンテナ内で
git config --global user.email "you@example.com"
git config --global user.name "Your Name"
```

SSH を使う場合、ホスト側の SSH キーをコンテナに共有：

```bash
# docker-compose.yml を編集
volumes:
  - ~/.ssh:/home/bitbake/.ssh:ro
```

---

## 📊 推奨スペック

| 項目 | 最小 | 推奨 | 最高 |
|------|------|------|------|
| メモリ | 4GB | 16GB | 32GB |
| CPU | 2コア | 4コア | 8コア以上 |
| ストレージ | 50GB | 100GB | 200GB以上 |

---

## ✅ インストール完了チェック

```bash
# 1. Docker確認
docker --version

# 2. Docker Compose確認
docker-compose --version

# 3. ファイル確認
ls -la /Users/wakataka/work/pra_bitbake/

# 4. 環境チェック実行
cd /Users/wakataka/work/pra_bitbake
./check-env.sh
```

---

すべてが完了したら、**README.md** と **LEARNING_GUIDE.md** を参照して学習を開始できます！

**Happy Embedded Development! 🚀**
