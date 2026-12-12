#
# Copyright (C) 2025 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/infinix/x669c

# A/B
AB_OTA_UPDATER := true
AB_OTA_PARTITIONS := boot system system_ext product vendor odm vbmeta
BOARD_USES_RECOVERY_AS_BOOT := true
# Virtual A/B: stock device has a 32 MiB metadata partition used for snapshot state
BOARD_USES_METADATA_PARTITION := true
# Package assert: recovery compares against ro.product.device of the installed ROM.
# crDroid builds as "x669c", stock recovery/Fox expects "X669C" -> accept both so the
# OTA zip can be flashed straight from recovery instead of manual sideload headers.
TARGET_OTA_ASSERT_DEVICE := x669c,X669C

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 := 
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a53

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv7-a-neon
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a53

# Bootloader
TARGET_BOOTLOADER_BOARD_NAME := Infinix-X669C
TARGET_NO_BOOTLOADER := true

# Display
TARGET_SCREEN_DENSITY := 320

# Kernel
BOARD_BOOTIMG_HEADER_VERSION := 2
BOARD_KERNEL_BASE := 0x40078000
# InnovaTex: X669C LK passes the boot image cmdline straight into /proc/cmdline
# (verified live: "bootopt=64S3,32N2,64N2 buildvariant=user" shows up in the
# middle of the kernel cmdline) but it never adds androidboot.force_normal_boot
# itself. With BOARD_USES_RECOVERY_AS_BOOT := true the boot ramdisk IS the
# recovery ramdisk and it contains /system/bin/recovery, so first stage init
# would take the RECOVERY_MODE branch and skip DoFirstStageMount entirely.
# Without force_normal_boot=1 the ROM therefore lands in recovery instead of
# Android. Setting it here mirrors what the stock boot image does.
# androidboot.selinux=permissive is for bringup only: this tree ships no MTK
# vendor sepolicy yet, so an enforcing first boot would drown in denials.
BOARD_KERNEL_CMDLINE := bootopt=64S3,32N2,64N2 buildvariant=user androidboot.force_normal_boot=1 androidboot.selinux=permissive
BOARD_KERNEL_PAGESIZE := 2048
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOTIMG_HEADER_VERSION)
BOARD_KERNEL_IMAGE_NAME := Image.gz
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_KERNEL_SEPARATED_DTBO := true
TARGET_KERNEL_CONFIG := x669c_defconfig
TARGET_KERNEL_SOURCE := kernel/infinix/x669c

# InnovaTex: classic kernel-build variables for lineage_generator
# (generated_kernel_includes parses these; crDroid product config does
# not set them via BoardConfigKernel.mk like lineage product does).
KERNEL_BUILD_OUT_PREFIX := $(CURDIR)/
KERNEL_MAKE_CMD := make
KERNEL_MAKE_FLAGS :=
KERNEL_ARCH := arm64
KERNEL_CROSS_COMPILE := CROSS_COMPILE=aarch64-linux-gnu-
KERNEL_PATH := $(TARGET_KERNEL_SOURCE)
TARGET_KERNEL_PLATFORM_TARGET :=
TARGET_PREBUILT_KERNEL_HEADERS :=
PATH_OVERRIDE_SOONG := $(shell echo $(TOOLS_PATH_OVERRIDE))
TARGET_MAX_PAGE_SIZE_SUPPORTED :=
# Export the KERNEL_* vars above to soong's lineageVarsPlugin namespace
# (BoardConfigSoong.mk is not included by the crDroid product config chain).
-include vendor/lineage/config/BoardConfigSoong.mk

# Kernel - prebuilt
# InnovaTex: build from source kernel (InnovaTexProject/kernel-x669c-4.19
# branch x669c-source, config x669c_defconfig) so KernelSU-Next +
# NetHunter patches are included. kernel.mk treats any non-empty
# TARGET_FORCE_PREBUILT_KERNEL as forced-prebuilt, so it must stay
# UNSET for source builds (do not set it to false). To fall back to
# the tree prebuilt kernel, set it back to true.
ifeq ($(TARGET_FORCE_PREBUILT_KERNEL),true)
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilts/kernel
TARGET_PREBUILT_DTB := $(DEVICE_PATH)/prebuilts/dtb.img
BOARD_MKBOOTIMG_ARGS += --dtb $(TARGET_PREBUILT_DTB)
BOARD_INCLUDE_DTB_IN_BOOTIMG := 
BOARD_PREBUILT_DTBOIMAGE := $(DEVICE_PATH)/prebuilts/dtbo.img
BOARD_KERNEL_SEPARATED_DTBO := 
endif

# Partitions
BOARD_FLASH_BLOCK_SIZE := 131072 # (BOARD_KERNEL_PAGESIZE * 64)
BOARD_BOOTIMAGE_PARTITION_SIZE := 33554432
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_ODM := odm
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
BOARD_DTBOIMG_PARTITION_SIZE := 8388608
BOARD_SUPER_PARTITION_SIZE := 6974062592 # stock super size
BOARD_SUPER_PARTITION_GROUPS := infinix_dynamic_partitions
BOARD_INFINIX_DYNAMIC_PARTITIONS_PARTITION_LIST := system system_ext product vendor odm
BOARD_INFINIX_DYNAMIC_PARTITIONS_SIZE := 6969868288 # super size - 4MiB metadata overhead

DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE := $(DEVICE_PATH)/compatibility_matrix.xml

# InnovaTex: kernel modules go to system partition (consistent file_list + systemimage dep on kernel target)
NEED_KERNEL_MODULE_SYSTEM := true

# Platform
TARGET_BOARD_PLATFORM := mt6765

# Properties
TARGET_SYSTEM_PROP += $(DEVICE_PATH)/system.prop
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop
TARGET_PRODUCT_PROP += $(DEVICE_PATH)/product.prop
TARGET_SYSTEM_EXT_PROP += $(DEVICE_PATH)/system_ext.prop
TARGET_ODM_PROP += $(DEVICE_PATH)/odm.prop
TARGET_ODM_DLKM_PROP += $(DEVICE_PATH)/odm_dlkm.prop
TARGET_VENDOR_DLKM_PROP += $(DEVICE_PATH)/vendor_dlkm.prop

# Recovery
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/rootdir/etc/fstab.enableswap
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true

# Security patch level
VENDOR_SECURITY_PATCH := 2023-02-01

# Verified Boot
BOARD_AVB_ENABLE := true
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3

# VINTF
DEVICE_MANIFEST_FILE += $(DEVICE_PATH)/manifest.xml

# Inherit the proprietary files
include vendor/infinix/x669c/BoardConfigVendor.mk
