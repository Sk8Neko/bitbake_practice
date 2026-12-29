# Jetson Nano Bitbake 完全学習ガイド

組み込みLinux開発、デバイスドライバ開発、ROS統合の実践的な学習ロードマップです。

## 🎯 学習ロードマップ

### Phase 1: 基礎理解（1〜2週間）
- [ ] Bitbakeの基本概念理解
- [ ] イメージビルドの流れ理解
- [ ] レシピ（.bb）とレイヤーの構造理解

### Phase 2: Linuxカーネル開発（2〜3週間）
- [ ] カーネルバージョン確認・カスタマイズ
- [ ] Device Treeの編集
- [ ] カーネルモジュールの開発
- [ ] カーネルドライバのビルド

### Phase 3: デバイスドライバ開発（3〜4週間）
- [ ] 文字デバイスドライバの作成
- [ ] プラットフォームドライバの開発
- [ ] GPIOドライバの実装
- [ ] UARTドライバのカスタマイズ

### Phase 4: 組み込みLinux最適化（2週間）
- [ ] ルートファイルシステムのカスタマイズ
- [ ] U-Bootブートローダーの設定
- [ ] イメージサイズ最適化
- [ ] ストレージ管理（eMMC/SDカード）

### Phase 5: ROS統合（2〜3週間）
- [ ] ROS 2メタレイヤーの追加
- [ ] ROSノードの開発
- [ ] Jetson Nanoハードウェア統合
- [ ] カメラ・センサー統合

---

## 📚 各フェーズの詳細ガイド

### Phase 1: 基礎 - Bitbakeの基本

#### 1.1 重要な概念
```
Recipe（.bb）      → ソフトウェアパッケージのビルド方法を定義
Layer（meta-*）    → レシピとメタデータのコレクション
Distro            → ディストリビューション設定
Machine           → ターゲットハードウェア定義
Image Recipe      → 完成したシステムイメージ定義
```

#### 1.2 ディレクトリ構造
```
poky/
├── meta/              # コアレイヤー
├── meta-poky/         # Poky固有
├── meta-yocto-bsp/    # BSP層
├── meta-tegra/        # Jetson NVIDIA Tegra対応
├── meta-custom/       # カスタムレイヤー（自作）
└── build/
    ├── conf/
    │   ├── local.conf       # ビルド設定
    │   └── bblayers.conf    # レイヤー指定
    └── tmp/
        └── deploy/images/   # 生成物
```

#### 1.3 最初のビルドコマンド
```bash
# シンプルなイメージでテスト
bitbake core-image-minimal

# ビルド状況をリアルタイム確認
bitbake -v core-image-minimal

# 依存関係を表示
bitbake -g core-image-minimal

# タスクグラフをビジュアル化
bitbake -g -u taskexp core-image-minimal
```

---

### Phase 2: Linuxカーネル開発

#### 2.1 カーネルソースの取得・カスタマイズ

**カーネルバージョン確認:**
```bash
# Jetson Nano対応カーネルを確認
bitbake virtual/kernel -s

# カーネルソースをダウンロード
bitbake -c fetchall virtual/kernel

# カーネルソースを展開
bitbake -c unpack virtual/kernel
```

**カーネルソースの場所:**
```bash
# tmp/work配下に展開される
ls tmp/work/*/linux-tegra-*/

# .configを確認
cat tmp/work/*/linux-tegra-*/build/.config | grep CONFIG_
```

#### 2.2 カーネルコンフィグのカスタマイズ

**方法1: menuconfig を使用**
```bash
# カーネル設定画面を開く
bitbake -c menuconfig virtual/kernel

# 設定を反映
bitbake -c savedefconfig virtual/kernel
```

**方法2: デフラグコンフィグをカスタマイズ**

`conf/local.conf` に追加:
```conf
# カーネルコンフィグフラグメント
KERNEL_CONFIG_FRAGMENTS = "${THISDIR}/kernel-fragments/*.cfg"

# または特定の設定を追加
KERNEL_EXTRA_ARGS = "KCONFIG_OVERRIDES"
```

