# JosBook Mobile

Aplikasi Flutter/Dart untuk siswa yang terhubung ke API Laravel website JosBook. Data siswa dibaca dan perubahan profil/notifikasi dikirim lewat REST API; aplikasi tidak mengakses MySQL secara langsung.

## Menjalankan dengan backend lokal

1. Pastikan proyek backend Laravel sudah dikonfigurasi agar tersambung ke database sekolah yang digunakan website. Jalankan backend dari folder proyeknya:

   ```powershell
   php artisan serve --host=0.0.0.0 --port=8000
   ```

2. Jalankan aplikasi pada emulator Android:

   ```powershell
   flutter run
   ```

   URL debug bawaan memakai `http://10.0.2.2:8000/api/v1` pada emulator Android dan `http://127.0.0.1:8000/api/v1` pada Flutter Web. Backend lokal mengizinkan origin localhost pada environment Laravel `local` saja. Untuk menjalankan Flutter Web:

   ```powershell
   flutter run -d chrome
   ```

   Untuk HP Android fisik, `10.0.2.2` dan `127.0.0.1` tidak menunjuk ke komputer backend. Hubungkan HP dan komputer ke Wi-Fi yang sama, jalankan backend dengan `--host=0.0.0.0`, lalu gunakan alamat IPv4 komputer (lihat dengan `ipconfig`):

   ```powershell
   flutter run --dart-define=API_BASE_URL=http://192.168.1.8:8000/api/v1
   ```

   Ganti `192.168.1.8` dengan IPv4 komputer yang menjalankan backend. Jika Windows Firewall meminta izin, izinkan koneksi masuk ke port 8000 pada jaringan privat. Rekan yang menguji HP mereka perlu memakai alamat komputer backend yang sama dan berada di jaringan yang dapat menjangkaunya. Jika backend tidak tersedia di jaringan bersama, deploy backend ke server dengan HTTPS lalu gunakan URL HTTPS tersebut; `git pull` aplikasi saja tidak membuat backend lokal dapat diakses dari perangkat lain.

3. Build selain debug harus menerima `API_BASE_URL`; build rilis hanya menerima URL HTTPS:

   ```powershell
   flutter build apk --dart-define=API_BASE_URL=https://api.sekolah.example/api/v1
   ```

Jangan menaruh username/password database atau token rahasia di source code maupun konfigurasi build yang dibagikan. Detail path dan bentuk JSON ada di [docs/api-kontrak.md](docs/api-kontrak.md).

## Pemeriksaan

```powershell
flutter analyze
flutter test
```
