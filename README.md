# Family Attendance

Aplikasi Flutter untuk manajensi kehadiran keluarga dengan sistem check-in berbasis QR code. Aplikasi ini terhubung ke Mock API (Express.js) yang menyediakan endpoint autentikasi, manajemen anggota, event, dan pencatatan kehadiran.

## Fitur Utama

- **Autentikasi** — Login dengan email & password, verifikasi token melalui `/auth/me`, dan logout.
- **Manajemen Anggota** — Lihat, tambah, perbarui, dan hapus data anggota keluarga (khusus `FAMILY_ADMIN`).
- **Manajemen Event** — Lihat dan buat event keluarga.
- **Check-in Kehadiran** — Pencatatan kehadiran anggota melalui scan QR token (khusus `EVENT_COMMITTEE`).
- **Dashboard** — Tampilan selamat datang dengan informasi pengguna dan menu navigasi berdasarkan peran.
- **Role-Based Access Control** — Tiga peran: `FAMILY_ADMIN`, `EVENT_COMMITTEE`, dan `FAMILY_MEMBER`.

## Teknologi

| Komponen | Teknologi |
|----------|-----------|
| Framework | Flutter (SDK ^3.13.7) |
| Bahasa | Dart |
| State Management | Provider (`^6.1.5+1`) |
| HTTP Client | http (`^1.6.0`) |
| Routing | go_router (`^18.1.5`) |
| Mock API | Node.js + Express (`mock-api/server.js`) |
| Arsitektur | Fitur-based dengan pemisahan data, presentation, dan viewmodel |

## Struktur Project

```
lib/
  core/
    config/
      api_config.dart          # Konfigurasi base URL API per platform
    network/
      api_client.dart          # Klien HTTP dengan penanganan respons & token
  features/
    authentication/
      data/
        models/
          auth_user.dart       # Model data pengguna terautentikasi
          auth_response.dart   # Model respons login
        repositories/
          auth_repository.dart # Repositori autentikasi (login, me, logout)
      presentation/
        viewmodels/
          auth_viewmodel.dart  # ViewModel autentikasi (ChangeNotifier)
        views/
          login_screen.dart    # Layar login
    dashboard/
      presentation/
        views/
          dashboard_screen.dart # Layar dashboard setelah login
    members/
      data/
        models/
          member.dart          # Model data anggota keluarga
        repositories/
          member_repository.dart # Repositori CRUD anggota
      presentation/
        viewmodels/
          member_viewmodel.dart # ViewModel manajemen anggota
        views/
          members_screen.dart   # Layar daftar anggota
          member_form_dialog.dart # Dialog form tambah/ubah anggota
main.dart                      # Titik masuk aplikasi & inisialisasi provider

mock-api/
  server.js                    # Mock API Express (port 3000)
```

## Persyaratan

- Flutter SDK ^3.13.7
- Dart SDK
- Node.js (untuk menjalankan Mock API)
- Android Studio / VS Code dengan ekstensi Flutter

## Instalasi

### 1. Clone repository

```bash
git clone <repository-url>
cd family_attendance
```

### 2. Install dependensi Flutter

```bash
flutter pub get
```

### 3. Jalankan Mock API

Mock API digunakan sebagai backend selama development. Jalankan di terminal terpisah:

```bash
cd mock-api
npm install
node server.js
```

API akan berjalan di `http://localhost:3000/api/v1`.

### 4. Jalankan aplikasi Flutter

```bash
flutter run
```

Base URL disesuaikan otomatis berdasarkan platform (`api_config.dart`):
- **Web:** `http://localhost:3000/api/v1`
- **Android Emulator:** `http://10.0.2.2:3000/api/v1`
- **iOS Simulator:** `http://127.0.0.1:3000/api/v1`

## Akun Sampel (Mock API)

| Email | Password | Peran |
|-------|----------|-------|
| admin@familyattendance.test | Admin123! | FAMILY_ADMIN |
| committee@familyattendance.test | Committee123! | EVENT_COMMITTEE |
| member@familyattendance.test | Member123! | FAMILY_MEMBER |

## Endpoint API (Mock API)

### Autentikasi
- `POST /api/v1/auth/login` — Login
- `GET /api/v1/auth/me` — Profil pengguna terautentikasi

### Anggota
- `GET /api/v1/members` — Daftar anggota (FAMILY_ADMIN)
- `POST /api/v1/members` — Tambah anggota (FAMILY_ADMIN)
- `PUT /api/v1/members/:id` — Ubah anggota (FAMILY_ADMIN)
- `DELETE /api/v1/members/:id` — Hapus anggota (FAMILY_ADMIN)

### Event
- `GET /api/v1/events` — Daftar event
- `POST /api/v1/events` — Buat event (FAMILY_ADMIN)

### Kehadiran
- `POST /api/v1/attendance/check-in` — Check-in anggota via QR token (EVENT_COMMITTEE)

## Lisensi

Private project — tidak dipublikasikan ke pub.dev (`publish_to: 'none'`).
