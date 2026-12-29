# カスタムレイヤーテンプレート - README

## meta-custom レイヤーについて

このテンプレートは Jetson Nano 用の Bitbake カスタムレイヤーの基本構造を提供します。

## ディレクトリ構造

```
meta-custom-template/
├── conf/
│   └── layer.conf              # レイヤー設定
├── recipes-kernel/
│   └── linux/
│       ├── linux-tegra_%.bbappend    # カーネルのカスタマイズ
│       └── files/               # パッチやコンフィグ
├── recipes-apps/
│   └── my-app/
│       ├── my-app_1.0.bb       # アプリケーションレシピ
│       └── files/               # ソースコード
├── recipes-connectivity/        # ネットワーク関連
├── recipes-ros/                 # ROS 2パッケージ
└── README.md
```

## 使用方法

### 1. テンプレートをプロジェクトにコピー

```bash
cp -r meta-custom-template meta-custom
cd meta-custom
```

### 2. bblayers.conf に追加

```bash
# build/conf/bblayers.conf を編集
BBLAYERS ?= " \
  ...
  ${TOPDIR}/../meta-custom \
"
```

### 3. レシピを追加

各 `recipes-*` ディレクトリにレシピを追加します。

例: `recipes-apps/hello-world/hello-world_1.0.bb`

### 4. ビルド

```bash
bitbake hello-world
# または
bitbake -c devshell hello-world  # 対話シェルで確認
```

## よくあるレシピテンプレート

### シンプルなアプリケーション

```bb
SUMMARY = "My Application"
DESCRIPTION = "Description of my application"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://LICENSE;md5=..."

SRC_URI = "file://main.c file://Makefile file://LICENSE"

S = "${WORKDIR}"

do_compile() {
    make
}

do_install() {
    install -d ${D}${bindir}
    install -m 0755 my-app ${D}${bindir}/
}
```

### カーネルのカスタマイズ

`recipes-kernel/linux/linux-tegra_%.bbappend`:
```bb
FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += " \
    file://custom.cfg \
    file://custom.patch \
"

do_kernel_metadata:prepend() {
    # カーネル設定の前処理
}
```

### Device Tree の追加

```bb
FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "file://my-custom.dtsi"

do_compile:prepend() {
    # Device Tree コンパイル前処理
}
```

## Tips

1. **SRC_URI**: ソースの場所（git/file/http等）
2. **LIC_FILES_CHKSUM**: ライセンス検証用チェックサム
3. **DEPENDS**: ビルド時の依存パッケージ
4. **RDEPENDS**: 実行時の依存パッケージ
5. **inherit**: 継承するクラス（make, autotools, cmake等）

## デバッグ

```bash
# レシピ情報を表示
bitbake -s recipe-name

# タスク一覧
bitbake -c listtasks recipe-name

# 開発シェル
bitbake -c devshell recipe-name

# クリーンとリビルド
bitbake -c cleanall recipe-name
bitbake recipe-name
```

---

さらに詳しくは `LEARNING_GUIDE.md` を参照してください。
