FROM ubuntu:20.04

# 環境変数設定
ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8
ENV BB_SERVER_TIMEOUT=0
ENV BITBAKE_PRESERVE_ENVIRONMENT=1

# ロケール設定
RUN apt-get update && apt-get install -y \
    locales && \
    localedef -i en_US -c -f UTF-8 en_US.UTF-8 && \
    apt-get clean

# タイムゾーン設定
RUN ln -sf /usr/share/zoneinfo/Asia/Tokyo /etc/localtime

# 必要なパッケージをインストール
RUN apt-get update && apt-get install -y \
    build-essential \
    chrpath \
    cpio \
    diffstat \
    gawk \
    gdisk \
    git \
    less \
    libssl-dev \
    libwxgtk3.0-gtk3-dev \
    libxml2-utils \
    ncurses-dev \
    openssl \
    python3 \
    python3-distutils \
    python3-pexpect \
    python3-pip \
    screen \
    socat \
    sshpass \
    tar \
    texi2html \
    texinfo \
    udev \
    wget \
    xterm \
    zstd \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Bitbake実行用ユーザー作成
RUN useradd -ms /bin/bash bitbake
WORKDIR /home/bitbake
USER bitbake

# Gitの設定
RUN git config --global user.email "bitbake@example.com" && \
    git config --global user.name "Bitbake User"

# 作業ディレクトリのセットアップ
RUN mkdir -p /home/bitbake/poky && \
    mkdir -p /home/bitbake/build

WORKDIR /home/bitbake/poky

CMD ["/bin/bash"]
