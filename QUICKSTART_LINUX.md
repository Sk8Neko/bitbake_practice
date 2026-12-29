# Linux 環境での Bitbake ビルド（推奨）

macOS の Docker 制限を回避し、実際にビルドを実行するための Linux 環境セットアップガイドです。

## 前提条件

- **メモリ**: 8GB 以上（推奨 16GB）
- **ディスク空き容量**: 50GB 以上
- **CPU**: 4コア以上（推奨 8コア）
- **Linux OS**: Ubuntu 20.04 以上（推奨）

## セットアップ方法

### オプション A: Windows 11 での WSL2 を使用（✅ 最も推奨）

#### Step 1: WSL2 をインストール

```powershell
# Windows PowerShell (管理者権限)
wsl --install
wsl --set-default-version 2

# Ubuntu 20.04 をインストール
wsl --install -d Ubuntu-20.04

# WSL2 内のメモリ制限を設定
# C:\Users\<username>\.wslconfig ファイルを作成:
[wsl2]
memory=8GB
processors=4
swap=2GB
```

#### Step 2: WSL2 内で環境構築

```bash
# WSL2 ターミナルを開く
wsl

# リポジトリをクローン
cd ~
git clone <repository_url>
cd pra_bitbake

# Docker をインストール（WSL2 内）
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# 現在のユーザーを docker グループに追加
sudo usermod -aG docker $USER
newgrp docker

# Docker Compose をインストール
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# 環境構築スクリプトを実行
bash setup.sh
```

#### Step 3: ビルド実行

```bash
cd /path/to/pra_bitbake

# Docker イメージをビルド
docker compose build

# Bitbake でイメージをビルド（✅ WSL2 では Unix socket が正常に動作）
docker compose run --rm bitbake bash -c '
  cd /home/bitbake/build
  source /home/bitbake/poky/oe-init-build-env . >/dev/null 2>&1
  bitbake core-image-minimal
'

# ビルド完了後、イメージは以下に生成されます:
# build/tmp/deploy/images/jetson-nano-devkit/core-image-minimal-jetson-nano-devkit.tegraflash.tar.gz
```

---

### オプション B: macOS での Multipass VM を使用

#### Step 1: Multipass をインストール

```bash
# Homebrew でインストール
brew install multipass

# または、ダウンロードページから:
# https://multipass.run/download/macos
```

#### Step 2: Ubuntu 20.04 VM を起動

```bash
# 4GB メモリ、4 CPU、50GB ディスクで VM を作成
multipass launch --name bitbake-dev ubuntu:20.04 \
  --cpus 4 --memory 8G --disk 50G

# VM にログイン
multipass shell bitbake-dev
```

#### Step 3: VM 内で環境構築

```bash
# 以下は VM 内で実行

# 必要なツールをインストール
sudo apt update && sudo apt install -y git curl

# リポジトリをクローン
cd ~
git clone <repository_url>
cd pra_bitbake

# Docker をインストール
curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker ubuntu
newgrp docker

# Docker Compose をインストール
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# 環境構築
bash setup.sh
```

#### Step 4: ビルド実行

```bash
# VM 内で実行
cd ~/pra_bitbake

docker compose build
docker compose run --rm bitbake bash -c '
  cd /home/bitbake/build
  source /home/bitbake/poky/oe-init-build-env . >/dev/null 2>&1
  bitbake core-image-minimal
'
```

#### VM との間でファイルを共有

```bash
# macOS ホストからファイルを VM にコピー
multipass transfer <local_file> bitbake-dev:/home/ubuntu/<remote_path>

# VM からファイルをホストにコピー
multipass transfer bitbake-dev:/home/ubuntu/<remote_path> <local_path>

# VM のマウント（ホットマウント）
multipass mount <local_path> bitbake-dev:/mnt/shared
```

---

### オプション C: VirtualBox での Ubuntu VM を使用

#### Step 1: VirtualBox をインストール

```bash
# macOS
brew install virtualbox

# または、ダウンロードページから:
# https://www.virtualbox.org/wiki/Downloads
```

#### Step 2: Ubuntu 20.04 VM を作成

1. VirtualBox を起動
2. **[新規]** をクリック
3. 以下の設定で VM を作成:
   - **名前**: `bitbake-dev`
   - **OS**: Linux, Ubuntu (64-bit)
   - **メモリ**: 8GB
   - **ディスク**: 50GB
