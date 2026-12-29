# 🚀 Jetson Nano Bitbake 開発環境 - START HERE

あなたの環境に合わせた実行方法を選択してください。

---

## 📍 ステップ 1: あなたの実行環境を確認

### A. macOS でビルドを実行したい場合

**❌ 注意**: macOS の Docker Desktop は Unix socket に完全対応していないため、**bitbake server が起動できません**。

**✅ 解決策:**

| オプション | 難易度 | 推奨度 |
|----------|-------|-------|
| [**WSL2 on Windows 11** に切り替え](./QUICKSTART_LINUX.md#オプション-a-windows-11-での-wsl2-を使用-最も推奨) | ⭐ 低 | 🏆 最も推奨 |
| [**Multipass VM** で Ubuntu 仮想環境](./QUICKSTART_LINUX.md#オプション-b-macos-での-multipass-vm-を使用) | ⭐ 低 | ✅ 推奨 |
| [**VirtualBox VM** で Ubuntu 仮想環境](./QUICKSTART_LINUX.md#オプション-c-virtualbox-での-ubuntu-vm-を使用) | ⭐⭐ 中 | ○ 推奨 |
| [**実デバイス** (Raspberry Pi / Jetson Nano)](./QUICKSTART_LINUX.md#オプション-d-物理的な-linux-マシンを使用) | ⭐⭐⭐ 高 | ✅ 推奨 |

詳細は **[MACOS_DOCKER_LIMITATION.md](./MACOS_DOCKER_LIMITATION.md)** を参照してください。

---

### B. Linux 環境（WSL2 / VM / native）でビルドを実行

✅ **Linux 環境では完全にサポートされています！**

続きは **[QUICKSTART_LINUX.md](./QUICKSTART_LINUX.md)** に進んでください。

---

### C. GitHub Actions で Cloud-based build を実行

✅ **ローカル環境のリソースを使わずにビルド可能**

GitHub Actions のワークフローを設定して、クラウドでビルドを実行できます。

詳細は **[MACOS_DOCKER_LIMITATION.md#方法4-github-actions-で-cloud-based-build-を実行](./MACOS_DOCKER_LIMITATION.md#方法4-github-actions-で-cloud-based-build-を実行)** を参照。

---

## 📚 学習リソース

### 環境セットアップ後

1. **[QUICKSTART.md](./QUICKSTART.md)** - 5分で開始するクイックガイド
2. **[LEARNING_GUIDE.md](./LEARNING_GUIDE.md)** - 詳細な 30+ コード例付き学習ガイド（全 5 フェーズ）
3. **[meta-custom-template/](./meta-custom-template/)** - カスタムレシピ作成テンプレート

### フェーズ別学習内容

| フェーズ | 内容 | 期間 | 実装対象 |
|---------|------|------|---------|
| **Phase 1** | Bitbake 基礎 | 1-2週間 | `core-image-minimal` ビルド |
| **Phase 2** | Linux カーネル開発 | 2-3週間 | カスタムカーネル / DTB 編集 |
| **Phase 3** | デバイスドライバ開発 | 3-4週間 | カスタムドライバ実装 |
| **Phase 4** | システム最適化 | 2週間 | リソース最適化 / セキュリティ |
| **Phase 5** | ROS2 統合 | 2-3週間 | ROS2 ミドルウェア統合 |

---

## ✅ チェックリスト

### 初回セットアップ

- [ ] 環境選択（macOS か Linux か）
- [ ] Docker のインストール確認
- [ ] リポジトリのクローン
- [ ] `setup.sh` を実行して初期セットアップ
- [ ] Docker イメージの構築

### ビルド実行前の確認

- [ ] メモリが 8GB 以上利用可能か確認
- [ ] ディスク空き容量が 50GB 以上か確認
- [ ] `build/conf/local.conf` が正しく設定されているか確認
- [ ] `build/conf/bblayers.conf` が正しく設定されているか確認

### 初回ビルド実行

- [ ] Linux 環境で `docker compose run --rm bitbake` コマンドを実行
- [ ] ビルドを開始（初回は 30分～1時間）
- [ ] ビルド完了後、出力イメージを確認

---

## 🔧 トラブルシューティング

### macOS で "Unable to connect to bitbake server" エラー

→ **[MACOS_DOCKER_LIMITATION.md](./MACOS_DOCKER_LIMITATION.md)** を参照

### メモリ不足エラー

→ **[QUICKSTART_LINUX.md#トラブルシューティング](./QUICKSTART_LINUX.md#トラブルシューティング)** を参照

### ディスク容量不足

→ **[QUICKSTART_LINUX.md#トラブルシューティング](./QUICKSTART_LINUX.md#トラブルシューティング)** を参照

---

## 📞 サポートされる環境

| 環境 | Docker | Bitbake | 備考 |
|------|--------|---------|------|
| **macOS 13+ / M1-M4** | ✅ Compose | ⚠️ 要 Linux VM | macOS native では Unix socket サポートなし |
| **Windows 11 / WSL2** | ✅ Compose | ✅ 完全対応 | 最も推奨される環境 |
| **Linux (Ubuntu 20.04+)** | ✅ Compose | ✅ 完全対応 | Native Linux 環境 |
| **Raspberry Pi 4+** | ✅ Compose | ✅ 完全対応 | ARM32/ARM64 環境 |
| **Jetson Nano** | ✅ Compose | ✅ 完全対応 | ARM64 環境（開発対象） |

---

## 🎯 推奨される学習パス

```
1. 環境選択
   ├─ macOS のみ利用
   │  └─ WSL2 / Multipass で Linux VM を構築
   └─ 既に Linux がある
      └─ そのまま進む ✅

2. ビルド環境の構築
   └─ QUICKSTART_LINUX.md に従って Docker & Bitbake をセットアップ

3. 初回ビルド実行
   └─ core-image-minimal をビルド（30分～1時間）

4. LEARNING_GUIDE.md で 5 つのフェーズを学習
   ├─ Phase 1: Bitbake の基礎理解
   ├─ Phase 2: Linux カーネル開発
   ├─ Phase 3: デバイスドライバ開発
   ├─ Phase 4: システム最適化
   └─ Phase 5: ROS2 統合

5. meta-custom-template を使用してカスタムレシピを実装
   └─ 独自の Bitbake レシピを作成・テスト

6. Jetson Nano デバイスでの実デバイステスト
   └─ ビルドしたイメージを実際のハードウェアで実行
```

---

## 📖 ドキュメント構成

```
├─ README.md                        ← プロジェクト全体の説明
├─ START_HERE.md                    ← 👈 ここ（導入ガイド）
├─ MACOS_DOCKER_LIMITATION.md       ← macOS での制限と解決策
├─ QUICKSTART.md                    ← 5 分クイックスタート
├─ QUICKSTART_LINUX.md              ← Linux セットアップガイド（詳細）
├─ LEARNING_GUIDE.md                ← 学習用ガイド（30+ コード例）
├─ Dockerfile                       ← Docker イメージ定義
├─ docker-compose.yml               ← Docker Compose 設定
├─ setup.sh                         ← 初期セットアップスクリプト
├─ local.conf.sample                ← Bitbake 設定テンプレート
├─ bblayers.conf.sample             ← レイヤー設定テンプレート
└─ meta-custom-template/            ← カスタムレシピテンプレート
   ├─ README.md                     ← カスタムレイヤーの説明
   ├─ recipes-apps/
   ├─ recipes-kernel/
   └─ ...
```

---

## ❓ よくある質問

### Q: macOS でも直接ビルドできますか？

**A**: 残念ながら、Docker for Mac の Unix socket サポートの制限により、**直接ビルドはできません**。ただし、以下の代替案があります:

- **WSL2 で Windows 11 を使用** (最も推奨)
- **Multipass で軽量 Ubuntu VM を起動**
- **GitHub Actions で Cloud-based build を実行**

詳細は [MACOS_DOCKER_LIMITATION.md](./MACOS_DOCKER_LIMITATION.md) を参照。

### Q: ビルドはどのくらいの時間がかかりますか？

**A**: 環境により異なります:

- **初回ビルド**: 30 分～1 時間（全パッケージのダウンロード＋コンパイル）
- **2 回目以降**: 10～20 分（キャッシュを使用）
- **インクリメンタルビルド**: 1～5 分（特定のパッケージのみ変更）

### Q: ディスク容量はどのくらい必要ですか？

**A**: 最低限 **50GB** の空き容量が必要です:

- Poky ソースコード: 500MB
- ダウンロードキャッシュ: 10GB～20GB
- ビルド出力: 10GB～30GB
- キャッシュ: 10GB～20GB

### Q: 複数のマシンタイプ（Jetson Xavier など）をサポートできますか？

**A**: はい。`MACHINE` 設定を `local.conf` で変更するだけです:

```bash
# Jetson Xavier NX に変更
echo 'MACHINE = "jetson-xavier-nx-devkit"' >> build/conf/local.conf

# ビルド実行
bitbake core-image-minimal
```

---

## 🚀 次のステップ

あなたの環境に合わせて、以下に進んでください:

| あなたの環境 | 次へ |
|----------|------|
| **macOS** | [MACOS_DOCKER_LIMITATION.md](./MACOS_DOCKER_LIMITATION.md) → [QUICKSTART_LINUX.md](./QUICKSTART_LINUX.md) |
| **Windows 11 + WSL2** | [QUICKSTART_LINUX.md](./QUICKSTART_LINUX.md) |
| **Linux (native)** | [QUICKSTART.md](./QUICKSTART.md) |
| **Jetson Nano/Raspberry Pi** | [QUICKSTART.md](./QUICKSTART.md) |

---

**Happy Learning! 🎉**

