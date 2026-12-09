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