`kernel-fragments/custom.cfg` を作成:
```cfg
CONFIG_DEBUG_INFO=y
CONFIG_DEBUG_KERNEL=y
CONFIG_HAVE_DEBUG_KMEMLEAK=y
CONFIG_DEBUG_MEMORY=y
```

#### 2.3 Device Tree のカスタマイズ

**Device Treeソースの場所:**
```bash
# .dtsファイルを探す
find tmp/work -name "*.dts" -o -name "*.dtsi"

# Jetson Nanoのデバイスツリー
ls tmp/work/*/linux-tegra-*/source/arch/arm64/boot/dts/nvidia/tegra210*
```

**Device Treeをカスタマイズ:**

`conf/local.conf` に追加:
```conf
KERNEL_DEVICETREE = "nvidia/tegra210-p3450-0000.dtb"
```

**カスタムデバイスツリーを作成:**

`meta-custom/recipes-kernel/linux/files/custom.dtsi`:
```dts
/ {
    // GPIO設定例
    gpio_custom {
        compatible = "my_custom,gpio_device";
        status = "okay";
        
        my_gpio {
            gpios = <&gpio TEGRA_GPIO(H, 6) GPIO_ACTIVE_HIGH>;
            label = "my_custom_gpio";
        };
    };
};
```

#### 2.4 カーネルモジュールの開発

**簡単なカーネルモジュール例:**

`meta-custom/recipes-kernel/hello-module/files/hello.c`:
```c
#include <linux/init.h>
#include <linux/module.h>
#include <linux/printk.h>

MODULE_DESCRIPTION("Simple Hello World Kernel Module");
MODULE_AUTHOR("Your Name");
MODULE_LICENSE("GPL");
MODULE_VERSION("1.0");

static int __init hello_init(void)
{
    pr_info("Hello World from Jetson Nano kernel!\n");
    return 0;
}

static void __exit hello_cleanup(void)
{
    pr_info("Goodbye from Jetson Nano kernel!\n");
}

module_init(hello_init);
module_exit(hello_cleanup);
```

**Bitbakeレシピの作成:**

`meta-custom/recipes-kernel/hello-module/hello-module_1.0.bb`:
```bb
SUMMARY = "Hello World Kernel Module"
DESCRIPTION = "Simple kernel module example"
LICENSE = "GPL-2.0-only"
LIC_FILES_CHKSUM = "file://COPYING;md5=12f884d0c4f307b5c92fcd084e8b1a48"

SRC_URI = "file://hello.c file://Makefile file://COPYING"

S = "${WORKDIR}"

EXTRA_OEMAKE = "KERNELDIR=${STAGING_KERNEL_DIR}"

module_do_compile() {
    unset CFLAGS CPPFLAGS CXXFLAGS LDFLAGS
    make -C ${STAGING_KERNEL_DIR} M=${S} modules
}

module_do_install() {
    make -C ${STAGING_KERNEL_DIR} M=${S} INSTALL_MOD_PATH=${D} modules_install
}

inherit module
```

**ビルド・インストール:**
```bash
# モジュールをビルド
bitbake hello-module

# イメージに含める
echo 'IMAGE_INSTALL:append = " hello-module"' >> conf/local.conf
bitbake core-image-minimal

# デバイスでの実行
insmod hello.ko
rmmod hello
dmesg | grep "Hello World"
```

---

### Phase 3: デバイスドライバ開発

#### 3.1 文字デバイスドライバの基本

