# Keluarga Kita

Aplikasi keuangan keluarga: Flutter (tema claymorphism pink-ungu) + ASP.NET Core (.NET 10) + SQLite.

## Yang dibutuhkan
- Flutter SDK, .NET 10 SDK, VS Code (ekstensi Flutter + C# Dev Kit)

## Menjalankan
1. Buka folder ini di VS Code.
2. `Terminal > Run Task > Siapkan Flutter (sekali saja)` (membuat folder android/ios/web/windows).
   Jika muncul `app/test/widget_test.dart` bawaan yang error, abaikan: file ini sudah ada dan tidak ditimpa.
3. `Terminal > Run Task > Jalankan Backend`. API hidup di http://localhost:5080 dan membuat `backend/keluarga.db` berisi data contoh.
4. Tekan F5 dan pilih "Aplikasi (Chrome)" atau perangkat lain.

Via terminal:
```
cd backend && dotnet run
cd app && flutter create . --project-name keluarga_kita && flutter pub get && flutter run -d chrome
```

## Catatan
- Emulator Android otomatis memakai 10.0.2.2. HP fisik: ubah `baseUrl` di `app/lib/store.dart` ke IP laptop.
- Belum ada login: semua orang yang bisa membuka API melihat data yang sama. Tambahkan autentikasi sebelum dipakai di internet.
- Uang disimpan sebagai Rupiah bulat (tanpa sen).
