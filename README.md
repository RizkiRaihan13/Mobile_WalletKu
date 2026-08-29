# DompetKu - Aplikasi Expense Tracker (Flutter) 💰📊

Aplikasi pencatat keuangan pribadi modern dan lengkap yang dibangun menggunakan framework **Flutter** dan **Dart**. Aplikasi ini mendukung pencatatan pemasukan & pengeluaran, manajemen kategori kustom, pelacakan anggaran bulanan, serta visualisasi statistik keuangan secara interaktif.

---

## ✨ Fitur Utama

1. **Pencatatan Transaksi (Pemasukan & Pengeluaran)**
   - Input cepat nominal, judul transaksi, kategori, tanggal & waktu, metode pembayaran, dan catatan.
   - Pilihan tipe transaksi: **Pemasukan** (*Income*) dan **Pengeluaran** (*Expense*).
   - Format mata uang Rupiah (`Rp 150.000`) dengan kalkulasi otomatis.
   - Edit dan Hapus transaksi dengan konfirmasi dialog serta fitur swipe-to-delete.

2. **Manajemen Kategori Kustom**
   - Kategori bawaan lengkap untuk Pengeluaran (Makanan & Minuman, Transportasi, Belanja, Tagihan, Tempat Tinggal, Hiburan, Kesehatan, Pendidikan, Hadiah, dll) dan Pemasukan (Gaji, Freelance, Investasi, Bonus, Usaha, dll).
   - Tambah dan edit kategori kustom dengan **30+ pilihan ikon** dan **12 palet warna**.
   - Validasi keamanan: kategori bawaan dan kategori yang sedang memiliki transaksi terlindungi dari penghapusan tidak disengaja.

3. **Statistik & Visualisasi Grafik Interaktif**
   - **Pie / Doughnut Chart** (`fl_chart`): visualisasi persentase pengeluaran & pemasukan per kategori.
   - **Bar Chart (Tren 6 Bulan)**: perbandingan riwayat pemasukan vs pengeluaran antar bulan.
   - **KPI Keuangan**: Ringkasan Total Pemasukan, Total Pengeluaran, Saldo Bersih, dan Tingkat Tabungan (*Savings Rate* %).
   - **Rincian Peringkat Kategori**: daftar terurut pengeluaran terbesar dengan progress bar visual.

4. **Target Anggaran Bulanan (Budgeting)**
   - Atur batas pengeluaran bulanan Anda.
   - Progress bar indikator penggunaan anggaran (*Terkendali*, *Hampir Habis / >80%*, atau *Melebihi Batas*).
   - Indikator sisa saldo anggaran secara *real-time*.

5. **Penyaringan & Pencarian Lengkap (Filter & Search)**
   - Pencarian cerdas berdasarkan judul transaksi, catatan, maupun metode pembayaran.
   - Filter berdasarkan periode: *Hari Ini, Minggu Ini, Bulan Ini, Tahun Ini, Semua Waktu, atau Kustom Rentang Tanggal*.
   - Filter berdasarkan jenis transaksi (Semua, Pengeluaran, Pemasukan) dan Kategori.
   - Pengelompokan transaksi per hari dengan total nominal harian.

6. **Tampilan & Penyimpanan Data Lokal**
   - Dukungan tema: **Mode Terang (Light Mode)**, **Mode Gelap (Dark Mode)**, atau **Ikuti Sistem**.
   - Penyimpanan database lokal menggunakan **SQLite** (`sqflite` & `sqflite_common_ffi`), bekerja secara offline tanpa memerlukan internet.
   - State management menggunakan **Provider** yang terstruktur, rapi, dan modular.

---

## 📁 Struktur Direktori Proyek

```
lib/
├── main.dart                                   # Entrypoint aplikasi & MultiProvider setup
├── core/
│   ├── constants/
│   │   ├── app_colors.dart                     # Palet warna & tema warna
│   │   └── app_constants.dart                  # Konstanta aplikasi & opsi metode pembayaran
│   ├── theme/
│   │   └── app_theme.dart                      # Konfigurasi ThemeData (Light & Dark)
│   └── utils/
│       ├── currency_formatter.dart             # Formatter mata uang IDR (Rupiah)
│       ├── date_formatter.dart                 # Formatter tanggal & waktu lokal Indonesia
│       └── icon_helper.dart                    # Pemetaan & seleksi ikon kategori
├── data/
│   ├── database/
│   │   └── database_helper.dart                # SQLite database helper & CRUD queries
│   └── models/
│       ├── budget_model.dart                   # Model target anggaran bulanan
│       ├── category_model.dart                 # Model kategori & default seeding
│       └── transaction_model.dart              # Model transaksi
├── providers/
│   ├── budget_provider.dart                    # State provider target anggaran
│   ├── category_provider.dart                  # State provider manajemen kategori
│   ├── theme_provider.dart                     # State provider tema (Light/Dark/System)
│   └── transaction_provider.dart               # State provider transaksi & metrik statistik
├── screens/
│   ├── main_navigation_screen.dart             # Bottom navigation bar & dock FAB
│   ├── dashboard/
│   │   ├── dashboard_screen.dart               # Halaman Beranda / Ringkasan
│   │   └── widgets/
│   │       ├── balance_card.dart               # Kartu saldo & perbandingan masuk/keluar
│   │       ├── budget_progress_card.dart       # Kartu progress anggaran bulanan
│   │       ├── quick_actions.dart              # Tombol aksi cepat
│   │       └── recent_transactions.dart        # Daftar transaksi terbaru
│   ├── transactions/
│   │   ├── add_edit_transaction_screen.dart    # Form input / edit transaksi
│   │   ├── transaction_detail_modal.dart       # Modal detail transaksi
│   │   ├── transaction_list_screen.dart        # Halaman daftar transaksi lengkap
│   │   └── widgets/
│   │       ├── transaction_filter_sheet.dart   # Bottom sheet filter multi-parameter
│   │       └── transaction_item_card.dart      # Komponen kartu item transaksi
│   ├── statistics/
│   │   ├── statistics_screen.dart              # Halaman statistik & laporan
│   │   └── widgets/
│   │       ├── category_breakdown_list.dart    # Daftar rincian ranking kategori
│   │       ├── category_pie_chart.dart         # Grafik Pie / Donat kategori
│   │       └── income_expense_bar_chart.dart   # Grafik Batang perbandingan 6 bulan
│   ├── categories/
│   │   ├── add_edit_category_dialog.dart       # Dialog tambah/edit kategori
│   │   └── category_management_screen.dart     # Halaman kelola kategori
│   └── settings/
│       └── settings_screen.dart                # Halaman pengaturan tema & kelola data
└── widgets/
    ├── confirmation_dialog.dart                # Dialog konfirmasi aksi
    ├── custom_text_field.dart                  # Text field kustom
    └── empty_state_view.dart                   # Komponen tampilan kosong (Empty State)
```

---

## 🚀 Cara Menjalankan Aplikasi

### 1. Prasyarat
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (versi 3.0.0 atau lebih baru).
- Emulator Android / iOS atau perangkat fisik yang terhubung (atau Chrome / Windows Desktop).

### 2. Mengunduh Dependencies
Jalankan perintah berikut di terminal root proyek:
```bash
flutter pub get
```

### 3. Menjalankan Aplikasi
```bash
# Menjalankan di perangkat/emulator aktif:
flutter run

# Menjalankan di Chrome (Web):
flutter run -d chrome

# Menjalankan di Windows Desktop:
flutter run -d windows
```

### 4. Menjalankan Unit Tests
```bash
flutter test
```
