# Pasar Splendid

Aplikasi Flutter Pasar Splendid menggunakan struktur feature-first dengan pemisahan Clean Architecture. UI yang sudah ada tetap dipertahankan; state dan aturan fitur ditempatkan di ViewModel serta Use Case agar dapat dikembangkan terpisah dari widget.

## Alur arsitektur

```text
View → ViewModel → Use Case → Repository (kontrak) ← Repository (data)
                         ↓
                    Entity / Model
```

- **Presentation** berisi halaman dan ViewModel. Halaman mengirim aksi ke ViewModel dan menampilkan state.
- **Domain** berisi entity, kontrak repository, serta use case. Lapisan ini tidak bergantung pada Flutter atau sumber data.
- **Data** berisi implementasi repository. Saat ini implementasinya memakai data sementara di memori.
- `lib/app/app_dependencies.dart` menjadi composition root: membuat repository konkret, use case, lalu ViewModel.
- `lib/app/app_scope.dart` menyediakan dependency aplikasi ke halaman tanpa membuat repository di dalam widget.

## Struktur fitur

```text
lib/
├── app/
│   ├── app.dart
│   ├── app_dependencies.dart
│   └── app_scope.dart
├── core/widgets/
└── features/
    ├── auth/{data,domain,presentation}
    ├── community/{data,domain,presentation}
    ├── home/presentation
    ├── map/{data,domain,presentation}
    ├── market/{data,domain,presentation}
    ├── settings/{data,domain,presentation}
    └── utility/presentation
```

## Contoh alur fitur

- Login dan pendaftaran: `LoginPage` / `RegisterPage` → `AuthViewModel` → `SignIn` / `RegisterAccount` → `AuthRepository` → `InMemoryAuthRepository`.
- Katalog pasar dan pencarian: halaman → `MarketViewModel` / `SearchViewModel` → use case → `MarketRepository` → `InMemoryMarketRepository`.
- Interaksi komunitas, peta, dan pengaturan memakai pola ViewModel dan repository yang sama.

## Batasan data

Repository saat ini menyimpan data di memori. Karena itu, akun demo, pilihan pasar, pesan, komentar, suka, dan pengaturan akan kembali ke nilai awal setelah aplikasi dimulai ulang. Proyek belum menggunakan API, database lokal, atau backend.

## Menjalankan aplikasi

Gunakan Flutter SDK, lalu jalankan:

```sh
flutter pub get
flutter run
```
# Pasar Splendid Flutter App

Aplikasi membaca data publik dari backend panel admin, sehingga keduanya memakai database MySQL/MariaDB yang sama. Backend perlu berjalan pada port 4000.

## Menjalankan pada komputer yang sama

```powershell
flutter pub get
flutter run
```

Flutter Web dan Windows memakai `http://localhost:4000/api`; Android Emulator memakai `http://10.0.2.2:4000/api`. Jalankan MySQL, backend admin, dan frontend admin pada terminal terpisah.

Untuk perangkat Android fisik, arahkan aplikasi ke alamat IP komputer yang menjalankan backend:

```powershell
flutter run --dart-define=SPLENDID_API_BASE_URL=http://192.168.1.10:4000/api
```

Ganti `192.168.1.10` dengan alamat IPv4 komputer. Pastikan perangkat dan komputer berada di jaringan yang sama dan firewall mengizinkan port 4000.

Katalog bunga, burung, ikan, hewan, perlengkapan, promo, stan, kiriman komunitas, dan lokasi pasar dibaca dari endpoint publik backend. Pengguna, inventaris, dan data admin tidak dibuka ke aplikasi.
