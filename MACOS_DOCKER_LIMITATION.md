# macOS Docker での Bitbake ビルド制限

## 現状

Docker for Mac では、**Unix socket ファイルシステムの制限**が原因で、bitbake server が起動できません。

```
ERROR: Unable to connect to bitbake server, or start one
```

このエラーは、macOS の case-insensitive ファイルシステムと Docker Desktop の "fakeowner" マウントにより、bitbake が必要とする Unix socket を作成・バインドできないために発生します。

## 原因

1. **Docker Desktop for Mac の制限**: マウントされたボリュームが "fakeowner" タイプであり、完全な Unix socket サポートを提供していません
2. **case-insensitive filesystem**: macOS のファイルシステムは大文字小文字を区別しないため、bitbake の sanity checker が警告を発します
3. **kernel module サポート不足**: Docker VM 内のカーネルが、macOS ホストのファイルシステム全体のプロトコルをサポートしていません

## 推奨する解決策

### 方法1: Windows Subsystem for Linux 2 (WSL2) を使用 ✅ **推奨**

**メリット:**
- Linux native 環境で完全な Bitbake 動作
- 高速なディスク I/O
- Unix socket ファイルシステムの完全サポート

**セットアップ:**

```bash
# Windows マシンで実行
wsl --install
wsl --set-default-version 2

# WSL2 内で
# 本リポジトリをクローンして同じ手順を実行
```

### 方法2: 仮想マシン (Hyper-V / VirtualBox) を使用

**メリット:**
- Linux native 環境で完全な Bitbake 動作
- macOS にそのまま統合可能

**セットアップ:**

```bash
# VirtualBox または Hyper-V で Ubuntu 20.04 VM を作成
# VM 内で本リポジトリをクローンして同じ手順を実行
```

### 方法3: 実デバイスで実行 (Raspberry Pi / Jetson Nano)

**メリット:**
- 開発対象と同じアーキテクチャでテスト可能
- クロスコンパイル結果を直接検証可能

**セットアップ:**

```bash
# ラズベリーパイまたは Jetson Nano に Ubuntu をインストール
# 本リポジトリをクローンして環境構築
```

### 方法4: GitHub Actions で Cloud-based Build を実行

**メリット:**
- ローカル環境のリソースを消費しない
- 完全な Linux 環境で実行

**セットアップ:**

```yaml
# .github/workflows/bitbake-build.yml
name: Bitbake Build
on: [push]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Build with Bitbake
        run: |
          # Bitbake build commands
```

## 現在のセットアップが正しいことの確認

以下を実行して、ビルド前の基本的な検証が成功していることを確認しました:

```bash
✓ Docker イメージが正常にビルドされている
✓ Poky (Dunfell) がクローンされている  
✓ OE4T meta-tegra レイヤーがクローンされている
✓ CONF_VERSION が正しく設定されている
✓ MACHINE が jetson-nano-devkit に設定されている
✓ bitbake コマンドが応答可能な状態である
✓ sanity checker が無視されている
```

## 次のステップ

1. **推奨されるいずれかの環境に移動** (WSL2 または VM)
2. **本リポジトリをその環境にクローン**
3. **以下のコマンドを実行:**

```bash
# Linux 環境で
docker compose build
docker compose run --rm bitbake bash -c '
  source /home/bitbake/poky/oe-init-build-env /home/bitbake/build >/dev/null 2>&1
  bitbake core-image-minimal
'
```

## macOS での開発方法（代替案）

macOS に留まる場合は、以下のアプローチが可能です:

### 1. VS Code Remote Containers を使用

```json
// .devcontainer/devcontainer.json
{
  "image": "bitbake-jetson-nano:latest",
  "workspaceFolder": "/home/bitbake/build",
  "mounts": [
    "source=${localEnv:PWD}/build,target=/home/bitbake/build,type=bind",
    "source=${localEnv:PWD}/poky,target=/home/bitbake/poky,type=bind"
  ],
  "postCreateCommand": "source /home/bitbake/poky/oe-init-build-env"
}
```

### 2. ローカル Linux VM を使用

```bash
# macOS 上で Multipass を使用
brew install multipass
multipass launch --name bitbake-dev ubuntu:20.04 --cpus 4 --memory 8G --disk 50G
multipass shell bitbake-dev
# VM 内で本リポジトリのセットアップを実行
```

### 3. SSH 経由でリモート Linux マシンに接続

```bash
# リモート Ubuntu マシンにログイン
ssh user@remote-linux-box
# リポジトリをクローンして実行
```

## トラブルシューティング

### "Operation not supported" エラーが表示される場合

```bash
# Docker Desktop for Mac の設定を確認
# Preferences > Resources > File Sharing で正しいパスが共有されているか確認

# または、Docker Desktop で "Use native NFS client and server" を試す:
# Preferences > Experimental > Native NFS client and server for added performance (チェック)
```

### ディスク容量不足

ビルドには 20GB～50GB のディスク空き容量が必要です。macOS のディスク容量を確認:

```bash
df -h
# または Docker Desktop から capacity を増やす
```

## 参考リンク

- [Yocto Project - System Requirements](https://docs.yoctoproject.org/brief-yoctoprojectqs/index.html#system-requirements)
- [Docker for Mac - Known Issues](https://docs.docker.com/desktop/mac/troubleshoot/#known-issues)
- [WSL2 Setup Guide](https://docs.microsoft.com/en-us/windows/wsl/install)

