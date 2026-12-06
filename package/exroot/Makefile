include $(TOPDIR)/rules.mk

PKG_NAME:=exroot
PKG_VERSION:=1.2.0
PKG_RELEASE:=1
PKG_LICENSE:=GPL-3.0-or-later
PKG_MAINTAINER:=mfranjbar
PKGARCH:=all

include $(INCLUDE_DIR)/package.mk

define Package/exroot
  SECTION:=utils
  CATEGORY:=Utilities
  TITLE:=Generic guarded USB extroot setup utility
  DEPENDS:=+kmod-usb-storage +kmod-usb-storage-uas +block-mount +kmod-fs-ext4 +e2fsprogs +parted +blockdev
endef

define Package/exroot/description
  Generic manually-confirmed USB extroot setup for OpenWrt 25.12+.
  Supports common USB block-device naming schemes and is not tied to
  one router model or CPU architecture.
endef

define Build/Compile
endef

define Package/exroot/install
	$(INSTALL_DIR) $(1)/usr/sbin
	$(INSTALL_BIN) ./files/exroot $(1)/usr/sbin/exroot
endef

$(eval $(call BuildPackage,exroot))
