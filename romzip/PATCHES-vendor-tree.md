# Patch wajib di dalam pohon vendor/infinix/x669c

`vendor/infinix/x669c/x669c-vendor.mk` itu file hasil generate (extract-files.sh /
setup-makefiles.sh). Kalau vendor tree dibangun ulang dari blob, dua perubahan di
bawah ini HILANG dan build atau runtime bisa rusak. Ditulis oleh opencode.

## 1. manifest_dsds.xml tidak boleh lewat PRODUCT_COPY_FILES

X669C tidak punya partisi `/odm` sungguhan (by-name tanpa `odm`, metadata super
stok cuma berisi `system_a system_ext_a product_a vendor_a`), jadi file apa pun
yang dipasang ke `/odm` tidak pernah muncul saat runtime. Padahal HAL radio
(`android.hardware.radio`, `IRadio`, `ISap`, `IRadioOp`, ekstensi MediaTek
`vendor.mediatek.hardware.mtkradioex`) dideklarasikan HANYA di empat manifest odm:

```
vendor/infinix/x669c/proprietary/odm/etc/vintf/manifest_dsds.xml
vendor/infinix/x669c/proprietary/odm/etc/vintf/manifest_qsqs.xml
vendor/infinix/x669c/proprietary/odm/etc/vintf/manifest_ss.xml
vendor/infinix/x669c/proprietary/odm/etc/vintf/manifest_tsts.xml
```

Manifest dual-SIM sudah dipasang sebagai fragment VINTF lewat modul
`prebuilt_etc` di `device/infinix/x669c/Android.bp` (nama modul
`manifest_radio_dsds`, sumber `device/infinix/x669c/rootdir/etc/vintf/manifest_radio_dsds.xml`,
tujuan `vendor/etc/vintf/manifest/manifest_radio_dsds.xml`), dan modulnya masuk
`PRODUCT_PACKAGES` di `device.mk`.

Jadi baris ini TIDAK BOLEH ada di `x669c-vendor.mk`:

```make
PRODUCT_COPY_FILES += \
    vendor/infinix/x669c/proprietary/odm/etc/vintf/manifest_dsds.xml:$(TARGET_COPY_OUT_VENDOR)/etc/vintf/manifest/manifest_radio_dsds.xml
```

Kalau muncul lagi, build langsung gagal dengan pesan:

```
VINTF metadata found in PRODUCT_COPY_FILES: ... use DEVICE_MANIFEST_FILE /
DEVICE_MATRIX_FILE / vintf_compatibility_matrix / vintf_fragments instead!
```

`ODM_MANIFEST_FILES += ...` boleh tetap ada seperti bawaan vendor setup, karena
itu mekanisme build (bukan copy file biasa) dan tidak pernah dipasang ke /odm
saat flash.

## 2. Cek ulang setelah regenerasi

```
grep -n "manifest_dsds" vendor/infinix/x669c/x669c-vendor.mk
```

Harus cuma muncul di daftar `ODM_MANIFEST_FILES`, tidak di `PRODUCT_COPY_FILES`.