`meta-custom/recipes-kernel/my-char-driver/files/my_char_driver.c`:
```c
#include <linux/module.h>
#include <linux/fs.h>
#include <linux/cdev.h>
#include <linux/uaccess.h>
#include <linux/device.h>

#define DEVICE_NAME "my_char_device"
#define CLASS_NAME "my_char_class"

static int major_number;
static struct class *my_char_class = NULL;
static struct device *my_char_device = NULL;
static struct cdev my_cdev;

static ssize_t device_read(struct file *filp, char __user *buffer,
                          size_t len, loff_t *offset)
{
    const char *message = "Hello from Jetson Nano character device!\n";
    int error_count = 0;
    int msg_len = strlen(message);

    if (len < msg_len)
        return -EINVAL;

    error_count = copy_to_user(buffer, message, msg_len);
    if (error_count)
        return -EFAULT;

    return msg_len;
}

static ssize_t device_write(struct file *filp, const char __user *buffer,
                           size_t len, loff_t *offset)
{
    pr_info("%d bytes received from user\n", len);
    return len;
}

static int device_open(struct inode *inodep, struct file *filp)
{
    pr_info("Device opened\n");
    return 0;
}

static int device_release(struct inode *inodep, struct file *filp)
{
    pr_info("Device closed\n");
    return 0;
}

static const struct file_operations fops = {
    .owner = THIS_MODULE,
    .open = device_open,
    .read = device_read,
    .write = device_write,
    .release = device_release,
};

static int __init my_char_init(void)
{
    pr_info("Initializing character device driver\n");

    // メジャー番号を動的に割り当て
    major_number = register_chrdev(0, DEVICE_NAME, &fops);
    if (major_number < 0) {
        pr_err("Failed to register device\n");
        return major_number;
    }

    // デバイスクラスを作成
    my_char_class = class_create(THIS_MODULE, CLASS_NAME);
    if (IS_ERR(my_char_class)) {
        pr_err("Failed to create class\n");
        unregister_chrdev(major_number, DEVICE_NAME);
        return PTR_ERR(my_char_class);
    }

    // デバイスを作成
    my_char_device = device_create(my_char_class, NULL,
                                   MKDEV(major_number, 0),
                                   NULL, DEVICE_NAME);
    if (IS_ERR(my_char_device)) {
        pr_err("Failed to create device\n");
        class_destroy(my_char_class);
        unregister_chrdev(major_number, DEVICE_NAME);
        return PTR_ERR(my_char_device);
    }

    pr_info("Character device registered with major number %d\n", major_number);
    return 0;
}

static void __exit my_char_exit(void)
{
    device_destroy(my_char_class, MKDEV(major_number, 0));
    class_unregister(my_char_class);
    class_destroy(my_char_class);
    unregister_chrdev(major_number, DEVICE_NAME);
    pr_info("Character device unregistered\n");
}

MODULE_AUTHOR("Your Name");
MODULE_DESCRIPTION("Simple Character Device Driver");
MODULE_LICENSE("GPL");
MODULE_VERSION("1.0");

module_init(my_char_init);
module_exit(my_char_exit);
```

#### 3.2 GPIOドライバの実装

`meta-custom/recipes-kernel/gpio-driver/files/gpio_driver.c`:
```c
#include <linux/module.h>
#include <linux/platform_device.h>
#include <linux/gpio/consumer.h>
#include <linux/of_device.h>
#include <linux/sysfs.h>

struct gpio_device {
    struct gpio_desc *gpio;
    const char *name;
};

static ssize_t gpio_show(struct device *dev, struct device_attribute *attr,
                        char *buf)
{
    struct gpio_device *gdev = dev_get_drvdata(dev);
    int value = gpiod_get_value(gdev->gpio);
    return sprintf(buf, "%d\n", value);
}

static ssize_t gpio_store(struct device *dev, struct device_attribute *attr,
                         const char *buf, size_t count)
{
    struct gpio_device *gdev = dev_get_drvdata(dev);
    int value;

    if (sscanf(buf, "%d", &value) != 1)
        return -EINVAL;

    gpiod_set_value(gdev->gpio, !!value);
    return count;
}

static DEVICE_ATTR(gpio_state, 0644, gpio_show, gpio_store);

static const struct of_device_id gpio_dt_ids[] = {
    { .compatible = "my_custom,jetson_gpio" },
    { /* sentinel */ }
};
MODULE_DEVICE_TABLE(of, gpio_dt_ids);

static int gpio_probe(struct platform_device *pdev)
{
    struct gpio_device *gdev;
    struct device *dev = &pdev->dev;

    gdev = devm_kzalloc(dev, sizeof(*gdev), GFP_KERNEL);
    if (!gdev)
        return -ENOMEM;

    // Device Treeから GPIO を取得
    gdev->gpio = devm_gpiod_get(dev, NULL, GPIOD_OUT_LOW);
    if (IS_ERR(gdev->gpio)) {
        dev_err(dev, "Failed to get GPIO\n");
        return PTR_ERR(gdev->gpio);
    }

    gdev->name = dev_name(dev);
    platform_set_drvdata(pdev, gdev);

    // sysfs属性を作成
    device_create_file(dev, &dev_attr_gpio_state);

    dev_info(dev, "GPIO driver probe successful\n");
    return 0;
}

static int gpio_remove(struct platform_device *pdev)
{
    struct device *dev = &pdev->dev;
    device_remove_file(dev, &dev_attr_gpio_state);
    dev_info(dev, "GPIO driver removed\n");
    return 0;
}

static struct platform_driver gpio_driver = {
    .driver = {
        .name = "my_jetson_gpio_driver",
        .of_match_table = gpio_dt_ids,
    },
    .probe = gpio_probe,
    .remove = gpio_remove,
};

module_platform_driver(gpio_driver);

MODULE_AUTHOR("Your Name");
MODULE_DESCRIPTION("Jetson Nano GPIO Driver");
MODULE_LICENSE("GPL");
MODULE_VERSION("1.0");
```

