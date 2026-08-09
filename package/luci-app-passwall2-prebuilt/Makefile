include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-passwall2-prebuilt
PKG_VERSION:=26.8.7
PKG_RELEASE:=1

include $(INCLUDE_DIR)/package.mk

define Package/luci-app-passwall2-prebuilt
  SECTION:=luci
  CATEGORY:=LuCI
  SUBMENU:=3. Applications
  TITLE:=Passwall2 with prebuilt proxy cores
  DEPENDS:=+ca-bundle +coreutils +coreutils-base64 +coreutils-nohup +coreutils-timeout +curl +ip-full +kmod-inet-diag +kmod-netlink-diag +kmod-tun +libuci-lua +lua +luci-compat +luci-lib-jsonc +lyaml +resolveip +unzip +luci-lua-runtime
endef

define Package/luci-app-passwall2-prebuilt/description
  Passwall2 26.8.7 UI, Simplified Chinese translation and selected
  aarch64_cortex-a53 proxy cores from the official binary release.
endef

define Build/Compile
endef

define Package/luci-app-passwall2-prebuilt/install
	$(CP) ./files/rootfs/. $(1)/
endef

$(eval $(call BuildPackage,luci-app-passwall2-prebuilt))
