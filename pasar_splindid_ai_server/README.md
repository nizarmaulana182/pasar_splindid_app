# Server chat AI Gemini

Folder server terpisah untuk chat bantuan AI Pasar Splendid. Server memakai Gemini Developer API melalui `generateContent`, dengan API key hanya dibaca dari environment.

## Jalankan server lokal

1. Gunakan Node.js 20 atau lebih baru.
2. Buat API key Gemini di Google AI Studio: https://aistudio.google.com/apikey
3. Salin `.env.example` menjadi `.env` di folder ini, lalu isi `GEMINI_API_KEY`.
4. Jalankan `node --env-file=.env server.mjs` dari folder server ini.
5. Jalankan aplikasi Flutter secara terpisah. Default endpoint aplikasi memakai port 3000; Android emulator memakai `10.0.2.2`, web/desktop memakai `localhost`.

Model `gemini-3.8-flash` dan `gemini-3.1-flash-lite` tercantum pada Free Tier (bergantung ketersediaan dan kuota akun). Server mencoba ulang sekali saat Gemini mengembalikan 503, lalu beralih ke model cadangan `gemini-3.8-flash`. Kuota gratis terbatas dan dapat berubah. Pada Free Tier, Google menyatakan konten dapat dipakai untuk meningkatkan produk; jangan kirim kata sandi, kode verifikasi, atau data pribadi/sensitif.

Server ini ditujukan untuk pengembangan lokal. Sebelum dipasang untuk umum, tambahkan autentikasi akun dan pembatasan penggunaan yang sesuai. Jangan unggah `.env` atau membagikan API key. Informasi resmi kuota gratis ada di https://ai.google.dev/gemini-api/docs/pricing.