---

### Phase 4: 組み込みLinux最適化

#### 4.1 ルートファイルシステムのカスタマイズ

`conf/local.conf` に追加:
```conf
# 追加パッケージをイメージに含める
IMAGE_INSTALL:append = " \
    openssh \
    openssh-sftp-server \
    openssh-scp \
    curl \
    wget \
    git \
    nano \
    vim \
    htop \
    dnsmasq \
"

# 開発ツールも含める場合
IMAGE_INSTALL:append = " \
    build-essential \
    kernel-devsrc \
    kernel-modules \
"

# イメージタイプ（通常は deb）
IMAGE_FSTYPES = "tar.bz2 ext4 wic wic.gz"
```

#### 4.2 カスタムレシピ でアプリケーション追加

`meta-custom/recipes-apps/my-app/my-app_1.0.bb`:
```bb
SUMMARY = "My Custom Application for Jetson Nano"
DESCRIPTION = "Custom embedded application"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://LICENSE;md5=58dfa7d7cf43ea5b2a90c8a2d9c8c7d8"

SRC_URI = "git://github.com/yourname/my-app.git;branch=main"
SRCREV = "AUTOINC"

S = "${WORKDIR}/git"

do_compile() {
    ${CC} ${CFLAGS} ${LDFLAGS} -o my-app src/*.c
}

do_install() {
    install -d ${D}${bindir}
    install -m 0755 my-app ${D}${bindir}/
}
```

#### 4.3 イメージサイズの最適化

```conf
# デバッグシンボル削除
INHIBIT_PACKAGE_STRIP = "0"
INHIBIT_PACKAGE_DEBUG_SPLIT = "0"

# 不要なドキュメント削除
IMAGE_ROOTFS_EXTRA_SPACE = "0"

# 最小限のLocaleのみ
IMAGE_LINGUAS = "ja en"

# 最小限のFonts
DISTRO_FEATURES:remove = "x11"
```

---

### Phase 5: ROS 2 統合

#### 5.1 ROS 2メタレイヤーのセットアップ

```bash
# コンテナ内で実行
cd poky

# ROS メタレイヤーをクローン
git clone https://github.com/ros-infrastructure/meta-ros.git
git clone -b humble https://github.com/ros-infrastructure/meta-ros.git

# source oe-init-build-env ../build
```

#### 5.2 bblayers.conf に ROS レイヤーを追加

```conf
BBLAYERS ?= " \
  ${TOPDIR}/../poky/meta \
  ${TOPDIR}/../poky/meta-poky \
  ${TOPDIR}/../poky/meta-yocto-bsp \
  ${TOPDIR}/../poky/meta-tegra \
  ${TOPDIR}/../poky/meta-ros/meta-ros2-humble \
  ${TOPDIR}/../meta-custom \
"
```

#### 5.3 ROS 2パッケージをイメージに追加

