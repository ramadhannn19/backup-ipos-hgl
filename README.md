# Backup IPOS HGL

Aplikasi kasir cadangan saat IPOS5 mengalami gangguan. Aplikasi ini tidak terhubung ke IPOS5; transaksi perlu diinput ulang ketika server normal.

## Fitur tahap pertama

- Dashboard dengan status offline dan ringkasan transaksi hari ini.
- Form transaksi dengan pelanggan UMUM atau GROSIR, nama pelanggan opsional, dan harga produk yang diisi manual.
- Keranjang dengan penyesuaian jumlah, hapus produk, dan grand total.
- Riwayat transaksi sementara dan data contoh yang diberi label.
- Pengaturan dasar.

Transaksi yang dibuat pada tahap ini hanya tersimpan selama aplikasi terbuka. SQLite dan printer belum tersedia.

## Menjalankan

```sh
flutter pub get
flutter run
```

Pilih perangkat Android atau emulator saat menjalankan `flutter run`.

Nama paket Dart: `backup_ipos_hgl`.
