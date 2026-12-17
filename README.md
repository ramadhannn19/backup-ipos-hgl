# Backup IPOS HGL

Aplikasi kasir cadangan saat IPOS5 mengalami gangguan. Aplikasi ini tidak terhubung ke IPOS5; transaksi perlu diinput ulang ketika server normal.

## Fitur tahap pertama

- Beranda yang langsung menampilkan form transaksi dan keranjang.
- Form transaksi dengan pelanggan GROSIR (default) atau UMUM, nama pelanggan opsional, dan harga produk yang diisi manual.
- Keranjang dengan penyesuaian jumlah, hapus produk, dan grand total.
- Riwayat berupa pratinjau struk lengkap; ketuk struk untuk memperbesar dan gunakan gestur zoom.
- Pengaturan dasar.

Transaksi yang dibuat pada tahap ini hanya tersimpan selama aplikasi terbuka. SQLite dan printer belum tersedia.

## Menjalankan

```sh
flutter pub get
flutter run
```

Pilih perangkat Android atau emulator saat menjalankan `flutter run`.

Nama paket Dart: `backup_ipos_hgl`.
