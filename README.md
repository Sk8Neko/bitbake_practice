# Jetson Nano Bitbake 環境構築完全ガイド

**作成日**: 2026-12-27  
**対象**: Docker 環境（macOS / Linux）  
**目標**: 組み込みLinux開発、デバイスドライバ、ROS学習

---

## ⚠️ 重要: macOS ユーザーへの注意

**macOS の Docker Desktop では、bitbake server の Unix socket バインディングに対応していません。**

実際のビルドを実行するには、以下のいずれかが必要です:

| 環境 | 推奨度 | 説明 |
|------|-------|------|
| **WSL2 (Windows 11)** | ✅ 最も推奨 | Linux native 環境で完全対応。セットアップが最も簡単 |
| **Multipass VM (macOS)** | ✅ 推奨 | macOS 上で軽量 Ubuntu VM を実行 |
| **VirtualBox VM** | ○ 推奨 | より大きな制御が可能だが初期セットアップが複雑 |
| **Linux native** | ✅ 推奨 | Raspberry Pi / Jetson Nano などの実デバイス |
| **GitHub Actions** | ✅ 推奨 | Cloud-based build（無料ティアあり） |

**詳細は [MACOS_DOCKER_LIMITATION.md](./MACOS_DOCKER_LIMITATION.md) と [QUICKSTART_LINUX.md](./QUICKSTART_LINUX.md) を参照してください。**

---

## 📋 プロジェクト構成

```
pra_bitbake/
├── Dockerfile                  # Docker イメージ定義
├── docker-compose.yml          # Docker Compose 設定
├── setup.sh                    # 初期セットアップスクリプト
├── QUICKSTART.md              # クイックスタートガイド
├── LEARNING_GUIDE.md          # 完全な学習ガイド（詳細）
├── local.conf.sample          # Bitbake ローカル設定
├── bblayers.conf.sample       # Bitbake レイヤー設定
├── meta-custom-template/      # カスタムレイヤーテンプレート
│   ├── conf/
│   │   └── layer.conf
│   ├── recipes-apps/
│   ├── recipes-kernel/
│   ├── recipes-connectivity/
│   ├── recipes-ros/
│   └── README.md
├── poky/                       # Poky ソースコード（後でクローン）
├── build/                      # ビルドディレクトリ（後で作成）
├── downloads/                  # ダウンロードキャッシュ
└── sstate-cache/              # State cache
```

---

## 🚀 クイックスタート（5分で開始）

### Step 1: 環境セットアップ

```bash
cd /Users/wakataka/work/pra_bitbake
chmod +x setup.sh
./setup.sh
```

### Step 2: Dockerコンテナに入る

```bash
docker-compose run --rm bitbake /bin/bash
```

### Step 3: Pokyクローン（コンテナ内）

```bash
git clone -b langdale https://git.yoctoproject.org/git/poky
cd poky
```

### Step 4: Jetson Nano対応レイヤーを追加（コンテナ内）

```bash
git clone https://github.com/OE4T/meta-tegra.git
```

### Step 5: ビルド環境初期化（コンテナ内）

```bash
source oe-init-build-env ../build
```

### Step 6: 設定ファイルをコピー（コンテナ内）

```bash
cp ../../local.conf.sample conf/local.conf
cp ../../bblayers.conf.sample conf/bblayers.conf
```

### Step 7: 最初のビルド実行（コンテナ内）

```bash
# テスト用（20分程度）
bitbake core-image-minimal

# またはフル（60分程度）
bitbake core-image-full-cmdline
```

---

## 📚 学習パス

> 詳細は [LEARNING_GUIDE.md](./LEARNING_GUIDE.md) を参照

### Phase 1: Bitbake基礎（1〜2週間）
- Bitbakeの概念理解
- イメージビルドの流れ
- レシピとレイヤーの構造

**実装**: `bitbake core-image-minimal` でテスト

### Phase 2: Linuxカーネル開発（2〜3週間）
- カーネルカスタマイズ
- Device Tree 編集
- カーネルモジュール開発

**実装**: カスタムカーネルモジュールのビルド

### Phase 3: デバイスドライバ開発（3〜4週間）
- 文字デバイスドライバ
- プラットフォームドライバ
- GPIO/UART ドライバ

**実装**: サンプルドライバのデバイス化

### Phase 4: 組み込みLinux最適化（2週間）
- ルートファイルシステムカスタマイズ
- U-Boot設定
- イメージサイズ最適化

**実装**: 完全カスタムイメージ生成

### Phase 5: ROS 2統合（2〜3週間）
- ROS 2メタレイヤー追加
- ROSノード開発
- Jetson Nano統合

**実装**: ROS 2ノードのイメージ化

---

## 🔧 カスタムレイヤーの作成

