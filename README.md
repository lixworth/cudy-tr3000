[定制教程](https://xiabee.eu.org/customize.html) | [刷写教程](https://xiabee.eu.org/install.html)

<div align=center>
<img src="tr3000.png" height=200px align="center">
</div>

---

## immortalwrt 源码

编译自 https://github.com/padavanonly/immortalwrt-mt798x-6.6 ，兼容 Cudy Tr3000 128M 新 flash

---

## TR3000 v1 128M 新版 SN 固件

本仓库的 GitHub Actions 现在默认构建 `128M-Ubootmod`，对应 Cudy TR3000 v1 128M 新版 SN。固件使用 ubootmod 布局，并在 `diy-part2.sh` 中把 UBI 分区和镜像上限从 112M 同步调整为覆盖到 NAND 尾部的 122M：

```sh
reg = <0x5c0000 0x7a40000>;
IMAGE_SIZE := 125184k
```

刷写时必须使用文件名含 `cudy_tr3000-v1-ubootmod-squashfs-sysupgrade.bin` 的镜像，并在 DHCP U-Boot 中选择 **122M/max UBI** 布局。不要把普通 128M 原厂布局或 256M 镜像刷入本机。分区布局和代理应用都发生了变化，首次切换建议不保留旧配置，并提前备份配置和 ART/Factory 等校准分区。

122M 是整个 UBI 分区大小，不等于 LuCI 中显示的可用空间。内核、只读 SquashFS、UBI 管理开销、坏块预留以及预装软件都会占用空间；从 112M 改到 122M 最多只增加约 10M 原始容量。若仍需要远大于几十 MB 的可写空间，应使用 USB 存储配置 extroot，而不是继续扩大 128M NAND 的分区。

---

## DHCP uboot

编译自 https://github.com/weekdaycare/bl-mt798x-dhcpd 感谢大佬开源，兼容新 flash

![](/uboot.png)

128M uboot 为三分区 uboot 支持原厂 ubi 大小 64MB，扩容 ubi 分区 112MB，最大 ubi 分区 122MB

256M uboot 为单分区 uboot

---

## USB 供电控制

上游的最新源码已经打开了默认供电，具体可以见这条 [commit](https://github.com/padavanonly/immortalwrt-mt798x-6.6/commit/86356f8a2f796e5808fda25ce3e3bf6b3cc3278e)

若你想关闭 USB 供电执行命令

```bash
echo 0 > /sys/class/gpio/modem_power/value
```

恢复供电执行命令

```bash
echo 1 > /sys/class/gpio/modem_power/value
```

---

## 第三方软件包

- [Passwall2 26.8.7-1](https://github.com/Openwrt-Passwall/openwrt-passwall2/releases/tag/26.8.7-1)
  - `luci-app-passwall2_26.8.7-r1_all.ipk`
  - `luci-i18n-passwall2-zh-cn_26.8.7_all.ipk`
  - 从 `passwall_packages_ipk_aarch64_cortex-a53.zip` 选取 Xray、sing-box、ChinaDNS-NG、GeoView、TCPing、GeoIP/GeoSite 等组件
- [Bandix](https://github.com/timsaya/luci-app-bandix)
- luci-theme-material（默认主题）
- luci-app-ttyd
- luci-app-upnp
- kmod-usb-net-cdc-ether
- kmod-usb-net-rndis
- kmod-mtd-rw

---

## SSH 连接 Action

可以通过 ssh 连接到 Action 工作流来配置 `menuconfig` 。

---

## 编译注意事项

GitHub Actions 存储有限，大型软件包（如 sing-box 或 alist）建议使用预编译方式，而不是源码编译，即在编译过程中加入已经编译好现成软件包。否则你应该会碰到超长编译时间 + 超出 Action 储存。示例：

本仓库的 Passwall2 已按这一方式处理：`scripts/prepare-passwall2.sh` 下载官方发布文件、校验 SHA-256，只把适合 `aarch64_cortex-a53` 且实际需要的核心解包进固件。OpenClash、Aurora 主题及其配置组件已移除。

```sh
# 创建存储二进制文件的目录
BIN_DIR="$GITHUB_WORKSPACE/openwrt/files/usr/bin"
mkdir -p "$BIN_DIR"

# -------- 下载并解压 xray-core ARM64 -------
echo "Downloading xray-core..."
curl -L -o xray.zip https://github.com/XTLS/Xray-core/releases/download/v25.10.15/Xray-linux-arm64-v8a.zip
unzip -o xray.zip -d "$BIN_DIR"
chmod +x "$BIN_DIR/xray"
rm xray.zip

# -------- 下载并解压 sing-box ARM64 -------
echo "Downloading sing-box..."
curl -L -o sing-box.tar.gz https://github.com/SagerNet/sing-box/releases/download/v1.12.12/sing-box-1.12.12-linux-arm64.tar.gz
TMP_DIR=$(mktemp -d)
tar -xzf sing-box.tar.gz -C "$TMP_DIR"
mv "$TMP_DIR"/sing-box-1.12.12-linux-arm64/sing-box "$BIN_DIR"/sing-box
chmod +x "$BIN_DIR/sing-box"
rm -rf "$TMP_DIR"
rm sing-box.tar.gz
```

---

## Credits

- [bl-mt798x-dhcpd](https://github.com/weekdaycare/bl-mt798x-dhcpd)
- [bl-mt798x](https://github.com/hanwckf/bl-mt798x)
- [immortalwrtwrt](https://github.com/padavanonly/immortalwrt-mt798x-6.6)
- [P3TERX](https://github.com/P3TERX)
- [Microsoft Azure](https://azure.microsoft.com)
- [GitHub Actions](https://github.com/features/actions)
- [OpenWrt](https://github.com/openwrt/openwrt)
- [coolsnowwolf/lede](https://github.com/coolsnowwolf/lede)
- [Mikubill/transfer](https://github.com/Mikubill/transfer)
- [softprops/action-gh-release](https://github.com/softprops/action-gh-release)
- [Mattraks/delete-workflow-runs](https://github.com/Mattraks/delete-workflow-runs)
- [dev-drprasad/delete-older-releases](https://github.com/dev-drprasad/delete-older-releases)
- [peter-evans/repository-dispatch](https://github.com/peter-evans/repository-dispatch)

---

## License

[MIT](https://github.com/P3TERX/Actions-OpenWrt/blob/main/LICENSE) © [**P3TERX**](https://p3terx.com)
