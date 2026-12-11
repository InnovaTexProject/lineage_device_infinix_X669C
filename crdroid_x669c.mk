#
# Copyright (C) 2025 The LineageOS Project
# Adapted for crDroid (Android 17) by InnovaTexProject, 2026-12-10.
# Milestone 1: bootable build. Kernel still uses the tree prebuilt
# (TARGET_FORCE_PREBUILT_KERNEL=true in BoardConfig.mk); switching to
# the InnovaTex kernel source (kernel/infinix/x669c, x669c_defconfig)
# is milestone 2.
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit some common crDroid stuff.
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

# Inherit from FULL-64 device
$(call inherit-product, device/infinix/x669c/device.mk)

PRODUCT_DEVICE := x669c
PRODUCT_NAME := crdroid_x669c
PRODUCT_BRAND := Infinix
PRODUCT_MANUFACTURER := infinix

PRODUCT_GMS_CLIENTID_BASE := android-transsion

PRODUCT_BUILD_PROP_OVERRIDES += \
    PRIVATE_BUILD_DESC="sys_tssi_64_infinix-user 12 SP1A.210812.016 304165 release-keys"

BUILD_FINGERPRINT := Infinix/TSSI/FULL-64:12/SP1A.210812.016/230418V486:user/release-keys