4. Ubuntu 20.04 ISO をダウンロードしてインストール

#### Step 3: VM 内で環境構築

前述のオプション B の「Step 3: VM 内で環境構築」の手順に従う

---

### オプション D: 物理的な Linux マシンを使用

Raspberry Pi や Jetson Nano などの実デバイスに Ubuntu 20.04 をインストール:

```bash
# リポジトリをクローン
git clone <repository_url>
cd pra_bitbake

# 環境構築
bash setup.sh

# ビルド実行
docker compose run --rm bitbake bash -c '
  cd /home/bitbake/build
  source /home/bitbake/poky/oe-init-build-env . >/dev/null 2>&1
  bitbake core-image-minimal
'
```

---

## ビルド実行時のオプション

### オプション 1: バックグラウンドでビルド

```bash
# nohup を使用してセッション終了後もビルドを続行
nohup docker compose run --rm bitbake bash -c '
  cd /home/bitbake/build
  source /home/bitbake/poky/oe-init-build-env . >/dev/null 2>&1
  bitbake core-image-minimal
' > build.log 2>&1 &

# ビルド進捗を確認
tail -f build.log
```

### オプション 2: 並列ビルド設定を調整

```bash
# build/conf/local.conf を編集
BB_NUMBER_THREADS ?= "8"      # CPU コア数に合わせる
PARALLEL_MAKE ?= "-j 8"        # CPU コア数に合わせる
```

### オプション 3: キャッシュをクリア

```bash
# 完全なクリーンビルドを実行
docker compose run --rm bitbake bash -c '
  cd /home/bitbake/build
  rm -rf tmp cache
  source /home/bitbake/poky/oe-init-build-env . >/dev/null 2>&1
  bitbake -c cleansstate core-image-minimal
  bitbake core-image-minimal
'
```

---

## ビルド成功の確認

ビルドが完了すると、以下のファイルが生成されます:

```bash
# イメージ ファイル
build/tmp/deploy/images/jetson-nano-devkit/

# ビルド出力を確認
ls -lh build/tmp/deploy/images/jetson-nano-devkit/
```

**出力例:**
```
-rw-r--r-- core-image-minimal-jetson-nano-devkit.tegraflash.tar.gz
-rw-r--r-- core-image-minimal-jetson-nano-devkit.root.cpio.gz
-rw-r--r-- core-image-minimal-jetson-nano-devkit.ext4
-rw-r--r-- Image
-rw-r--r-- tegra210-jetson-nano-devkit-user-custom.dtb
```

---

## トラブルシューティング

### WSL2 での Docker デーモン が起動しない

```bash
# WSL2 を再起動
wsl --shutdown
wsl

# Docker デーモンを手動起動
sudo service docker start
```

### メモリ不足エラー

VM またはホストのメモリを増やす:

```bash
# WSL2 の場合
# .wslconfig の memory を増やす

# Multipass の場合
multipass delete bitbake-dev
multipass launch --name bitbake-dev ubuntu:20.04 \
  --cpus 8 --memory 16G --disk 100G
```

### ディスク容量不足

```bash
# 現在のディスク使用量を確認
df -h

# Docker のディスク容量を清理
docker compose down
docker system prune -a
```

### ビルド中に CPU / メモリが制限される

```bash
# build/conf/local.conf で並列度を下げる
BB_NUMBER_THREADS ?= "2"
PARALLEL_MAKE ?= "-j 2"
```

---

## 次のステップ

ビルドが成功したら、以下を学習してください:

1. **[LEARNING_GUIDE.md](./LEARNING_GUIDE.md)** で Bitbake の基礎を学習
2. **カスタムレシピを作成** (`meta-custom-template/` ディレクトリを参照)
3. **Linux カーネル開発** に進む
4. **デバイスドライバ開発** に進む
5. **ROS2 統合** に進む

---

## 参考リンク

- [Yocto Project Quick Start](https://docs.yoctoproject.org/brief-yoctoprojectqs/index.html)
- [OE4T Documentation](https://github.com/OE4T/meta-tegra)
- [WSL2 Setup Guide](https://docs.microsoft.com/en-us/windows/wsl/install)
- [Multipass Documentation](https://multipass.run/docs)

