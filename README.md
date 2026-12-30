# Course Data Manager

Aplikasi Flutter untuk mengelola data course (CRUD) dengan backend Supabase,
menerapkan Repository Pattern, state management `Provider`, serta penanganan
loading, empty, error, dan retry state.

## Fitur

- Read / SELECT daftar course dari Supabase
- Create / INSERT course melalui form dengan validasi
- Edit / UPDATE course (code read-only)
- Delete dengan dialog konfirmasi
- Loading, empty, error state + tombol Retry
- SnackBar feedback untuk operasi berhasil/gagal
- Favorites berbasis `code` yang konsisten di beberapa screen
- Responsive navigation (`NavigationBar` / `NavigationRail`)
- Halaman detail course yang menerima data via constructor

## Arsitektur

```text
lib/
├── main.dart                      # inisialisasi Supabase + rakit service → repository → provider
├── config/
│   └── supabase_config.dart       # URL + publishable key
├── models/
│   └── course.dart                # model Course (fromJson/toJson)
├── services/
│   ├── course_data_source.dart    # kontrak abstract CourseDataSource
│   ├── course_api_service.dart    # implementasi REST (Tahap 4–8)
│   └── course_supabase_service.dart # implementasi Supabase (Tahap 12–15)
├── repositories/
│   └── course_repository.dart     # jembatan data source ↔ provider
├── providers/
│   └── course_provider.dart       # state: courses, isLoading, isSaving, error, favorites
├── screens/
│   ├── responsive_shell.dart
│   ├── course_list_page.dart
│   ├── course_detail_page.dart
│   ├── course_form_page.dart
│   └── favorites_page.dart
└── widgets/
    ├── course_card.dart
    └── error_view.dart
```

Alur data:

```text
Screen → CourseProvider → CourseRepository → CourseDataSource
                                              ├── CourseApiService (REST)
                                              └── CourseSupabaseService (Supabase)
```

Screen dan provider tidak pernah memanggil `package:http` atau Supabase secara
langsung. Data source aktif dipilih **hanya di `main.dart`**.

## Teknologi

- Flutter
- `provider` — state management
- `supabase_flutter` — backend database
- `http` — REST data source (alternatif)

## Konfigurasi

1. Clone repo dan install dependency:

   ```bash
   flutter pub get
   ```

2. Isi `lib/config/supabase_config.dart` dengan Project URL dan publishable/anon key dari dashboard Supabase:

   ```dart
   class SupabaseConfig {
     static const String url = 'https://<project-id>.supabase.co';
     static const String publishableKey = '<publishable-key>';
   }
   ```

   > ⚠️ Jangan gunakan `service_role` key di aplikasi client.

3. Pastikan tabel `courses` sudah dibuat di Supabase (lihat bagian Database).

## Database

Tabel `courses`:

| Kolom        | Tipe             | Keterangan              |
|--------------|------------------|-------------------------|
| `id`         | bigint identity  | primary key             |
| `code`       | text             | kode course             |
| `title`      | text             | judul course            |
| `credits`    | integer          | jumlah SKS (> 0)        |
| `status`     | text             | `planned` / `active` / `done` |
| `created_at` | timestamptz      | waktu pembuatan         |

Constraint: `status` dibatasi `planned`/`active`/`done`, `credits` > 0.
RLS diaktifkan dengan policy permisif hanya untuk lingkungan praktikum.

## Menjalankan

```bash
flutter run
```

Untuk berpindah sumber data (REST ↔ Supabase), ubah satu baris di `main.dart`:

```dart
final CourseDataSource dataSource = CourseSupabaseService();
// atau: final CourseDataSource dataSource = CourseApiService(apiBaseUrl);
```

## Testing

- CRUD (create, read, update, delete) diuji terhadap Supabase.
- Error state diuji dengan endpoint salah, koneksi offline, mapping error,
  RLS/permission, dan data invalid/duplikat.

## Identitas

- **Nama:** `<isi nama>`
- **NIM:** `<isi NIM>`

## Lisensi

Proyek praktikum. Hanya untuk keperluan pembelajaran.

---

## Catatan

- Ganti `<isi nama>`, `<isi NIM>`, `<project-id>`, dan `<publishable-key>` sebelum commit.
- Jangan pernah menaruh `service_role` key atau secret pribadi di README/repo.
- Kalau kamu tidak ingin menaruh key asli di README, biarkan placeholder seperti di atas — key asli cukup di `supabase_config.dart`.