提供されている `meta-custom-template` を使用：

```bash
# コンテナ内で
cp -r ../../meta-custom-template meta-custom

# bblayers.conf に追加
# BBLAYERS に ${TOPDIR}/../poky/meta-custom を追加

# レシピを作成
vi meta-custom/recipes-apps/my-app/my-app_1.0.bb

# ビルド
bitbake my-app
```

### テンプレートに含まれるもの

- **layer.conf**: レイヤー基本設定
- **recipes-apps/**: アプリケーションレシピ例（hello.c + Makefile）
- **recipes-kernel/**: カーネルカスタマイズの枠組み
- **recipes-ros/**: ROS 2パッケージの枠組み

---

## 📖 参考ドキュメント

1. **LEARNING_GUIDE.md** ⭐ 最重要
   - 各Phaseの詳細説明
   - コード例とサンプル
   - 実践的なワークフロー

2. **QUICKSTART.md**
   - 基本的な手順
   - トラブルシューティング

3. **meta-custom-template/README.md**
   - カスタムレイヤー作成手順
   - レシピテンプレート例

---

## 💡 重要なポイント

### ビルドコマンド

```bash
# 基本的なビルド
bitbake <recipe>

# 詳細ログ表示
bitbake -v <recipe>

# 依存関係確認
bitbake -g <recipe>

# 開発シェル（カスタマイズ用）
bitbake -c devshell <recipe>

# キャッシュクリア
bitbake -c cleanall <recipe>
bitbake <recipe>
```

### よく使うレシピ

```bash
# イメージレシピ
bitbake core-image-minimal
bitbake core-image-full-cmdline
bitbake core-image-weston

# カーネル
bitbake virtual/kernel

# ブートローダー
bitbake u-boot
```

### パフォーマンス最適化

```conf
# local.conf で指定
BB_NUMBER_THREADS = "4"      # CPU コア数
PARALLEL_MAKE = "-j 4"       # 並列メイク
SSTATE_DIR = "/path/to/cache" # キャッシュ共有
```

---

## 🔗 外部リソース

### 公式ドキュメント
- [Yocto Project](https://www.yoctoproject.org/)
- [Bitbake Manual](https://docs.yoctoproject.org/bitbake/)
- [Linux Kernel Docs](https://www.kernel.org/doc/)
- [ROS 2 Documentation](https://docs.ros.org/en/humble/)

### Jetson 関連
- [OE4T meta-tegra](https://github.com/OE4T/meta-tegra)
- [NVIDIA Jetson Forums](https://forums.developer.nvidia.com/c/ai-data-science/jetson-category/206)
- [Jetson Nano Developer Kit](https://developer.nvidia.com/jetson-nano-developer-kit)

### チュートリアル・ブログ
- Yocto Project Wiki
- OpenEmbedded Wiki
- 各GitHubリポジトリのREADME

---

## 📝 トラブルシューティング

### Docker ビルド失敗
```bash
# キャッシュをクリアしてリビルド
docker-compose build --no-cache
```

### ビルド時間が長い
```bash
# 並列数を増やす
# local.conf
BB_NUMBER_THREADS = "8"
PARALLEL_MAKE = "-j 8"
```

### ディスク容量不足
```bash
# キャッシュをクリア
docker system prune -a
rm -rf sstate-cache downloads tmp

# またはホスト側でスペース確保
df -h
```

### Git認証エラー
```bash
# コンテナ内で Git 設定
git config --global user.email "you@example.com"
git config --global user.name "Your Name"

# SSH キーがあれば
# -v ~/.ssh:/home/bitbake/.ssh オプションで共有
```

---

## ✅ 実装チェックリスト

- [ ] Docker環境セットアップ完了
- [ ] Pokyクローン＆Jetson Nano層追加
- [ ] 基本イメージビルド成功
- [ ] カスタムレイヤーテンプレート理解
- [ ] サンプルアプリビルド成功
- [ ] カーネルモジュール開発経験
- [ ] デバイスドライバ開発経験
- [ ] ROS 2統合テスト
- [ ] 実デバイス（Jetson Nano）への書き込みテスト

---

## 🎓 推奨学習順序

1. **Week 1**: LEARNING_GUIDE.md Phase 1 を読破
2. **Week 1-2**: 各ビルドコマンドを実行・理解
3. **Week 2-3**: meta-custom-template を使ってカスタムレシピ作成
4. **Week 3-4**: 簡単なカーネルモジュール開発
5. **Week 4-5**: デバイスドライバ開発
6. **Week 5-6**: ROS 2統合テスト

**合計**: 6週間で基礎から応用まで習得可能！

---

**質問や問題があれば、LEARNING_GUIDE.md のトラブルシューティングセクションを確認してください。**

Happy Embedded Development! 🚀

