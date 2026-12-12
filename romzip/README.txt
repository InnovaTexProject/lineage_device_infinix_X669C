crDroid 17 untuk Infinix HOT 30i (X669C)
========================================

Cara install
------------
1. HP harus sudah unlocked bootloader dan punya custom recovery (OrangeFox / TWRP).
2. Taruh zip ini di memori internal atau microSD.
3. Masuk recovery, pilih Install, pilih zip ini, swipe untuk flash.
4. Setelah selesai, reboot ke system.

Apa yang ditulis installer
--------------------------
Installer menulis image langsung ke partisi slot aktif (bukan payload.bin),
jadi tidak butuh update_engine dan bisa dipakai recovery apa pun.

  system      -> partisi logis system (slot aktif)
  system_ext  -> partisi logis system_ext
  product     -> partisi logis product
  vendor      -> partisi logis vendor
  odm         -> partisi logis odm
  boot        -> partisi boot (recovery-as-boot, berisi kernel + recovery)
  vbmeta      -> partisi vbmeta (flags 3: verity dan verification mati)

Installer melakukan pengecekan dulu: device harus X669C, semua partisi harus
ada, dan ukuran image harus muat. Kalau ada yang tidak cocok, installer berhenti
SEBELUM menulis apa pun, jadi tidak ada flash setengah jalan.

Peringatan
----------
HP ini memakai super single copy (Virtual A/B), artinya tidak ada slot kedua.
Kalau hasil flash tidak boot, pemulihannya lewat fastboot: flash super.img stok
dan boot.img stok, atau lewat firmware stok lengkap.

Data user (foto, video, chat) tidak disentuh installer ini. Tapi tetap backup
dulu sebelum flash, karena pindah ROM biasanya butuh wipe data dari recovery.

Dibuat oleh opencode untuk Fariz (@InnovaTex).
