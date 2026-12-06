include $(TOPDIR)/rules.mk

PKG_NAME:=exroot
PKG_VERSION:=1.0.0
PKG_RELEASE:=1
PKG_LICENSE:=GPL-2.0-or-later
PKG_MAINTAINER:=mfranjbar
PKGARCH:=all

include $(INCLUDE_DIR)/package.mk

define Package/exroot
  SECTION:=utils
  CATEGORY:=Utilities
  TITLE:=USB extroot setup utility
  DEPENDS:=+kmod-usb-storage +kmod-usb-storage-uas +usbutils +block-mount +kmod-fs-ext4 +e2fsprogs +parted
endef

define Package/exroot/description
  Installs the exroot command for configuring OpenWrt extroot on a USB drive.
  The command is run manually after package installation.
endef

define Build/Compile
endef

define Package/exroot/install
	$(INSTALL_DIR) $(1)/usr/sbin
	$(INSTALL_BIN) ./files/exroot $(1)/usr/sbin/exroot
endef

$(eval $(call BuildPackage,exroot))
