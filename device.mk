#
# Copyright (C) 2025 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Enable updating of APEXes
$(call inherit-product, $(SRC_TARGET_DIR)/product/updatable_apex.mk)

# A/B - Virtual A/B with compression + userspace snapshots (snapuserd)
# Stock vendor.prop proves this device is VAB: ro.virtual_ab.compression.enabled=true
# and ro.virtual_ab.userspace.snapshots.enabled=true. super is 6,50 GiB total and the
# single-slot partition set already fills 6,43 GiB, so a real second slot can never fit.
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/compression.mk)

PRODUCT_PACKAGES += \
    android.hardware.boot@1.2-impl.recovery \
    android.hardware.boot@1.2-service

PRODUCT_PACKAGES += \
    update_engine \
    update_engine_sideload \
    update_verifier

PRODUCT_PACKAGES += \
    checkpoint_gc \
    otapreopt_script

# API levels
PRODUCT_SHIPPING_API_LEVEL := 31

# fastbootd
PRODUCT_PACKAGES += \
    android.hardware.fastboot@1.1-impl-mock \
    fastbootd

# Health (Open-source MTK AIDL Health HAL)
PRODUCT_PACKAGES += \
    android.hardware.health-service.mediatek \
    android.hardware.health-service.mediatek-recovery

# Hybrid Open-Source AIDL HALs (non-colliding with vendor_infinix_x669c)
PRODUCT_PACKAGES += \
    android.hardware.bluetooth-service.mediatek \
    android.hardware.bluetooth.audio-impl \
    android.hardware.drm-service.clearkey \
    android.hardware.light-service.lineage \
    android.hardware.power-service.lineage-libperfmgr \
    android.hardware.thermal-service.mediatek \
    android.hardware.usb-service.mediatek \
    android.hardware.usb.gadget-service.mediatek \
    android.hidl.allocator@1.0-service

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/powerhint_mt6765.json:$(TARGET_COPY_OUT_VENDOR)/etc/powerhint_mt6765.json \
    $(LOCAL_PATH)/configs/thermal_info_config.json:$(TARGET_COPY_OUT_VENDOR)/etc/thermal_info_config.json

# Hybrid AIDL Wi-Fi stack (Android 17 packages/modules/Wifi is AIDL-only)
PRODUCT_PACKAGES += \
    android.hardware.wifi-service \
    hostapd \
    libwifi-hal-wrapper \
    wpa_supplicant

$(call soong_config_set_bool,wpa_supplicant_8,wifi_hidl_unified_supplicant_service_rc_entry,true)
$(call soong_config_set_bool,mediatek_wifi_hal,use_pre_u_qpr2_struct,true)
$(call soong_config_set_bool,mediatek_wifi_hal,use_pre_baklava_qpr0_struct,true)

# Legacy MTK ION & Frameworks / IMS compat
$(call soong_config_set_bool,libion,legacy_impl,true)
$(call inherit-product-if-exists, hardware/lineage/compat/frameworks/compat.mk)
$(call inherit-product-if-exists, hardware/mediatek/frameworks/mediatek-frameworks.mk)

# Stock Android 12 (VNDK 31) vendor compatibility & FCM 5/6 matrices
PRODUCT_EXTRA_VNDK_VERSIONS := 31
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false
PRODUCT_PACKAGES += \
    x669c_vendor_compat_libs \
    compatibility_matrix.5.xml \
    compatibility_matrix.6.xml

# Overlays
PRODUCT_ENFORCE_RRO_TARGETS := *

# Partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Product characteristics
PRODUCT_CHARACTERISTICS := default

# Rootdir
PRODUCT_PACKAGES += \
    init.insmod.sh \

PRODUCT_PACKAGES += \
    fstab.enableswap \
    fstab.mt6765 \
    factory_init.connectivity.common.rc \
    factory_init.connectivity.rc \
    factory_init.project.rc \
    factory_init.rc \
    init.aee.rc \
    init.ago.rc \
    init.cgroup.rc \
    init.connectivity.common.rc \
    init.connectivity.rc \
    init.modem.rc \
    init.mt6765.rc \
    init.mt6765.usb.rc \
    init.project.rc \
    init.sensor_1_0.rc \
    init_connectivity.rc \
    meta_init.connectivity.common.rc \
    meta_init.connectivity.rc \
    meta_init.modem.rc \
    meta_init.project.rc \
    meta_init.rc \
    meta_init.vendor.rc \
    multi_init.rc \
    init.recovery.mt6765.rc \

# X669C tidak punya partisi /odm, jadi manifest radio dual-SIM dipasang sebagai
# fragment VINTF di vendor/etc/vintf/manifest/ (modul prebuilt_etc di Android.bp).
PRODUCT_PACKAGES += \
    manifest_radio_dsds

# First stage fstab and AVB keys.
# X669C boots with BOARD_USES_RECOVERY_AS_BOOT, so the boot image ramdisk is the
# recovery ramdisk. Vendor_boot is empty on this device (all zeros), so first stage
# init (after SwitchRoot /first_stage_ramdisk when androidboot.force_normal_boot=1)
# can only find the fstab if it is baked into that ramdisk. Without it first stage
# mount fails and the ROM never reaches /system.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/fstab.enableswap:$(TARGET_COPY_OUT_RECOVERY)/root/first_stage_ramdisk/fstab.enableswap \
    $(LOCAL_PATH)/rootdir/etc/fstab.mt6765:$(TARGET_COPY_OUT_RECOVERY)/root/fstab.mt6765 \
    $(LOCAL_PATH)/rootdir/etc/fstab.mt6765:$(TARGET_COPY_OUT_RECOVERY)/root/first_stage_ramdisk/fstab.mt6765 \
    $(LOCAL_PATH)/rootdir/etc/avb/q-gsi.avbpubkey:$(TARGET_COPY_OUT_RECOVERY)/root/avb/q-gsi.avbpubkey \
    $(LOCAL_PATH)/rootdir/etc/avb/r-gsi.avbpubkey:$(TARGET_COPY_OUT_RECOVERY)/root/avb/r-gsi.avbpubkey \
    $(LOCAL_PATH)/rootdir/etc/avb/s-gsi.avbpubkey:$(TARGET_COPY_OUT_RECOVERY)/root/avb/s-gsi.avbpubkey \
    $(LOCAL_PATH)/rootdir/etc/avb/q-gsi.avbpubkey:$(TARGET_COPY_OUT_RECOVERY)/root/first_stage_ramdisk/avb/q-gsi.avbpubkey \
    $(LOCAL_PATH)/rootdir/etc/avb/r-gsi.avbpubkey:$(TARGET_COPY_OUT_RECOVERY)/root/first_stage_ramdisk/avb/r-gsi.avbpubkey \
    $(LOCAL_PATH)/rootdir/etc/avb/s-gsi.avbpubkey:$(TARGET_COPY_OUT_RECOVERY)/root/first_stage_ramdisk/avb/s-gsi.avbpubkey

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH) \
    hardware/google/interfaces \
    hardware/google/pixel/pixelstats \
    hardware/google/pixel/power-libperfmgr \
    hardware/google/pixel/thermal \
    hardware/lineage/interfaces/power-libperfmgr \
    hardware/mediatek \
    hardware/mediatek/libmtkperf_client

# Inherit the proprietary files
$(call inherit-product, vendor/infinix/x669c/x669c-vendor.mk)
