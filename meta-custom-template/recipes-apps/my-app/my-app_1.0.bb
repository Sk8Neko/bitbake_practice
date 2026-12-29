# サンプル: 簡単なアプリケーション

SUMMARY = "Hello World Application for Jetson Nano"
DESCRIPTION = "Simple C application example built with Bitbake"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://LICENSE;md5=d41d8cd98f00b204e9800998ecf8427e"

# ソースファイルをここから取得
SRC_URI = "file://hello.c file://Makefile file://LICENSE"

# 作業ディレクトリ
S = "${WORKDIR}"

# ビルド
do_compile() {
    make
}

# インストール
do_install() {
    install -d ${D}${bindir}
    install -m 0755 hello ${D}${bindir}/
}

# パッケージ
FILES:${PN} = "${bindir}/hello"