`conf/local.conf` に追加:
```conf
# ROS 2 Humble
ROS_DISTRO = "humble"

# ROS 2 コア
IMAGE_INSTALL:append = " \
    ros-core \
    ros-dev-tools \
    colcon-common-extensions \
"

# 追加の ROS 2 パッケージ
IMAGE_INSTALL:append = " \
    ros-rclpy \
    ros-rclcpp \
    ros-geometry2 \
"

# Jetson用 GPU サポート
IMAGE_INSTALL:append = " \
    cuda-libraries \
    tensorrt \
"
```

#### 5.4 カスタム ROS 2 ノードの開発

`meta-custom/recipes-ros/my-ros-node/my-ros-node_1.0.bb`:
```bb
SUMMARY = "My Custom ROS 2 Node"
DESCRIPTION = "ROS 2 node for Jetson Nano"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=86d3f3a95c324c9479bd8986968f4327"

SRC_URI = "git://github.com/yourname/my-ros-node.git;branch=main"
SRCREV = "AUTOINC"

DEPENDS = "rclcpp rclpy sensor-msgs std-msgs"

S = "${WORKDIR}/git"

inherit colcon
```

`meta-custom/recipes-ros/my-ros-node/files/my_node.cpp`:
```cpp
#include <rclcpp/rclcpp.hpp>
#include <std_msgs/msg/string.hpp>

class MyNode : public rclcpp::Node {
public:
    MyNode() : Node("my_node") {
        publisher_ = this->create_publisher<std_msgs::msg::String>(
            "topic", 10);
        
        timer_ = this->create_wall_timer(
            std::chrono::milliseconds(500),
            [this]() { this->publish_message(); });
    }

private:
    void publish_message() {
        auto msg = std::make_unique<std_msgs::msg::String>();
        msg->data = "Hello from Jetson Nano!";
        publisher_->publish(std::move(msg));
    }

    rclcpp::Publisher<std_msgs::msg::String>::SharedPtr publisher_;
    rclcpp::TimerBase::SharedPtr timer_;
};

int main(int argc, char **argv) {
    rclcpp::init(argc, argv);
    auto node = std::make_shared<MyNode>();
    rclcpp::spin(node);
    rclcpp::shutdown();
    return 0;
}
```

---

## 🛠️ 実践的な開発ワークフロー

### カスタムレイヤーの作成

```bash
# meta-customを作成
yocto-layer create meta-custom

# レイヤーの構造
meta-custom/
├── COPYING.MIT
├── README.md
├── conf/
│   ├── layer.conf
│   └── distro/
├── recipes-apps/
│   └── my-app/
│       ├── my-app_1.0.bb
│       └── files/
├── recipes-kernel/
│   ├── linux/
│   │   ├── linux-tegra_%.bbappend
│   │   └── files/
│   └── hello-module/
├── recipes-connectivity/
│   └── my-service/
└── recipes-ros/
    └── my-node/
```

### 段階的なビルド・テスト

```bash
# Phase 1: 基本イメージビルド
bitbake core-image-minimal

# Phase 2: カーネルモジュール追加
bitbake hello-module

# Phase 3: カスタムアプリ追加
bitbake my-app

# Phase 4: 完全なイメージ生成
bitbake core-image-full-cmdline

# 段階的なテスト・デバッグが効率的
```

---

## 📌 重要なポイント

1. **段階的に学習**: 各Phaseごとに実装・テストを繰り返す
2. **ドキュメント**: レシピのコメントは大事（将来の参考のため）
3. **バージョン管理**: Git でレイヤーを管理
4. **テストボード**: 最初は Jetson Nano 開発キットで検証
5. **キャッシュ活用**: ビルド時間短縮のため SSTATE_DIR を活用

---

## 🔗 参考資料

- Yocto Project Docs: https://docs.yoctoproject.org/
- Linux Kernel Docs: https://www.kernel.org/doc/
- ROS 2 Documentation: https://docs.ros.org/en/humble/
- OE4T meta-tegra: https://github.com/OE4T/meta-tegra
- Jetson Nano Developer Kit: https://developer.nvidia.com/jetson-nano-developer-kit

---

**最終更新**: 2026-12-27
