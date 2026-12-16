# API_SPECIFICATION.md — Sistem Transportasi Online

## A. Informasi Dokumen

| Atribut | Keterangan |
|---|---|
| **Nama Proyek** | Sistem Transportasi Online |
| **Versi Dokumen** | 0.2 (CR-001) |
| **Tanggal Revisi** | 6 Desember 2026 |
| **Status** | **Draft untuk Ditinjau** *(bukan kontrak final dan belum siap produksi; implementasi endpoint yang bergantung pada `TBD` / Release Gate dilarang diaktifkan sebelum persetujuan resmi)* |
| **Tujuan** | Menetapkan kontrak komunikasi REST API berbasis JSON antara empat aplikasi klien (Pelanggan, Driver, Admin, Manajer) dengan satu backend terpusat (Node.js + Express.js + MySQL) secara konsisten, aman, dan terlacak terhadap kebutuhan produk serta skema database. |

### Dokumen Referensi & Hierarki Prioritas

1. **`documentation/TECHNICAL_PLAN.md` (v0.9, 6 Desember 2026)** — acuan rancangan arsitektur, modul, permission, state machine dan register keputusan `TD-01`…`TD-37`; status Proposed/TBD tetap berlaku.
2. **`documentation/DATABASE.md` (v0.2, 6 Desember 2026)** — acuan rancangan skema, relasi, constraint, indeks serta entitas Proposed/TBD.
3. **`documentation/PRD_SistemTransportasiOnline.md` (v1.2.0, 6 Desember 2026, namespace `PRD_S:`)** — baseline acceptance kerja, requirement `FR-01`…`FR-31`, NFR, acceptance criteria serta register keputusan. Statusnya tetap draft.
4. **`documentation/Laporan Project.docx` (12 November 2026, namespace `LP:`)** — referensi sumber kebutuhan (`LP:FR-01`…`FR-24`, `LP:NFR-01`…`NFR-13`), skenario alternatif, dan arsitektur tiga lapis.
5. **Referensi sekunder kontekstual:** `documentation/DESIGN_PELANGGAN.md` (v3.4.0, `DP:`) dan `PRD.md` (v1.0, `PRD1:`) hanya sejauh artefak tersedia dan dirujuk dalam `TECHNICAL_PLAN.md`.

> **Konvensi Namespace ID:** Seluruh referensi kebutuhan menggunakan prefiks sumber (`PRD_S:`, `LP:`, `PRD1:`, `DP:`, `TD-`) untuk mencegah tabrakan penomoran antar-dokumen.

---

## B. Pendahuluan

Dokumen `API_SPECIFICATION.md` berfungsi sebagai kontrak antarmuka teknis antara empat aplikasi klien dengan satu backend terpusat:

1. **Aplikasi Pelanggan (Flutter Android)** — katalog Ojek, Mobil, Makanan dan Kirim; pemesanan sesuai layanan yang tersedia; Promo, riwayat dan Bantuan.
2. **Aplikasi Driver (Flutter Android)** — registrasi/dokumen, status Online/Offline, penerimaan/penolakan order, pembaruan lokasi GPS & status perjalanan, serta ringkasan pendapatan.
3. **Website Admin (React Web)** — verifikasi dokumen Driver, pemantauan pesanan/pembayaran, pengelolaan layanan/tarif sesuai izin, dan tindak lanjut keluhan.
4. **Website Manajer (React Web)** — dashboard KPI, analisis tren, dan laporan manajemen (*read-only* secara default).

Hubungan dokumen ini dengan dokumen lain:
- Menurunkan arsitektur, endpoint awal, konvensi *envelope*, dan aturan keamanan dari **`TECHNICAL_PLAN.md`**.
- Mengikat seluruh *payload* input/output ke nama tabel, kolom, *constraint*, dan status yang sah pada **`DATABASE.md`** tanpa menambah tabel secara diam-diam.
- Memastikan setiap endpoint terlacak ke PRD dan sumbernya. Scope produk mencakup empat layanan dan Promo. Kontrak endpoint Ojek/Mobil yang masih relevan dipertahankan; layanan Makanan/Kirim dan Promo memakai rancangan CR-001 berstatus Proposed/Blocked sampai gate terkait disahkan. Payment gateway dan rating tetap tunduk pada keputusan lama.

> **Status contoh payload:** Seluruh nilai pada request/response contoh di dokumen ini adalah ilustrasi skema, bukan data pengguna/transaksi produksi, bukti endpoint berjalan, atau fixture yang disetujui. Jangan menyalin angka, nama, ID, atau timestamp contoh sebagai hasil nyata. Data demo/test harus diberi label dan dipisahkan dari data produksi.

---

## C. Arsitektur API

```mermaid
flowchart LR
  C["Aplikasi Pelanggan (Flutter Android)"] -->|HTTPS REST/JSON| API["Backend Bersama: Node.js + Express.js (/api/v1)"]
  D["Aplikasi Driver (Flutter Android)"] -->|HTTPS REST/JSON| API
  A["Website Admin (React Web)"] -->|HTTPS REST/JSON| API
  M["Website Manajer (React Web)"] -->|HTTPS REST/JSON| API
  API -->|SQL Parameterized + Transaksi| DB[("MySQL - InnoDB")]
  API -->|Adapter Server| EXT["Provider Peta / OTP / Notifikasi (TBD)"]
```

- **Arsitektur REST API:** Menggunakan pendekatan *resource-oriented RESTful API* di atas protokol **HTTPS** dengan pertukaran data `application/json` (kecuali unggah dokumen Driver memakai `multipart/form-data` atau *presigned upload* sesuai keputusan `TD-27`).
- **Satu Backend, Empat Aplikasi:** Seluruh klien berkomunikasi ke server Node.js + Express.js (*modular monolith* — `Proposed` `TD-04`) yang mengakses satu database MySQL terpusat. Tidak ada klien yang boleh terhubung langsung ke MySQL.
- **Pemisahan Namespace Admin vs Manajer (`TD-10`, `TD-29`):** Meskipun berada pada backend yang sama, rute operasional `/api/v1/admin/*` terpisah mutlak dari rute pelaporan `/api/v1/manager/*` beserta pemeriksaan RBAC independen.
- **Mekanisme Real-Time (`TD-06`):** Kontrak dasar seluruh komunikasi menggunakan REST/JSON. Untuk pelacakan lokasi (`EP-LOC-002`) dan penawaran order (`EP-MTC-001`), polling REST terkontrol menjadi fallback awal sementara penggunaan WebSocket/SSE tetap berstatus **`TBD` (`TD-06`)**.
- **Base URL & Versioning:**
  - **Versioning:** Prefix URL `/api/v1` (`Proposed`, `TD-05`).
  - **Development:** `http://localhost:<PORT>/api/v1` (atau `https://<dev-tunnel-placeholder>/api/v1` untuk pengujian perangkat fisik Android).
  - **Staging:** `https://<staging-api-domain-placeholder>/api/v1` *(domain resmi belum ditetapkan — `TD-24`)*.
  - **Production:** `https://<production-api-domain-placeholder>/api/v1` *(wajib TLS/HTTPS; domain resmi belum ditetapkan — `TD-24`)*.

---

## D. Standar API

Standar berikut mengacu pada konvensi **`TECHNICAL_PLAN.md` §8.1 (`TD-05`)** dan tipe data **`DATABASE.md` §C**.

| Aspek | Standar yang Ditetapkan | Keterangan & Status |
|---|---|---|
| **HTTP Methods** | `GET` (baca), `POST` (buat/aksi transaksional), `PATCH` (pembaruan parsial), `PUT` (pembaruan posisi terbaru yang bersifat *idempotent* per titik waktu), `DELETE` (cabut sesi) | Seluruh mutasi status bisnis (`accept`, `reject`, `events`, `cancellations`, `decision`) memakai `POST` eksplisit agar validasi dan idempotensi terkontrol. |
| **HTTP Status Codes** | `200 OK`, `201 Created`, `204 No Content`, `400 Bad Request`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `409 Conflict`, `422 Unprocessable Entity`, `429 Too Many Requests`, `500 Internal Server Error`, `501 Not Implemented` *(khusus placeholder gate TBD)*, `503 Service Unavailable` | Membedakan kesalahan format JSON (`400`) dari pelanggaran aturan domain (`422`), konflik konkurensi/state (`409`), dan kegagalan provider eksternal (`503`). |
| **Format Request** | `Content-Type: application/json; charset=utf-8` (kecuali upload berkas `multipart/form-data`); penamaan key JSON memakai **`camelCase`** | Nilai kolom sensitif/internal DB tidak diekspos langsung; backend memetakan `camelCase` ↔ kolom `snake_case` pada `DATABASE.md`. |
| **Format Response Sukses** | **Tunggal:** `{ "data": { ... }, "meta": { "requestId": "<uuid>" } }`<br>**Daftar:** `{ "data": [ ... ], "meta": { "page": 1, "limit": 20, "total": 100, "totalPages": 5, "requestId": "<uuid>" } }` | Mengikuti **`TECHNICAL_PLAN.md` §8.1 (`TD-05`, `Proposed`)**. *(Catatan: contoh format `{ "success": true, "message": ... }` pada instruksi prompt disesuaikan ke format envelope `TECHNICAL_PLAN.md` ini agar konsisten).* |
| **Format Response Error** | `{ "error": { "code": "<ERROR_CODE>", "message": "<Pesan aman Bahasa Indonesia>", "details": [ ... ] }, "requestId": "<uuid>" }` | Mengikuti **`TECHNICAL_PLAN.md` §8.1**. Dilarang menyertakan *stack trace*, query SQL, atau PII. `details` bersifat opsional (untuk error validasi field). |
| **Penamaan Endpoint** | Huruf kecil `kebab-case` dengan kata benda jamak untuk koleksi (`/orders`, `/drivers`, `/vehicles`, `/complaints`, `/notifications`) dan kata kerja aksi pada sub-resource transaksional (`/accept`, `/reject`, `/events`, `/cancellations`, `/decision`) | Konsisten dengan daftar endpoint `TECHNICAL_PLAN.md` §8.2. |
| **Pagination** | Query parameter `?page=1&limit=20` (default `page=1`, `limit=20`, maksimum `limit=100`) | Diterapkan pada seluruh endpoint daftar (`orders`, `notifications`, `admin/*`, `manager/reports/*`). |
| **Filtering** | Query parameter eksplisit per domain, mis. `?status=...&from=...&to=...&role=...&serviceCode=...` | Parameter `customerId`/`driverId` pada `GET /orders` hanya diizinkan pada scope Admin; Pelanggan/Driver selalu terkunci pada identitas token sendiri. |
| **Sorting** | Query parameter `?sortBy=<field_allowlist>&sortOrder=desc` (`asc` / `desc`) | Hanya menerima kolom pada *allowlist* untuk mencegah SQL injection pada klausa `ORDER BY`. |
| **Date & Timezone** | **ISO-8601 UTC** dengan presisi milidetik: `YYYY-MM-DDTHH:mm:ss.SSSZ` (contoh: `2026-12-04T05:30:00.000Z`) | Selaras dengan `DATETIME(3)` UTC di `DATABASE.md`. Zona waktu tampilan laporan Manajer (mis. WIB/`Asia/Jakarta`) menunggu `PRD_S:D-14` (`TD-23`). |
| **Format ID** | String numerik atau integer `BIGINT UNSIGNED` (direkomendasikan **string** di JSON atau angka konsisten sesuai `DATABASE.md` `BIGINT UNSIGNED`); pada dokumen ini direpresentasikan sebagai `string` integer positif (mis. `"1042"`) atau integer sesuai konvensi klien | Mempertahankan kompatibilitas dengan `BIGINT UNSIGNED` pada `DATABASE.md` tanpa risiko kehilangan presisi integer 64-bit di JavaScript/JSON parser web. |
| **Format Nominal Uang & Mata Uang** | Mata uang **`IDR`** (Rupiah). Nominal dikirim sebagai angka desimal/numerik 2 angka di belakang koma atau string/number konsisten dari `DECIMAL(12,2)` (contoh: `15000.00` atau `15000` disertai `"currency": "IDR"` bila relevan); pembulatan final menunggu `TD-11` & `TD-15` | Sumber nominal selalu dari backend (`DATABASE.md` `DECIMAL(12,2)`). Klien dilarang menghitung atau mengirimkan harga/biaya final. |

---

## E. Authentication dan Authorization

### E.1 Alur Autentikasi (`LP:FR-01, 02, 05`, `PRD_S:FR-01..03`, `TD-08`, `TD-09`)

> **Policy konseptual Owner-approved — Revision 9:** Registrasi publik hanya untuk Customer dan Driver, dengan nomor HP serta email wajib diisi. Registrasi selesai setelah salah satu identitas diverifikasi; login menerima nomor HP atau email yang sudah terverifikasi. Keempat role (Customer, Driver, Admin, Manager) menggunakan password + OTP. OTP hanya dikirim ke identitas yang sudah terverifikasi dan tersedia. Kanal konseptual SMS, WhatsApp, dan email; simulasi lokal untuk development; multi-provider primary/fallback per kanal; failover hanya pada kanal yang sama; tidak ada perpindahan kanal otomatis tanpa pilihan pengguna; status pengiriman berdasarkan konfirmasi provider. Parameter OTP: berlaku 5 menit, maksimal 5 percobaan, sekali pakai, OTP baru membatalkan OTP lama untuk proses yang sama, resend cooldown 60 detik, batas 5 permintaan/jam dan 10/24 jam per identitas dengan pembatasan tambahan per akun/sumber. OTP wajib disimpan sebagai hash aman, tidak plaintext dan tidak dicatat di application log.
>
> Password minimum 8 karakter, mendukung huruf besar/kecil, angka, simbol tanpa mewajibkan semuanya; password umum ditolak, lima password terakhir tidak boleh dipakai ulang, Argon2id dipilih konseptual, dan tidak ada rotasi berkala wajib. Perubahan/reset password memakai OTP dan mencabut semua sesi aktif. Sesi: idle 30 menit, umur maksimum 7 hari; batas perangkat Customer 3 dan role lainnya 1; tidak ada pencabutan perangkat lama otomatis, pengguna memilih sesi lama. Lima kegagalan password berurutan membatasi login 15 menit. Penghapusan akun memakai password+OTP dengan masa review 30 hari dan pembatalan selama masa review; pemulihan memerlukan pemeriksaan identitas tambahan. Admin tidak dapat melihat password/OTP dan tindakan sensitif wajib beralasan serta diaudit. Manager Read-Only, tanpa mutasi akun atau akses OTP.
>
> OTP ulang juga wajib untuk perubahan identitas, perubahan password, penghapusan akun, pencabutan seluruh sesi, dan pemulihan; berlaku 5 menit, maksimal 5 percobaan, sekali pakai. Pemulihan yang disetujui mencabut seluruh sesi lama dan mewajibkan password baru serta verifikasi ulang. Pengguna dapat mencabut sesi lain dan memilih sesi yang dihentikan. Login dari perangkat baru dan perubahan password memicu notifikasi keamanan; riwayat login dibatasi kepada pemilik akun/pihak berwenang. Rincian lokasi perkiraan, retensi, permission, kanal notifikasi, dan mekanisme recovery bila semua kontak tidak tersedia tetap OPEN/TBD sesuai TD-28/19/29/18.
>
> OTP wajib pada setiap login baru, login dari perangkat/sesi baru dan tindakan sensitif; sesi aktif yang belum dicabut tidak meminta OTP berulang. Riwayat password hanya dipakai untuk validasi dan tidak dapat dilihat pengguna/Admin. Riwayat login mencakup waktu, jenis perangkat, aplikasi/browser, status dan lokasi perkiraan hanya bila tersedia serta diizinkan. Deteksi pola akses tidak biasa dapat membatasi login sementara; detail implementasi tetap TBD.
>
> **Pemisahan status:** ketentuan di atas adalah policy konseptual, bukan kontrak endpoint yang telah diimplementasikan. Detail access/refresh token, session storage, password-history storage, rate-limit implementation, hash OTP/callback validation, provider, biaya/kontrak, legal/privacy/consent, konfigurasi dan keamanan produksi tetap OPEN/TBD. Nilai token contoh seperti `expiresInSeconds: 900` adalah placeholder, bukan keputusan lifetime token. Schema `users`/`otp_challenges`/`user_sessions` tetap Proposed/Gated TD-16/17; TD-08/09 tetap implementation gates BLOCKED. Tidak ada provider atau autentikasi aktif.

1. **Registrasi (`EP-AUTH-001`):**
   - Publik tanpa sesi, **hanya** mengizinkan pembuatan akun `customer` atau `driver`. Permintaan dengan `role = "admin"` atau `"manager"` wajib ditolak eksplisit (`403` / `422`).
   - Akun baru disimpan di `users` dengan `status_akun = 'PENDING_OTP'` dan memicu pembuatan baris di `otp_challenges` (`purpose = 'REGISTRATION'`).
   - Untuk Driver, setelah akun dasar terbuat dan terverifikasi, Driver melengkapi profil `drivers` melalui `EP-DRV-001`, mendaftarkan kendaraan (`EP-VEH-001`), dan mengunggah dokumen (`EP-DRV-004`).
2. **Verifikasi OTP (`EP-AUTH-002`, `EP-AUTH-003`):**
   - Kode OTP diverifikasi terhadap `otp_challenges.otp_hash` dengan pengecekan `expires_at`, `attempt_count < max_attempts`, dan `resend_available_at`.
   - **Policy konseptual sudah ditetapkan:** kedua identitas wajib saat registrasi, verifikasi salah satunya menyelesaikan registrasi, dan OTP/login mengikuti aturan Owner di atas. Provider aktual, kredensial, kontrak, callback validation, keamanan produksi, dan integrasi tetap OPEN/TBD serta tidak aktif.
3. **Login (`EP-AUTH-004`) & Sesi Token (`EP-AUTH-005`, `TD-09`):**
   - Rancangan policy memeriksa identitas terverifikasi, status akun (`ACTIVE`), password yang diverifikasi dengan Argon2id, dan OTP untuk seluruh empat role. Ini belum menjadi kontrak implementasi atau endpoint aktif.
   - **Lockout gagal berulang (`LP:FR-05` Alt #3):** Pembatasan percobaan gagal mengembalikan `429 Too Many Requests` (catatan: mekanisme penyimpanan counter lockout — Redis/rate-limiter store vs penambahan kolom di `users` — tercatat sebagai poin revisi `DATABASE.md` pada §P/§M).
   - **Kebijakan sesi konseptual (TD-09):** idle timeout 30 menit dan umur maksimum sesi 7 hari. Angka ini adalah batas sesi, bukan lifetime access token. Format token, durasi access/refresh token, rotasi, cookie/bearer, dan storage tetap OPEN/TBD sebagai rancangan teknis; sketsa sebelumnya tidak disetujui sebagai kontrak.
4. **Logout (`EP-AUTH-008`) & Reset Kata Sandi (`EP-AUTH-006`, `EP-AUTH-007`):**
   - Logout menandai `user_sessions.revoked_at = NOW(3)`.
   - Policy konseptual mensyaratkan OTP untuk reset/perubahan password, pencabutan seluruh sesi aktif, serta notifikasi keamanan. Endpoint dan alurnya belum aktif; prosedur pemulihan dan penyimpanan teknis masih gated.
5. **Penanganan Token Kedaluwarsa:**
   - Access token kedaluwarsa mengembalikan `401 Unauthorized` (`TOKEN_EXPIRED`). Klien memanggil `EP-AUTH-005` menggunakan refresh token; jika refresh token juga kedaluwarsa atau sudah dicabut (`revoked_at IS NOT NULL`), klien wajib mengarahkan pengguna ke layar Masuk tanpa menghapus order aktif yang sedang berjalan di backend (`DP §24.6`).
6. **Penyimpanan Token di Aplikasi Klien (`TECHNICAL_PLAN.md` §9):**
   - **Flutter Android (Pelanggan & Driver):** `FlutterSecureStorage` / Android Keystore (dilarang memakai `SharedPreferences` polos).
   - **React Web (Admin & Manajer):** Cookie `HttpOnly; Secure; SameSite` dengan proteksi CSRF, atau penyimpanan sesi aman di memori sesuai keputusan akhir `TD-09` (dilarang menyimpan refresh token di `localStorage` tanpa mitigasi).

### E.2 Middleware Autentikasi & RBAC Default-Deny

Setiap endpoint non-publik melewati urutan *middleware*:
1. `authenticateJwt`: memverifikasi tanda tangan JWT, `exp`, dan memastikan `users.status_akun = 'ACTIVE'`.
2. `requireRole(allowedRoles)`: menolak lintas peran dengan `403 Forbidden`.
3. `requirePermission(permissionKey)` *(khusus Admin & Manajer — `TD-29`)*: prinsip **default-deny**; permission yang belum disetujui di `PRD_S:D-15`/`D-16` tetap ditolak.
4. `requireOwnershipOrAssignment`:
   - **Pelanggan (`customer`):** hanya boleh mengakses `orders`, `payments`, `tracking`, `cancellations`, dan `notifications` milik `customer_id = user.id`.
   - **Driver (`driver`):** hanya boleh mengakses `drivers/me`, `vehicles`, `documents`, `order_offers` miliknya, serta `orders`/`tracking`/`payments` di mana `orders.driver_id = driver.id`. Driver dengan `status_verifikasi != 'APPROVED'` **ditolak (`403`)** saat mengakses `ONLINE` atau order.
   - **Admin (`admin`):** hanya mengakses modul operasional yang diizinkan matriks `D-16`; perubahan sensitif dicatat ke `audit_logs`.
   - **Manajer (`manager`):** **read-only secara default** pada `/api/v1/manager/*`. Manajer dilarang mengakses endpoint verifikasi Driver, mutasi pengguna/tarif, keluhan mentah, maupun data KTP/SIM/lokasi mentah.

---

## F. Daftar Modul API

Pengelompokan modul mengikuti kebutuhan sumber pada `TECHNICAL_PLAN.md` §8.2, `PRD_SistemTransportasiOnline.md`, dan `DATABASE.md`:

| No | Kode Modul | Nama Modul | Jumlah Endpoint | Status Cakupan MVP |
|---|---|---|---|---|
| 1 | `AUTH` | Authentication dan Account | 8 | Kebutuhan produk MVP; runtime autentikasi belum aktif. Policy konseptual TD-08/09 disetujui, sementara provider, schema, endpoint dan gate implementasi tetap BLOCKED |
| 2 | `CUST` | Profil Pelanggan | 2 | Aktif sebagian *(`PATCH` menunggu `PRD_S:D-11`)* |
| 3 | `DRV` | Profil Driver *(termasuk Dokumen & Verifikasi Driver)* | 5 | Aktif MVP |
| 4 | `VEH` | Kendaraan Driver | 2 | Aktif MVP *(aturan kendaraan aktif menunggu `TD-36`)* |
| 5 | `LOC` | Lokasi dan Geolocation | 2 | Aktif MVP *(threshold stale & retensi menunggu `TD-37`, `TD-28`)* |
| 6 | `PRC` | Tarif dan Estimasi Perjalanan | 2 | `GET /services` Aktif; estimasi harga final gated `TD-11` |
| 7 | `ORD` | Pemesanan Perjalanan | 1 | Aktif MVP *(tervalidasi `TD-11` untuk tarif final)* |
| 8 | `MTC` | Pencarian dan Penugasan Driver | 3 | Aktif MVP *(parameter timeout/radius menunggu `TD-12`)* |
| 9 | `TRP` | Status Perjalanan | 1 | Aktif MVP *(`DRIVER_ARRIVED` menunggu `TD-13` / `PRD_S:D-23`)* |
| 10 | `CNC` | Pembatalan | 1 | Kondisional / gated kebijakan & biaya `TD-13` (`PRD_S:D-09`) |
| 11 | `PAY` | Pembayaran Tunai | 2 | `GET` Aktif; `cash-confirm` **Placeholder TBD `TD-14` (Nonaktif)** |
| 12 | `ERN` | Komisi dan Pendapatan Driver | 1 | **Gated `TD-15`** *(tidak hitung angka final sebelum `PRD_S:D-17`)* |
| 13 | `HST` | Riwayat Perjalanan | 2 | Aktif MVP |
| 14 | `NTF` | Notifikasi | 2 | Aktif in-app *(kanal push/SMS menunggu `TD-18`)* |
| 15 | `SUP` | Bantuan dan Pengaduan | 4 | `GET /support/config` Aktif (`TD-22`); keluhan gated `TD-21` |
| 16 | `ADM-DSH` | Dashboard Admin *(Operasional & Monitoring)* | 4 | Aktif Fase 1C sesuai permission `TD-29` |
| 17 | `ADM-MGT` | Manajemen Data oleh Admin | 9 | Sebagian gated `TD-29`, `TD-11`; `activity-flags` **Nonaktif `TD-32`** |
| 18 | `MGR-DSH` | Dashboard Manajer | 1 | Read-only Fase 1D; KPI/komisi gated `TD-23`, `TD-15` |
| 19 | `MGR-RPT` | Laporan Manajemen | 2 | `reports/{type}` read-only gated `TD-23`; ekspor CSV kebijakan bersyarat, belum aktif tanpa sumber/data dan permission (`MANAGER_CSV_EXPORT_POLICY.md`, `TD-10`/`TD-29`) |
| **Baseline lama** | | **19 Modul** | **54 Endpoint** | Inventaris ini menghitung kontrak lama; endpoint rancangan CR-001 dicantumkan dalam matriks terpadu berikut dan Bagian P. Angka 54 bukan jumlah endpoint total dokumen. |

> **Status Cakupan:** Empat layanan OJEK, MOBIL, FOOD dan DELIVERY serta Promo adalah scope resmi produk. Bagian P melengkapi katalog endpoint lama. Kontrak lama tetap berlaku untuk Ojek/Mobil dan proses bersama selama tidak bertentangan dengan aturan terpadu Bagian P. Operasi dan endpoint baru Proposed/Blocked sampai TBD terkait disahkan. Pembayaran non-tunai/Midtrans dan rating/ulasan tetap mengikuti gate lama.

### Matriks Kontrak API Terpadu CR-001

Matriks ini adalah indeks normatif gabungan. Detail request/response, validasi, status, authorization dan payload endpoint lama terdapat di Bagian G; endpoint rancangan baru terdapat di Bagian P. Endpoint kompatibel dipertahankan. Jika asumsi umum Bagian G berbeda dengan aturan khusus layanan pada matriks/Bagian P, gunakan aturan khusus berikut.

| Alur | OJEK/MOBIL (kontrak lama) | FOOD/DELIVERY (rancangan CR-001) | Aktor dan gate |
|---|---|---|---|
| Katalog | `EP-PRC-001 GET /services` | Kode termasuk katalog resmi yang sama | Pelanggan/Driver; availability dari backend; kode resmi tidak menyiratkan rilis |
| Quote | `EP-PRC-002 POST /pricing/estimates` | Quote fields dan tarif khusus belum ditetapkan | Pelanggan; blocked sampai `CR001-TBD-02/-08/-10` |
| Katalog Makanan | — | `EP-CAT-001/002 GET /catalog/food/...` | Pelanggan; merchant/menu Proposed, operasi TBD-01 |
| Buat order | `EP-ORD-001 POST /orders`, Tunai sesuai keputusan lama | `EP-FOD-001 POST /orders/food`; `EP-DEL-001 POST /orders/deliveries` | Pelanggan; idempotensi wajib; quote/payment/rules harus siap |
| Matching/status | `EP-MTC-*`, `EP-TRP-001` dengan state machine lama | Reuse proses bersama setelah mapping capability dan state khusus disahkan | Driver assigned/Backend; gates TBD-03/-11 |
| Pembayaran | `EP-PAY-*`; `COMPLETED` tidak sama dengan `PAID`; Tunai Ojek/Mobil | Payment method/lifecycle TBD | Ownership lama; `TD-14`, `CR001-TBD-08` |
| Promo | Tidak melalui body legacy `EP-ORD-001` | `EP-PRO-*`, `EP-ADM-PRO-*` | Pelanggan/Admin sesuai permission; rules/reservation TBD-07/-08 |
| Riwayat/admin/laporan | Endpoint existing | Filter menerima empat service code; data baru hanya jika kontrak/skema siap | Hak akses/ownership lama; Manajer read-only |

Status order tetap terpisah dari status payment. Error mengikuti envelope Bagian I: `422 RULES_NOT_CONFIGURED`/`PRICE_NOT_AVAILABLE` untuk rule atau quote yang belum tersedia, `403` untuk role/permission/ownership, `404` untuk resource yang tidak dapat diakses, `409` untuk idempotency/state/concurrency. Kontrak CR-001 belum mengesahkan transisi status baru.

---

## G. Detail Endpoint

---

### Modul 1: Authentication dan Account (`AUTH`)

#### **EP-AUTH-001 — Registrasi Akun Pelanggan atau Driver**

| Atribut | Keterangan |
|---|---|
| Modul | Authentication dan Account (`AUTH`) |
| Aktor | Pelanggan, Driver |
| Method | `POST` |
| Endpoint | `/api/v1/auth/registrations` |
| Authentication | Tidak diperlukan |
| Authorization | Publik (hanya menerima `role = "customer"` atau `"driver"`) |

**Deskripsi:** Mendaftarkan akun pengguna baru pada `users` dengan status awal `PENDING_OTP` dan membuat challenge OTP pada `otp_challenges`. Pendaftaran publik untuk peran `admin` dan `manager` dilarang.

**Request Headers:** `Content-Type: application/json`

**Path / Query Parameters:** Tidak ada.

**Request Body**
```json
{
  "name": "Budi Santoso",
  "phone": "6281234567890",
  "email": "budi@example.com",
  "password": "PasswordKuat123!",
  "gender": "L",
  "role": "customer"
}
```
*(Catatan: policy konseptual Revision 9 mewajibkan phone, email, dan password; registrasi selesai setelah verifikasi salah satu identitas. Contoh body ini belum merupakan kontrak final.)*

**Response Sukses (`201 Created`)**
```json
{
  "data": {
    "userId": "101",
    "role": "customer",
    "accountStatus": "PENDING_OTP",
    "otpChallenge": {
      "challengeId": "501",
      "purpose": "REGISTRATION",
      "identityType": "PHONE",
      "maskedTarget": "62812****7890",
      "expiresAt": "2026-12-04T05:35:00.000Z",
      "resendAvailableAt": "2026-12-04T05:31:00.000Z"
    }
  },
  "meta": {
    "requestId": "req-auth-001"
  }
}
```

**Response Error**
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Data pendaftaran tidak valid.",
    "details": [
      {
        "field": "role",
        "message": "Peran harus customer atau driver."
      }
    ]
  },
  "requestId": "req-auth-001"
}
```
Kode error lain: `409 Conflict` (`IDENTITY_ALREADY_REGISTERED` — pesan aman tanpa membocorkan informasi berlebih bila kebijakan anti-enumerasi dipilih), `429 Too Many Requests` (`RATE_LIMIT_EXCEEDED`), `503 Service Unavailable` (`OTP_PROVIDER_UNAVAILABLE`).

**Validasi policy konseptual:** registrasi wajib memuat `phone`, `email`, dan password; registrasi selesai setelah salah satu identitas terverifikasi, sementara identitas lain tetap belum terverifikasi. Registrasi publik hanya role `customer`/`driver`. Skema payload dan endpoint tetap draft/gated, tidak aktif.
**Hak Akses:** Publik tanpa autentikasi; tolak `admin`/`manager` (`403` / `422`).
**Tabel Database Terlibat:** `users` (INSERT), `otp_challenges` (INSERT).
**Referensi Kebutuhan:** `PRD_S:FR-01`, `PRD_S:FR-02`, `PRD_S:FR-03`, `PRD_S:AC-P01`, `PRD_S:AC-D01`, `LP:FR-01`, `LP:FR-02`.

---

#### **EP-AUTH-002 — Verifikasi Kode OTP**

| Atribut | Keterangan |
|---|---|
| Modul | Authentication dan Account (`AUTH`) |
| Aktor | Pelanggan, Driver |
| Method | `POST` |
| Endpoint | `/api/v1/auth/otp/verify` |
| Authentication | Tidak diperlukan *(pra-sesi)* |
| Authorization | Pemilik `challengeId` |

**Deskripsi policy:** OTP memverifikasi identitas registrasi atau langkah autentikasi yang diwajibkan Revision 9. Untuk registrasi, verifikasi salah satu identitas menyelesaikan registrasi dan identitas lain tetap belum terverifikasi. Rancangan penerbitan token bukan kontrak implementasi; endpoint masih gated.

**Request Headers:** `Content-Type: application/json`

**Path / Query Parameters:** Tidak ada.

**Request Body**
```json
{
  "challengeId": "501",
  "code": "123456"
}
```

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "verified": true,
    "purpose": "REGISTRATION",
    "accountStatus": "ACTIVE",
    "accessToken": "<jwt_access_token>",
    "refreshToken": "<refresh_token>",
    "expiresInSeconds": 900,
    "user": {
      "id": "101",
      "name": "Budi Santoso",
      "role": "customer"
    }
  },
  "meta": {
    "requestId": "req-auth-002"
  }
}
```
*(Catatan: apabila `purpose = "PASSWORD_RESET"`, token sesi belum diterbitkan dan respons mengembalikan `resetVerified: true` untuk dipakai pada `EP-AUTH-007`).*

**Response Error**
```json
{
  "error": {
    "code": "OTP_INVALID_OR_EXPIRED",
    "message": "Kode OTP tidak valid atau sudah kedaluwarsa."
  },
  "requestId": "req-auth-002"
}
```
Kode error lain: `422 Unprocessable Entity` (`OTP_INVALID_OR_EXPIRED`), `429 Too Many Requests` (`OTP_MAX_ATTEMPTS_EXCEEDED`).

**Validasi:** `challengeId` wajib ada dan belum `verified_at`; `NOW(3) <= expires_at`; `attempt_count < max_attempts`; verifikasi hash `code` terhadap `otp_challenges.otp_hash`.
**Hak Akses:** Publik bagi pemilik challenge yang sah.
**Tabel Database Terlibat:** `otp_challenges` (UPDATE `attempt_count`, `verified_at`), `users` (UPDATE `status_akun`), `user_sessions` (INSERT bila langsung menerbitkan sesi).
**Referensi Kebutuhan:** `PRD_S:FR-03`, `PRD_S:AC-P02`, `PRD_S:D-07`, `LP:FR-02`, `LP` Alt #1.

---

#### **EP-AUTH-003 — Kirim Ulang Kode OTP**

| Atribut | Keterangan |
|---|---|
| Modul | Authentication dan Account (`AUTH`) |
| Aktor | Pelanggan, Driver |
| Method | `POST` |
| Endpoint | `/api/v1/auth/otp/resend` |
| Authentication | Tidak diperlukan |
| Authorization | Pemilik `challengeId` |

**Deskripsi:** Mengirim ulang kode OTP baru untuk `challengeId` yang belum terverifikasi dengan menerapkan *cooldown* dan *rate limit*.

**Request Headers:** `Content-Type: application/json`

**Path / Query Parameters:** Tidak ada.

**Request Body**
```json
{
  "challengeId": "501"
}
```

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "challengeId": "501",
    "expiresAt": "2026-12-04T05:37:00.000Z",
    "resendAvailableAt": "2026-12-04T05:33:00.000Z"
  },
  "meta": {
    "requestId": "req-auth-003"
  }
}
```

**Response Error**
```json
{
  "error": {
    "code": "OTP_RESEND_COOLDOWN",
    "message": "Mohon tunggu sebelum mengirim ulang kode OTP.",
    "details": [
      {
        "field": "retryAfterSeconds",
        "message": "45"
      }
    ]
  },
  "requestId": "req-auth-003"
}
```
Kode error lain: `422 Unprocessable Entity` (`CHALLENGE_NOT_ELIGIBLE`), `429 Too Many Requests` (`OTP_RESEND_COOLDOWN`), `503 Service Unavailable` (`OTP_PROVIDER_UNAVAILABLE`).

**Validasi:** Challenge belum terverifikasi (`verified_at IS NULL`); `NOW(3) >= resend_available_at`; rate limit per IP/identitas.
**Hak Akses:** Pemilik challenge.
**Tabel Database Terlibat:** `otp_challenges` (UPDATE `otp_hash`, `expires_at`, `resend_available_at`, `attempt_count = 0`).
**Referensi Kebutuhan:** `PRD_S:FR-03`, `PRD_S:AC-P02`, `LP:FR-02`, `LP` Alt #1.

---

#### **EP-AUTH-004 — Login / Buat Sesi Pengguna**

| Atribut | Keterangan |
|---|---|
| Modul | Authentication dan Account (`AUTH`) |
| Aktor | Pelanggan, Driver, Admin, Manajer |
| Method | `POST` |
| Endpoint | `/api/v1/auth/sessions` |
| Authentication | Tidak diperlukan |
| Authorization | Publik (akun aktif seluruh peran yang sah) |

**Deskripsi policy:** autentikasi keempat role menggunakan password + OTP dan nomor HP/email yang sudah terverifikasi sebagai identitas login. Rancangan endpoint dan penyimpanan sesi belum disetujui/aktif; Admin/Manager dibuat melalui provisioning resmi, bukan registrasi publik.

**Request Headers:** `Content-Type: application/json`

**Path / Query Parameters:** Tidak ada.

**Request Body**
```json
{
  "identity": "6281234567890",
  "password": "PasswordKuat123!",
  "clientType": "CUSTOMER_APP",
  "deviceInfo": "Android 14 / Pixel 7"
}
```

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "accessToken": "<jwt_access_token>",
    "refreshToken": "<refresh_token>",
    "expiresInSeconds": 900,
    "user": {
      "id": "101",
      "name": "Budi Santoso",
      "role": "customer",
      "accountStatus": "ACTIVE"
    }
  },
  "meta": {
    "requestId": "req-auth-004"
  }
}
```
Nilai contoh `expiresInSeconds` adalah placeholder dari sketsa lama, bukan keputusan lifetime access token. Revision 9 hanya menetapkan idle timeout 30 menit dan umur maksimum sesi 7 hari; keduanya tidak menetapkan durasi access/refresh token.

**Response Error**
```json
{
  "error": {
    "code": "INVALID_CREDENTIALS",
    "message": "Identitas atau kata sandi tidak valid."
  },
  "requestId": "req-auth-004"
}
```
Kode error lain: `403 Forbidden` (`ACCOUNT_SUSPENDED`, `ACCOUNT_BLOCKED`, `ACCOUNT_PENDING_OTP`, `ROLE_CLIENT_MISMATCH`), `429 Too Many Requests` (`LOGIN_LOCKED_TEMPORARILY`).

**Validasi:** Verifikasi `identity` (`no_hp`/`email`) dan `password_hash`; pastikan `users.status_akun = 'ACTIVE'`; periksa kecocokan `role` terhadap `clientType` (`CUSTOMER_APP` ↔ `customer`, `DRIVER_APP` ↔ `driver`, `ADMIN_WEB` ↔ `admin`, `MANAGER_WEB` ↔ `manager`) agar tidak ada login silang aplikasi.
**Hak Akses:** Publik untuk akun `ACTIVE` sesuai aplikasi.
**Tabel Database Terlibat:** `users` (SELECT), `user_sessions` (INSERT), `audit_logs` (INSERT opsional untuk login `admin`/`manager`).
**Referensi Kebutuhan:** `PRD_S:AC-P01`, `PRD_S:AC-D11`, `PRD_S:AC-A01`, `PRD_S:AC-M01`, `LP:FR-05`, `LP` Alt #3.

---

#### **EP-AUTH-005 — Perbarui Access Token (Refresh Token Rotation)**

| Atribut | Keterangan |
|---|---|
| Modul | Authentication dan Account (`AUTH`) |
| Aktor | Pelanggan, Driver, Admin, Manajer |
| Method | `POST` |
| Endpoint | `/api/v1/auth/sessions/refresh` |
| Authentication | Refresh token valid (`Proposed TD-09`) |
| Authorization | Pemilik sesi aktif |

**Deskripsi:** Menerbitkan access token baru dan merotasi refresh token pada `user_sessions` dengan mencabut token lama. Status implementasi endpoint ini bergantung pada persetujuan strategi token **`TD-09`**.

**Request Headers:** `Content-Type: application/json`

**Path / Query Parameters:** Tidak ada.

**Request Body**
```json
{
  "refreshToken": "<refresh_token>"
}
```

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "accessToken": "<new_jwt_access_token>",
    "refreshToken": "<new_refresh_token>",
    "expiresInSeconds": 900
  },
  "meta": {
    "requestId": "req-auth-005"
  }
}
```

**Response Error**
```json
{
  "error": {
    "code": "INVALID_REFRESH_TOKEN",
    "message": "Sesi tidak valid atau telah berakhir. Silakan masuk kembali."
  },
  "requestId": "req-auth-005"
}
```
Kode error lain: `401 Unauthorized` (`SESSION_REVOKED`, `SESSION_EXPIRED`), `403 Forbidden` (`ACCOUNT_INACTIVE`).

**Validasi:** Cocokkan hash `refreshToken` terhadap `user_sessions.refresh_token_hash`; pastikan `revoked_at IS NULL`, `expires_at > NOW(3)`, dan `users.status_akun = 'ACTIVE'`. Jika token yang sudah dirotasi dipakai ulang (*token reuse*), cabut seluruh sesi user tersebut.
**Hak Akses:** Pemilik refresh token valid.
**Tabel Database Terlibat:** `user_sessions` (SELECT, UPDATE `revoked_at`, INSERT sesi baru), `users` (SELECT).
**Referensi Kebutuhan:** `PRD_S:D-08`, `PRD_S:NFR-04`, `LP:FR-05`, `TECHNICAL_PLAN.md` §8.2 & `TD-09`.

---

#### **EP-AUTH-006 — Permintaan Reset Kata Sandi**

| Atribut | Keterangan |
|---|---|
| Modul | Authentication dan Account (`AUTH`) |
| Aktor | Pelanggan, Driver *(Admin/Manajer via SOP internal `TBD`)* |
| Method | `POST` |
| Endpoint | `/api/v1/auth/password-reset/requests` |
| Authentication | Tidak diperlukan |
| Authorization | Publik (rate-limited) |

**Deskripsi:** Memulai pemulihan kata sandi dengan membuat challenge OTP (`purpose = 'PASSWORD_RESET'`). Respons selalu generik (`200 OK`) untuk mencegah enumerasi akun (`TECHNICAL_PLAN.md` §9).

**Request Headers:** `Content-Type: application/json`

**Path / Query Parameters:** Tidak ada.

**Request Body**
```json
{
  "identity": "6281234567890"
}
```

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "message": "Jika identitas terdaftar, instruksi verifikasi telah dikirim.",
    "challengeId": "502"
  },
  "meta": {
    "requestId": "req-auth-006"
  }
}
```
*(Catatan: untuk mencegah enumerasi akun, bila identitas tidak ditemukan, backend tetap mengembalikan `200 OK` dengan `challengeId` dummy/null terkelola atau pesan generik tanpa mengirim OTP nyata).*

**Response Error**
```json
{
  "error": {
    "code": "RATE_LIMIT_EXCEEDED",
    "message": "Terlalu banyak permintaan. Coba beberapa saat lagi."
  },
  "requestId": "req-auth-006"
}
```

**Validasi:** Format `identity` valid; pembatasan rate per IP & identitas.
**Hak Akses:** Publik.
**Tabel Database Terlibat:** `users` (SELECT), `otp_challenges` (INSERT).
**Referensi Kebutuhan:** `LP:FR-05` (Alt #3), `PRD_S:D-08`, `TECHNICAL_PLAN.md` §8.2.

---

#### **EP-AUTH-007 — Konfirmasi Reset Kata Sandi**

| Atribut | Keterangan |
|---|---|
| Modul | Authentication dan Account (`AUTH`) |
| Aktor | Pelanggan, Driver |
| Method | `POST` |
| Endpoint | `/api/v1/auth/password-reset/confirmations` |
| Authentication | Tidak diperlukan |
| Authorization | Pemilik challenge pemulihan yang telah terverifikasi (`EP-AUTH-002`) |

**Deskripsi:** Memperbarui `users.password_hash` setelah challenge reset OTP terverifikasi dan mencabut seluruh sesi aktif di `user_sessions`.

**Request Headers:** `Content-Type: application/json`

**Path / Query Parameters:** Tidak ada.

**Request Body**
```json
{
  "challengeId": "502",
  "newPassword": "PasswordBaruKuat123!"
}
```

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "passwordReset": true,
    "message": "Kata sandi berhasil diperbarui. Silakan masuk kembali."
  },
  "meta": {
    "requestId": "req-auth-007"
  }
}
```

**Response Error**
```json
{
  "error": {
    "code": "CHALLENGE_NOT_VERIFIED",
    "message": "Verifikasi OTP diperlukan sebelum mengubah kata sandi."
  },
  "requestId": "req-auth-007"
}
```

**Validasi:** `otp_challenges.purpose = 'PASSWORD_RESET'`, `verified_at IS NOT NULL`, masih dalam jendela waktu konfirmasi; `newPassword` memenuhi kompleksitas minimum.
**Hak Akses:** Pemilik challenge pemulihan valid.
**Tabel Database Terlibat:** `otp_challenges` (SELECT), `users` (UPDATE `password_hash`), `user_sessions` (UPDATE `revoked_at` semua sesi aktif user).
**Referensi Kebutuhan:** `LP:FR-05` (Alt #3), `PRD_S:D-08`, `TECHNICAL_PLAN.md` §8.2.

---

#### **EP-AUTH-008 — Logout / Cabut Sesi Aktif**

| Atribut | Keterangan |
|---|---|
| Modul | Authentication dan Account (`AUTH`) |
| Aktor | Pelanggan, Driver, Admin, Manajer |
| Method | `DELETE` |
| Endpoint | `/api/v1/auth/sessions/current` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Semua peran terautentikasi (`sid` milik sendiri) |

**Deskripsi:** Mencabut sesi aktif pemanggil (`user_sessions.revoked_at = NOW(3)`). Jika Driver sedang `ONLINE` tanpa order aktif, backend dapat menonaktifkan status `ONLINE` sesuai kebijakan sesi.

**Request Headers:** `Authorization: Bearer <access_token>`

**Path / Query Parameters:** Tidak ada.

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "loggedOut": true
  },
  "meta": {
    "requestId": "req-auth-008"
  }
}
```

**Response Error**
```json
{
  "error": {
    "code": "UNAUTHORIZED",
    "message": "Sesi tidak valid atau telah berakhir."
  },
  "requestId": "req-auth-008"
}
```

**Validasi:** Token JWT valid dan `sid` merujuk ke sesi milik `user.id`.
**Hak Akses:** Semua role terautentikasi (`ownership = me`).
**Tabel Database Terlibat:** `user_sessions` (UPDATE `revoked_at`).
**Referensi Kebutuhan:** `PRD_S:§6.1.A`, `§6.2.A`, `LP:FR-05`, `TECHNICAL_PLAN.md` §8.2.

---

### Modul 2: Profil Pelanggan (`CUST`)

#### **EP-CUST-001 — Ambil Profil Pelanggan**

| Atribut | Keterangan |
|---|---|
| Modul | Profil Pelanggan (`CUST`) |
| Aktor | Pelanggan |
| Method | `GET` |
| Endpoint | `/api/v1/customers/me` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `customer` (`ownership = me`) |

**Deskripsi:** Mengembalikan data profil aman Pelanggan yang sedang masuk dari tabel `users`.

**Request Headers:** `Authorization: Bearer <access_token>`

**Path / Query Parameters:** Tidak ada.

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "id": "101",
    "name": "Budi Santoso",
    "phone": "6281234567890",
    "email": "budi@example.com",
    "gender": "L",
    "role": "customer",
    "accountStatus": "ACTIVE",
    "createdAt": "2026-12-04T04:00:00.000Z"
  },
  "meta": {
    "requestId": "req-cust-001"
  }
}
```

**Response Error**
```json
{
  "error": {
    "code": "FORBIDDEN",
    "message": "Anda tidak memiliki izin mengakses sumber daya ini."
  },
  "requestId": "req-cust-001"
}
```

**Validasi:** Token valid; `role = 'customer'`. Tidak pernah mengembalikan `password_hash`.
**Hak Akses:** Pelanggan pemilik akun.
**Tabel Database Terlibat:** `users` (SELECT).
**Referensi Kebutuhan:** `PRD_S:§6.1.E`, `PRD_S:FR-01`, `LP:FR-01`.

---

#### **EP-CUST-002 — Perbarui Profil Pelanggan *(Kondisional `PRD_S:D-11`)***

| Atribut | Keterangan |
|---|---|
| Modul | Profil Pelanggan (`CUST`) |
| Aktor | Pelanggan |
| Method | `PATCH` |
| Endpoint | `/api/v1/customers/me` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `customer` (`ownership = me`) |

**Deskripsi:** Memperbarui field profil Pelanggan yang diizinkan (*allowlist*). Aktivasi akhir dan daftar field editable bergantung pada keputusan **`PRD_S:D-11`** (`DP:D-20`). Perubahan `role` atau `status_akun` diblokir keras.

**Request Headers:** `Authorization: Bearer <access_token>`, `Content-Type: application/json`

**Path / Query Parameters:** Tidak ada.

**Request Body**
```json
{
  "name": "Budi Santoso Wijaya",
  "gender": "L"
}
```

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "id": "101",
    "name": "Budi Santoso Wijaya",
    "phone": "6281234567890",
    "email": "budi@example.com",
    "gender": "L",
    "updatedAt": "2026-12-04T06:00:00.000Z"
  },
  "meta": {
    "requestId": "req-cust-002"
  }
}
```

**Response Error**
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Perubahan field tidak diizinkan.",
    "details": [
      {
        "field": "role",
        "message": "Field ini tidak dapat diubah oleh pengguna."
      }
    ]
  },
  "requestId": "req-cust-002"
}
```

**Validasi:** Allowlist hanya `name` dan `gender` (perubahan `phone`/`email` bila diizinkan kelak wajib verifikasi ulang); tolak `role`, `status_akun`, `password_hash`.
**Hak Akses:** Hanya `customer` untuk akun sendiri.
**Tabel Database Terlibat:** `users` (UPDATE).
**Referensi Kebutuhan:** `PRD_S:§6.1.E`, `PRD_S:D-11`, `DP:D-20`, `TECHNICAL_PLAN.md` §8.2.

---

### Modul 3: Profil Driver (`DRV`)

#### **EP-DRV-001 — Lengkapi Registrasi Profil Driver**

| Atribut | Keterangan |
|---|---|
| Modul | Profil Driver (`DRV`) |
| Aktor | Driver |
| Method | `POST` |
| Endpoint | `/api/v1/drivers/registrations` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `driver` (`ownership = me`) |

**Deskripsi:** Membuat baris profil operasional pada tabel `drivers` (`1 : 1` dengan `users`) setelah akun dasar ber-role `driver` terdaftar dan terverifikasi OTP.

**Request Headers:** `Authorization: Bearer <access_token>`, `Content-Type: application/json`

**Path / Query Parameters:** Tidak ada.

**Request Body**
```json
{}
```
*(Catatan: atribut identitas dasar berada di `users`; endpoint ini menginisialisasi baris `drivers` dengan `status_verifikasi = 'PENDING'` dan `status_ketersediaan = 'OFFLINE'`. Jika `DESIGN_DRIVER.md` menambahkan atribut operasional khusus Driver, perlu tinjauan revisi ke `DATABASE.md`).*

**Response Sukses (`201 Created`)**
```json
{
  "data": {
    "driverId": "201",
    "userId": "102",
    "verificationStatus": "PENDING",
    "availabilityStatus": "OFFLINE",
    "createdAt": "2026-12-04T04:15:00.000Z"
  },
  "meta": {
    "requestId": "req-drv-001"
  }
}
```

**Response Error**
```json
{
  "error": {
    "code": "DRIVER_PROFILE_EXISTS",
    "message": "Profil driver sudah terdaftar untuk akun ini."
  },
  "requestId": "req-drv-001"
}
```

**Validasi:** `users.role = 'driver'`; `users.status_akun = 'ACTIVE'`; belum ada baris `drivers` untuk `user_id` (`UNIQUE`).
**Hak Akses:** Hanya akun `driver` sendiri.
**Tabel Database Terlibat:** `drivers` (INSERT), `users` (SELECT).
**Referensi Kebutuhan:** `PRD_S:FR-02`, `PRD_S:AC-D01`, `LP:FR-01`, `LP:FR-03`.

---

#### **EP-DRV-002 — Ambil Profil & Status Driver**

| Atribut | Keterangan |
|---|---|
| Modul | Profil Driver (`DRV`) |
| Aktor | Driver |
| Method | `GET` |
| Endpoint | `/api/v1/drivers/me` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `driver` (`ownership = me`) |

**Deskripsi:** Mengambil profil Driver, `status_verifikasi`, `status_ketersediaan`, kendaraan aktif (`active_vehicle_id`), dan posisi terakhir. Boleh diakses meskipun `status_verifikasi` masih `PENDING` atau `REJECTED` (`TECHNICAL_PLAN.md` §9).

**Request Headers:** `Authorization: Bearer <access_token>`

**Path / Query Parameters:** Tidak ada.

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "driverId": "201",
    "userId": "102",
    "name": "Andi Pratama",
    "phone": "6281298765432",
    "verificationStatus": "APPROVED",
    "availabilityStatus": "OFFLINE",
    "activeVehicleId": "301",
    "lastLocation": {
      "lat": -7.6701234,
      "lng": 109.6543210,
      "updatedAt": "2026-12-04T05:00:00.000Z"
    }
  },
  "meta": {
    "requestId": "req-drv-002"
  }
}
```
*(Catatan: ringkasan rating bersifat opsional; bila belum tersedia, nilai dapat null. Rating tidak diwajibkan dan belum ada endpoint aktif; lihat Addendum Final Requirement Lock.)*

**Response Error:** `401 Unauthorized`, `403 Forbidden`, `404 Not Found` (`DRIVER_PROFILE_NOT_FOUND`).

**Validasi:** `role = 'driver'`; data diambil dari `users` + `drivers`.
**Hak Akses:** Driver pemilik akun.
**Tabel Database Terlibat:** `drivers` (SELECT), `users` (SELECT).
**Referensi Kebutuhan:** `PRD_S:FR-02`, `PRD_S:§6.2.C`, `PRD_S:AC-D03`.

---

#### **EP-DRV-003 — Ubah Status Online / Offline Driver**

| Atribut | Keterangan |
|---|---|
| Modul | Profil Driver (`DRV`) |
| Aktor | Driver |
| Method | `PATCH` |
| Endpoint | `/api/v1/drivers/me/availability` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `driver` berstatus `status_verifikasi = 'APPROVED'` (`ownership = me`) |

**Deskripsi:** Mengubah status ketersediaan Driver antara `ONLINE` dan `OFFLINE` serta menetapkan kendaraan aktif (`vehicleId`, menunggu konfirmasi **`TD-36`**). Driver yang belum disetujui atau sedang menangani order aktif ditolak.

**Request Headers:** `Authorization: Bearer <access_token>`, `Content-Type: application/json`

**Path / Query Parameters:** Tidak ada.

**Request Body**
```json
{
  "availabilityStatus": "ONLINE",
  "vehicleId": "301"
}
```

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "driverId": "201",
    "availabilityStatus": "ONLINE",
    "activeVehicleId": "301",
    "updatedAt": "2026-12-04T05:10:00.000Z"
  },
  "meta": {
    "requestId": "req-drv-003"
  }
}
```

**Response Error**
```json
{
  "error": {
    "code": "DRIVER_NOT_APPROVED",
    "message": "Akun driver belum disetujui untuk menerima pesanan."
  },
  "requestId": "req-drv-003"
}
```
Kode error lain: `403 Forbidden` (`DRIVER_NOT_APPROVED`, `VEHICLE_NOT_APPROVED`), `409 Conflict` (`DRIVER_HAS_ACTIVE_ORDER`), `422 Unprocessable Entity` (`VEHICLE_REQUIRED`, `VEHICLE_OWNERSHIP_INVALID`).

**Validasi:** `availabilityStatus` hanya `"ONLINE"` atau `"OFFLINE"` (`"ON_TRIP"` hanya diatur backend); Driver harus `APPROVED` dan tidak memiliki order aktif. Untuk Ojek/Mobil, `vehicleId` wajib milik Driver dan cocok dengan layanan. Eligibility kendaraan FOOD/DELIVERY mengikuti capability dan keputusan CR001-TBD-03.
**Hak Akses:** Hanya `driver` terverifikasi untuk profil sendiri.
**Tabel Database Terlibat:** `drivers` (SELECT, UPDATE `status_ketersediaan`, `active_vehicle_id`), `vehicles` (SELECT), `orders` (SELECT cek order aktif).
**Referensi Kebutuhan:** `PRD_S:§6.2.C`, `PRD_S:AC-D04`, `TECHNICAL_PLAN.md` §8.2, `TD-36`.

---

#### **EP-DRV-004 — Unggah / Unggah Ulang Dokumen Persyaratan Driver**

| Atribut | Keterangan |
|---|---|
| Modul | Profil Driver (`DRV`) |
| Aktor | Driver |
| Method | `POST` |
| Endpoint | `/api/v1/drivers/me/documents` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `driver` (`ownership = me`) |

**Deskripsi:** Mengunggah berkas persyaratan (`KTP`, `SIM`, `STNK`) beserta nomor dokumennya. Nomor dokumen dienkripsi AES-256-GCM sebelum disimpan ke `driver_documents.nomor_dokumen_encrypted`, dan berkas disimpan di *private storage* (`file_storage_key`, tanpa URL publik per `TD-27`). Jika Driver mengunggah ulang dokumen jenis yang sama setelah ditolak, dokumen lama ditandai `SUPERSEDED` dan `document_version` bertambah.

**Request Headers:** `Authorization: Bearer <access_token>`, `Content-Type: multipart/form-data`

**Path / Query Parameters:** Tidak ada.

**Request Body (`multipart/form-data`)**
- `documentType`: `"KTP"` | `"SIM"` | `"STNK"`
- `documentNumber`: string nomor dokumen (akan dienkripsi AES-256-GCM di backend)
- `file`: binary file (`image/jpeg`, `image/png`, atau `application/pdf`, batas ukuran tervalidasi)

*(Representasi payload metadata terstruktur untuk referensi uji kontrak)*:
```json
{
  "documentType": "KTP",
  "documentNumber": "3305010101900001",
  "file": "<binary_multipart_file>"
}
```

**Response Sukses (`201 Created`)**
```json
{
  "data": {
    "documentId": "401",
    "documentType": "KTP",
    "documentVersion": 1,
    "verificationStatus": "PENDING",
    "mimeType": "image/jpeg",
    "fileSizeBytes": 245760,
    "createdAt": "2026-12-04T04:25:00.000Z"
  },
  "meta": {
    "requestId": "req-drv-004"
  }
}
```
*(Catatan keamanan: respons tidak pernah mengembalikan `documentNumber` mentah atau `file_storage_key` internal).*

**Response Error**
```json
{
  "error": {
    "code": "INVALID_DOCUMENT_FILE",
    "message": "Format atau ukuran file dokumen tidak valid."
  },
  "requestId": "req-drv-004"
}
```
Kode error lain: `413 Payload Too Large` / `422 Unprocessable Entity` (`INVALID_MIME_TYPE`, `FILE_TOO_LARGE`, `INVALID_DOCUMENT_TYPE`).

**Validasi:** Validasi magic bytes & MIME (`jpeg/png/pdf`), batas ukuran maksimal, enkripsi `documentNumber`, dan sinkronisasi `drivers.status_verifikasi` ke `'UNDER_REVIEW'` bila seluruh jenis dokumen wajib telah lengkap.
**Hak Akses:** Hanya `driver` pemilik profil.
**Tabel Database Terlibat:** `driver_documents` (SELECT, UPDATE `SUPERSEDED` bila unggah ulang, INSERT), `drivers` (SELECT, UPDATE `status_verifikasi`).
**Referensi Kebutuhan:** `PRD_S:FR-04`, `PRD_S:AC-D02`, `LP:FR-03`, `LP` Alt #2, `TD-27`.

---

#### **EP-DRV-005 — Lihat Status Verifikasi & Alasan Penolakan Driver**

| Atribut | Keterangan |
|---|---|
| Modul | Profil Driver (`DRV`) |
| Aktor | Driver |
| Method | `GET` |
| Endpoint | `/api/v1/drivers/me/verification` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `driver` (`ownership = me`) |

**Deskripsi:** Menampilkan status verifikasi akun Driver secara keseluruhan beserta rincian status dan catatan Admin per dokumen agar Driver mengetahui dokumen mana yang perlu diperbaiki.

**Request Headers:** `Authorization: Bearer <access_token>`

**Path / Query Parameters:** Tidak ada.

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "driverId": "201",
    "overallStatus": "REJECTED",
    "verificationNote": "Foto SIM buram, mohon unggah ulang.",
    "verifiedAt": "2026-12-04T04:45:00.000Z",
    "documents": [
      {
        "documentId": "401",
        "documentType": "KTP",
        "documentVersion": 1,
        "verificationStatus": "APPROVED",
        "adminNote": null
      },
      {
        "documentId": "402",
        "documentType": "SIM",
        "documentVersion": 1,
        "verificationStatus": "REJECTED",
        "adminNote": "Foto SIM tidak terbaca jelas."
      }
    ]
  },
  "meta": {
    "requestId": "req-drv-005"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden`, `404 Not Found`.

**Validasi:** Hanya menampilkan dokumen terbaru yang bukan `SUPERSEDED` (atau disertai filter versi).
**Hak Akses:** Hanya `driver` pemilik profil.
**Tabel Database Terlibat:** `drivers` (SELECT), `driver_documents` (SELECT).
**Referensi Kebutuhan:** `PRD_S:FR-05`, `PRD_S:AC-D03`, `LP:FR-04`.

---

### Modul 4: Kendaraan Driver (`VEH`)

#### **EP-VEH-001 — Tambah Kendaraan Driver**

| Atribut | Keterangan |
|---|---|
| Modul | Kendaraan Driver (`VEH`) |
| Aktor | Driver |
| Method | `POST` |
| Endpoint | `/api/v1/drivers/me/vehicles` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `driver` (`ownership = me`) |

**Deskripsi:** Mendaftarkan kendaraan milik Driver (`MOTOR` ↔ `OJEK` atau `MOBIL` ↔ `MOBIL`). Pendaftaran tidak otomatis menyetujui kendaraan untuk `ONLINE`; verifikasi kendaraan mengikuti keputusan **`TD-36`**.

**Request Headers:** `Authorization: Bearer <access_token>`, `Content-Type: application/json`

**Path / Query Parameters:** Tidak ada.

**Request Body**
```json
{
  "serviceCode": "OJEK",
  "vehicleType": "MOTOR",
  "brandModel": "Honda Vario 125",
  "plateNumber": "AA1234XY",
  "stnkNumber": "STNK-99887766"
}
```

**Response Sukses (`201 Created`)**
```json
{
  "data": {
    "vehicleId": "301",
    "serviceId": "1",
    "serviceCode": "OJEK",
    "vehicleType": "MOTOR",
    "brandModel": "Honda Vario 125",
    "plateNumber": "AA1234XY",
    "verificationStatus": "PENDING",
    "createdAt": "2026-12-04T04:20:00.000Z"
  },
  "meta": {
    "requestId": "req-veh-001"
  }
}
```
*(Catatan keamanan: `no_stnk_encrypted` disimpan terenkripsi AES-256-GCM dan tidak dikembalikan mentah di response).*

**Response Error**
```json
{
  "error": {
    "code": "PLATE_NUMBER_ALREADY_REGISTERED",
    "message": "Nomor plat kendaraan sudah terdaftar."
  },
  "requestId": "req-veh-001"
}
```
Kode error lain: `409 Conflict` (`PLATE_NUMBER_ALREADY_REGISTERED`), `422 Unprocessable Entity` (`SERVICE_VEHICLE_MISMATCH`, `INVALID_SERVICE`).

**Validasi:** Endpoint kendaraan legacy menerima mapping `OJEK` (`MOTOR`) dan `MOBIL` (`MOBIL`); normalisasi `plateNumber` dan cek unik. Capability/vehicle type DELIVERY belum didefinisikan (`CR001-TBD-03`).
**Hak Akses:** Hanya `driver` pemilik profil.
**Tabel Database Terlibat:** `vehicles` (INSERT), `services` (SELECT), `drivers` (SELECT).
**Referensi Kebutuhan:** `PRD_S:FR-02`, `PRD_S:§6.2.B`, `LP:FR-03`, `TD-36`.

---

#### **EP-VEH-002 — Daftar Kendaraan Milik Driver**

| Atribut | Keterangan |
|---|---|
| Modul | Kendaraan Driver (`VEH`) |
| Aktor | Driver |
| Method | `GET` |
| Endpoint | `/api/v1/drivers/me/vehicles` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `driver` (`ownership = me`) |

**Deskripsi:** Menampilkan seluruh kendaraan yang terdaftar pada profil Driver pemanggil beserta status verifikasi dan status aktifnya (`TD-36`).

**Request Headers:** `Authorization: Bearer <access_token>`

**Path / Query Parameters:** Tidak ada.

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": [
    {
      "vehicleId": "301",
      "serviceId": "1",
      "serviceCode": "OJEK",
      "vehicleType": "MOTOR",
      "brandModel": "Honda Vario 125",
      "plateNumber": "AA1234XY",
      "verificationStatus": "APPROVED",
      "isActive": true
    }
  ],
  "meta": {
    "requestId": "req-veh-002"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden`.

**Validasi:** Filter `vehicles.driver_id = callerDriverId`.
**Hak Akses:** Hanya `driver` pemilik kendaraan.
**Tabel Database Terlibat:** `vehicles` (SELECT), `services` (SELECT), `drivers` (SELECT untuk `active_vehicle_id`).
**Referensi Kebutuhan:** `PRD_S:§6.2.B`, `PRD_S:AC-D04`, `LP:FR-03`, `TD-36`.

---

### Modul 5: Lokasi dan Geolocation (`LOC`)

#### **EP-LOC-001 — Kirim Pembaruan Lokasi GPS Driver**

| Atribut | Keterangan |
|---|---|
| Modul | Lokasi dan Geolocation (`LOC`) |
| Aktor | Driver |
| Method | `PUT` |
| Endpoint | `/api/v1/drivers/me/location` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `driver` berstatus `APPROVED` saat `ONLINE` atau `ON_TRIP` (`ownership = me`) |

**Deskripsi:** Memperbarui posisi terakhir Driver pada `drivers` (`lat_terakhir`, `lng_terakhir`, `last_location_updated_at`) untuk kebutuhan matching, sekaligus mencatat histori ke `driver_locations` (`accuracy_m`, `heading_deg`, `waktu_catat`, `order_id`). Interval target awal saat perjalanan aktif adalah 3–5 detik (`LP:NFR-02`), sedangkan threshold *stale*, izin latar belakang, dan aturan replay saat offline menunggu **`TD-37`**.

**Request Headers:** `Authorization: Bearer <access_token>`, `Content-Type: application/json`

**Path / Query Parameters:** Tidak ada.

**Request Body**
```json
{
  "lat": -7.6705123,
  "lng": 109.6548901,
  "accuracy": 8.5,
  "heading": 145.0,
  "recordedAt": "2026-12-04T05:15:10.000Z",
  "orderId": "1001"
}
```

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "accepted": true,
    "recordedAt": "2026-12-04T05:15:10.000Z"
  },
  "meta": {
    "requestId": "req-loc-001"
  }
}
```

**Response Error**
```json
{
  "error": {
    "code": "INVALID_COORDINATES",
    "message": "Koordinat lokasi tidak valid."
  },
  "requestId": "req-loc-001"
}
```
Kode error lain: `403 Forbidden` (`DRIVER_OFFLINE_OR_UNAPPROVED`, `ORDER_NOT_ASSIGNED_TO_DRIVER`), `422 Unprocessable Entity` (`STALE_LOCATION_TIMESTAMP`, `INVALID_COORDINATES`).

**Validasi:** `lat` ∈ `[-90, 90]`, `lng` ∈ `[-180, 180]`; `heading` ∈ `[0, 360]` (nullable); `accuracy >= 0` (nullable); jika `orderId` diisi, pastikan `orders.driver_id = callerDriverId` dan status order aktif; pembaruan tertunda (*out-of-order*) tidak boleh menimpa `drivers.last_location_updated_at` yang lebih baru (`TD-37`).
**Hak Akses:** Hanya `driver` terverifikasi saat `ONLINE` atau menangani order aktif.
**Tabel Database Terlibat:** `drivers` (SELECT, UPDATE `lat_terakhir`, `lng_terakhir`, `last_location_updated_at`), `driver_locations` (INSERT), `orders` (SELECT validasi `orderId`).
**Referensi Kebutuhan:** `PRD_S:FR-13`, `PRD_S:AC-P15`, `LP:FR-13`, `LP:NFR-02`, `DP §24.1`, `TD-37`.

---

#### **EP-LOC-002 — Lacak Lokasi Driver pada Pesanan Aktif**

| Atribut | Keterangan |
|---|---|
| Modul | Lokasi dan Geolocation (`LOC`) |
| Aktor | Pelanggan (pemilik), Driver (assigned), Admin (izin monitoring `TBD`) |
| Method | `GET` |
| Endpoint | `/api/v1/orders/{id}/tracking` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Pelanggan pemilik (`orders.customer_id = user.id`), Driver assigned (`orders.driver_id = driver.id`), atau Admin berizin spesifik (`TD-29`). **Manajer ditolak (`403`)**. |

**Deskripsi:** Mengembalikan posisi terkini Driver, arah hadap (`heading`), status pesanan terkini, ETA (jika tersedia), dan stempel waktu pembaruan terakhir (`updatedAt`) agar klien dapat mendeteksi data basi (*stale*) ketika offline (`DP §24.8`, `TD-37`).

**Request Headers:** `Authorization: Bearer <access_token>`

**Path Parameters:** `id` (`string` integer) — ID pesanan.

**Query Parameters:** Tidak ada.

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "orderId": "1001",
    "orderStatus": "DRIVER_EN_ROUTE",
    "driverLocation": {
      "lat": -7.6705123,
      "lng": 109.6548901,
      "heading": 145.0,
      "updatedAt": "2026-12-04T05:15:10.000Z",
      "isStale": false
    },
    "etaMinutes": 4
  },
  "meta": {
    "requestId": "req-loc-002"
  }
}
```

**Response Error**
```json
{
  "error": {
    "code": "TRACKING_NOT_AVAILABLE",
    "message": "Pelacakan hanya tersedia saat pesanan memiliki driver aktif."
  },
  "requestId": "req-loc-002"
}
```
Kode error lain: `403 Forbidden`, `404 Not Found` (`ORDER_NOT_FOUND`), `409 Conflict` (`TRACKING_NOT_AVAILABLE` saat `SEARCHING` atau sudah terminal).

**Validasi:** Pastikan pesanan berstatus aktif dengan Driver terpasang (`ACCEPTED`, `DRIVER_EN_ROUTE`, `DRIVER_ARRIVED`, `IN_TRIP`).
**Hak Akses:** Pemilik order, Driver assigned, atau Admin berizin monitoring.
**Tabel Database Terlibat:** `orders` (SELECT), `drivers` (SELECT `lat_terakhir`, `lng_terakhir`, `last_location_updated_at`), `driver_locations` (SELECT `heading_deg` terbaru).
**Referensi Kebutuhan:** `PRD_S:FR-13`, `PRD_S:AC-P15`, `PRD_S:AC-I02`, `LP:FR-13`, `TD-06`, `TD-37`.

---

### Modul 6: Tarif dan Estimasi Perjalanan (`PRC`)

#### **EP-PRC-001 — Daftar Katalog Layanan Resmi**

| Atribut | Keterangan |
|---|---|
| Modul | Tarif dan Estimasi Perjalanan (`PRC`) |
| Aktor | Pelanggan, Driver |
| Method | `GET` |
| Endpoint | `/api/v1/services` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | `customer`, `driver` |

**Deskripsi:** Mengembalikan empat code layanan resmi dengan availability backend. Fase rilis dan readiness mengikuti konfigurasi; layanan belum siap tidak ditawarkan untuk order.

**Request Headers:** `Authorization: Bearer <access_token>`

**Path / Query Parameters:** Tidak ada.

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": [
    {
      "serviceId": "1",
      "code": "OJEK",
      "name": "Ojek",
      "isOfficial": true,
      "isAvailableForNewOrders": true
    },
    {
      "serviceId": "2",
      "code": "MOBIL",
      "name": "Mobil",
      "isOfficial": true,
      "isAvailableForNewOrders": false
    },
    {
      "serviceId": "3",
      "code": "FOOD",
      "name": "Makanan",
      "isOfficial": true,
      "isAvailableForNewOrders": false
    },
    {
      "serviceId": "4",
      "code": "DELIVERY",
      "name": "Kirim",
      "isOfficial": true,
      "isAvailableForNewOrders": false
    }
  ],
  "meta": {
    "requestId": "req-prc-001"
  }
}
```

**Response Error:** `401 Unauthorized`.

**Validasi:** Hanya kode resmi OJEK/MOBIL/FOOD/DELIVERY. `isOfficial` menyatakan keanggotaan katalog, sedangkan `isAvailableForNewOrders` menyatakan kesiapan konfigurasi backend. Jangan simpulkan readiness dari kode resmi atau `services.status_aktif` saja.
**Hak Akses:** Pengguna terautentikasi (`customer`, `driver`).
**Tabel Database Terlibat:** `services` (SELECT).
**Referensi Kebutuhan:** `PRD_S:FR-06`, `PRD_S:AC-P04`, `LP:FR-06`.

---

#### **EP-PRC-002 — Hitung Estimasi Rute, ETA, dan Perkiraan Biaya *(Gated `TD-11`)***

| Atribut | Keterangan |
|---|---|
| Modul | Tarif dan Estimasi Perjalanan (`PRC`) |
| Aktor | Pelanggan |
| Method | `POST` |
| Endpoint | `/api/v1/pricing/estimates` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `customer` |

**Deskripsi:** Menghitung jarak rute, estimasi waktu tempuh (ETA), dan **"Perkiraan biaya"** dari backend menggunakan adapter peta (`TD-07`) dan konfigurasi `services`.
> **Ketentuan Gate `TD-11` (`PRD_S:D-25`):** Sebelum formula tarif final, komponen rincian, pembulatan, dan masa berlaku estimasi disetujui, endpoint ini tidak boleh menghasilkan tarif operasional final (pada pengembangan hanya dapat berjalan dalam mode stub berlabel jelas). Jika adapter peta gagal, kembalikan `503` dan **jangan** mengarang harga/ETA.

**Request Headers:** `Authorization: Bearer <access_token>`, `Content-Type: application/json`

**Path / Query Parameters:** Tidak ada.

**Request Body**
```json
{
  "serviceId": "1",
  "pickup": {
    "address": "Jl. Pemuda No. 10, Kebumen",
    "lat": -7.6701234,
    "lng": 109.6543210
  },
  "dropoff": {
    "address": "Alun-Alun Kebumen",
    "lat": -7.6685000,
    "lng": 109.6512000
  }
}
```

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "estimateRef": "<signed_estimate_ref_token>",
    "expiresAt": "2026-12-04T05:25:00.000Z",
    "serviceId": "1",
    "serviceCode": "OJEK",
    "distanceKm": 2.45,
    "durationMinutes": 8,
    "currency": "IDR",
    "estimatedFare": 12000.00,
    "fareLabel": "Perkiraan biaya",
    "breakdown": [
      {
        "label": "Tarif dasar & jarak",
        "amount": 12000.00
      }
    ],
    "paymentMethod": "CASH"
  },
  "meta": {
    "requestId": "req-prc-002"
  }
}
```
*(Rancangan teknis: `estimateRef` divalidasi pada pembuatan order. Token/cache merupakan opsi rancangan, bukan keputusan skema; mekanisme perlu disahkan sebelum implementasi.)*

**Response Error**
```json
{
  "error": {
    "code": "MAP_PROVIDER_UNAVAILABLE",
    "message": "Layanan peta sedang tidak tersedia untuk menghitung rute dan estimasi."
  },
  "requestId": "req-prc-002"
}
```
Kode error lain: `422 Unprocessable Entity` (`SAME_PICKUP_AND_DROPOFF`, `OUT_OF_SERVICE_AREA`, `SERVICE_INACTIVE`), `429 Too Many Requests`, `503 Service Unavailable` (`MAP_PROVIDER_UNAVAILABLE`).

**Validasi:** `serviceId` harus memiliki quote yang didukung. Kontrak koordinat ini berlaku untuk Ojek/Mobil; jangan gunakan sebagai kontrak FOOD/DELIVERY tanpa pemetaan field, tarif dan quote khusus yang disetujui. Koordinat valid, titik berbeda, dan area sesuai kebijakan (`TBD`, `PRD_S:D-13`).
**Hak Akses:** Hanya `customer`.
**Tabel Database Terlibat:** `services` (SELECT).
**Referensi Kebutuhan:** `PRD_S:FR-07`, `PRD_S:FR-08`, `PRD_S:AC-P03`, `PRD_S:AC-P05`, `LP:FR-08`, `LP:NFR-01`, `TD-07`, `TD-11`.

---

### Modul 7: Pemesanan Perjalanan (`ORD`)

#### **EP-ORD-001 — Buat Pesanan Transportasi secara Idempoten**

| Atribut | Keterangan |
|---|---|
| Modul | Pemesanan Perjalanan (`ORD`) |
| Aktor | Pelanggan |
| Method | `POST` |
| Endpoint | `/api/v1/orders` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `customer` (`ownership = me`) |

**Deskripsi:** Kontrak legacy ini membuat order Ojek/Mobil beserta payment Tunai `PENDING` dan riwayat status secara atomik, lalu memulai pencarian Driver. Backend mengabaikan nominal klien dan memvalidasi quote server. FOOD/DELIVERY menggunakan kontrak service-specific rancangan CR-001 di Bagian P karena bentuk order, policy, dan payment belum disahkan. Idempotensi berlaku pada semua create-order menurut kontrak masing-masing.

**Request Headers:** `Authorization: Bearer <access_token>`, `Content-Type: application/json`, `Idempotency-Key: <uuid-v4-wajib>`

**Path / Query Parameters:** Tidak ada.

**Request Body**
```json
{
  "serviceId": "1",
  "estimateRef": "<signed_estimate_ref_token>",
  "paymentMethod": "CASH",
  "pickup": {
    "address": "Jl. Pemuda No. 10, Kebumen",
    "lat": -7.6701234,
    "lng": 109.6543210
  },
  "dropoff": {
    "address": "Alun-Alun Kebumen",
    "lat": -7.6685000,
    "lng": 109.6512000
  }
}
```

**Response Sukses (`201 Created` untuk pesanan baru; `200 OK` untuk idempotent replay)**
```json
{
  "data": {
    "orderId": "1001",
    "serviceId": "1",
    "serviceCode": "OJEK",
    "status": "SEARCHING",
    "pickup": {
      "address": "Jl. Pemuda No. 10, Kebumen",
      "lat": -7.6701234,
      "lng": 109.6543210
    },
    "dropoff": {
      "address": "Alun-Alun Kebumen",
      "lat": -7.6685000,
      "lng": 109.6512000
    },
    "distanceKm": 2.45,
    "durationMinutes": 8,
    "currency": "IDR",
    "estimatedFare": 12000.00,
    "finalFare": null,
    "payment": {
      "method": "CASH",
      "status": "PENDING"
    },
    "orderedAt": "2026-12-04T05:18:00.000Z"
  },
  "meta": {
    "requestId": "req-ord-001"
  }
}
```

**Response Error**
```json
{
  "error": {
    "code": "ESTIMATE_EXPIRED",
    "message": "Estimasi biaya telah kedaluwarsa. Silakan hitung ulang perkiraan biaya."
  },
  "requestId": "req-ord-001"
}
```
Kode error lain: `400 Bad Request` (`MISSING_IDEMPOTENCY_KEY`), `409 Conflict` (`ACTIVE_ORDER_EXISTS` bila kebijakan 1 order aktif per pelanggan diterapkan, `IDEMPOTENCY_PAYLOAD_MISMATCH`), `422 Unprocessable Entity` (`PAYMENT_METHOD_NOT_SUPPORTED` adalah perilaku kode lama dan konflik produk; endpoint saat ini GATED/Tunai-only hingga kontrak Final Lock diperbarui, `ESTIMATE_EXPIRED`, `SAME_PICKUP_AND_DROPOFF`).

**Validasi:** Untuk endpoint legacy Ojek/Mobil, `Idempotency-Key` wajib, `paymentMethod` adalah `CASH`, dan `estimateRef` harus sah/belum kedaluwarsa; kode lokal masih menolak non-tunai menurut TD-34 lama, tetapi kontrak legacy tersebut superseded untuk scope produk dan route order masih GATED. Jangan aktifkan sebelum kontrak Final Lock, attempt, retry/fallback dan provider diselaraskan. Promo memerlukan validasi Bagian P; FOOD/DELIVERY mengikuti TBD operasi masing-masing.
**Hak Akses:** Hanya `customer`.
**Tabel Database Terlibat:** `orders` (SELECT idempotency, INSERT, UPDATE `SEARCHING`), `payments` (INSERT), `order_status_history` (INSERT), `services` (SELECT).
**Referensi Kebutuhan:** `PRD_S:FR-09`, `PRD_S:FR-16`, `PRD_S:AC-P06`, `PRD_S:AC-P07`, `LP:FR-09`, `TD-11`.

---

### Modul 8: Pencarian dan Penugasan Driver (`MTC`)

#### **EP-MTC-001 — Daftar Tawaran Pesanan Aktif untuk Driver**

| Atribut | Keterangan |
|---|---|
| Modul | Pencarian dan Penugasan Driver (`MTC`) |
| Aktor | Driver |
| Method | `GET` |
| Endpoint | `/api/v1/drivers/me/offers` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `driver` terverifikasi (`APPROVED`) dan berstatus `ONLINE` (`ownership = me`) |

**Deskripsi:** Mengambil daftar tawaran pesanan (`order_offers`) berstatus `PENDING` yang masih belum melewati `expires_at` milik Driver pemanggil.

**Request Headers:** `Authorization: Bearer <access_token>`

**Path / Query Parameters:** Tidak ada.

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": [
    {
      "offerId": "701",
      "orderId": "1001",
      "serviceCode": "OJEK",
      "status": "PENDING",
      "distanceToPickupKm": 0.85,
      "pickup": {
        "address": "Jl. Pemuda No. 10, Kebumen",
        "lat": -7.6701234,
        "lng": 109.6543210
      },
      "dropoff": {
        "address": "Alun-Alun Kebumen",
        "lat": -7.6685000,
        "lng": 109.6512000
      },
      "tripDistanceKm": 2.45,
      "estimatedFare": 12000.00,
      "currency": "IDR",
      "offeredAt": "2026-12-04T05:18:02.000Z",
      "expiresAt": "2026-12-04T05:18:22.000Z"
    }
  ],
  "meta": {
    "requestId": "req-mtc-001"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden` (`DRIVER_NOT_APPROVED` atau `DRIVER_OFFLINE`).

**Validasi:** `drivers.status_verifikasi = 'APPROVED'` dan `status_ketersediaan = 'ONLINE'`; filter `order_offers.driver_id = driver.id AND status_penawaran = 'PENDING' AND expires_at > NOW(3)`.
**Hak Akses:** Hanya `driver` eligible.
**Tabel Database Terlibat:** `order_offers` (SELECT), `orders` (SELECT), `services` (SELECT), `drivers` (SELECT).
**Referensi Kebutuhan:** `PRD_S:FR-11`, `PRD_S:AC-D06`, `PRD_S:AC-I07`, `LP:FR-11`, `TD-12`.

---

#### **EP-MTC-002 — Terima Tawaran Pesanan secara Atomik**

| Atribut | Keterangan |
|---|---|
| Modul | Pencarian dan Penugasan Driver (`MTC`) |
| Aktor | Driver |
| Method | `POST` |
| Endpoint | `/api/v1/orders/{id}/accept` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `driver` penerima `offerId` aktif (`status_verifikasi = 'APPROVED'`, `status_ketersediaan = 'ONLINE'`) |

**Deskripsi:** Mengklaim pesanan secara atomik dalam transaksi database dengan mengunci `orders.status_pesanan = 'SEARCHING'`, `orders.version`, dan `order_offers.status_penawaran = 'PENDING'`. Mengisi `orders.driver_id`, `orders.vehicle_id`, mengubah `orders.status_pesanan = 'ACCEPTED'`, mengubah `drivers.status_ketersediaan = 'ON_TRIP'`, serta membatalkan offer `PENDING` lain pada order yang sama.

**Request Headers:** `Authorization: Bearer <access_token>`, `Content-Type: application/json`

**Path Parameters:** `id` (`string` integer) — ID pesanan.

**Request Body**
```json
{
  "offerId": "701"
}
```

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "orderId": "1001",
    "offerId": "701",
    "status": "ACCEPTED",
    "version": 3,
    "vehicleId": "301",
    "acceptedAt": "2026-12-04T05:18:08.000Z"
  },
  "meta": {
    "requestId": "req-mtc-002"
  }
}
```

**Response Error**
```json
{
  "error": {
    "code": "ORDER_ALREADY_CLAIMED",
    "message": "Pesanan sudah diterima driver lain atau tidak lagi tersedia."
  },
  "requestId": "req-mtc-002"
}
```
Kode error lain: `403 Forbidden`, `404 Not Found`, `409 Conflict` (`ORDER_ALREADY_CLAIMED`, `OFFER_EXPIRED`, `DRIVER_NOT_ELIGIBLE`).

**Validasi:** `offerId` milik `driver.id` & `order.id`; `order_offers.status_penawaran = 'PENDING'` & `expires_at >= NOW(3)`; `orders.status_pesanan = 'SEARCHING'`; `drivers.active_vehicle_id` sesuai `orders.service_id`.
**Hak Akses:** Hanya Driver penerima offer yang sah.
**Tabel Database Terlibat:** `orders` (SELECT FOR UPDATE, UPDATE), `order_offers` (UPDATE `ACCEPTED` & `CANCELLED`), `drivers` (UPDATE `ON_TRIP`), `order_status_history` (INSERT).
**Referensi Kebutuhan:** `PRD_S:FR-10`, `PRD_S:FR-12`, `PRD_S:AC-D05`, `PRD_S:AC-P09`, `LP:FR-11`, `LP:FR-12`.

---

#### **EP-MTC-003 — Tolak Tawaran Pesanan**

| Atribut | Keterangan |
|---|---|
| Modul | Pencarian dan Penugasan Driver (`MTC`) |
| Aktor | Driver |
| Method | `POST` |
| Endpoint | `/api/v1/orders/{id}/reject` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `driver` penerima `offerId` aktif |

**Deskripsi:** Menandai tawaran pesanan sebagai `REJECTED` pada `order_offers` dan memicu modul matching mencari kandidat Driver berikutnya (atau menetapkan `NO_DRIVER` jika kandidat habis sesuai `TD-12`).

**Request Headers:** `Authorization: Bearer <access_token>`, `Content-Type: application/json`

**Path Parameters:** `id` (`string` integer) — ID pesanan.

**Request Body**
```json
{
  "offerId": "701",
  "reason": "Jarak penjemputan terlalu jauh"
}
```

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "orderId": "1001",
    "offerId": "701",
    "offerStatus": "REJECTED",
    "respondedAt": "2026-12-04T05:18:10.000Z"
  },
  "meta": {
    "requestId": "req-mtc-003"
  }
}
```

**Response Error:** `403 Forbidden`, `404 Not Found`, `409 Conflict` (`OFFER_NOT_PENDING`).

**Validasi:** `offerId` milik pemanggil dan masih `PENDING`.
**Hak Akses:** Hanya Driver penerima tawaran.
**Tabel Database Terlibat:** `order_offers` (UPDATE `status_penawaran = 'REJECTED'`, `responded_at`, `reject_reason`), `orders` (SELECT).
**Referensi Kebutuhan:** `PRD_S:FR-12`, `PRD_S:AC-D05`, `LP:FR-11`, `LP:FR-12`, `TD-12`.

---

### Modul 9: Status Perjalanan (`TRP`)

#### **EP-TRP-001 — Kirim Event Pembaruan Status Perjalanan Driver**

| Atribut | Keterangan |
|---|---|
| Modul | Status Perjalanan (`TRP`) |
| Aktor | Driver |
| Method | `POST` |
| Endpoint | `/api/v1/orders/{id}/events` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `driver` yang ditugaskan (`orders.driver_id = driver.id`) |

**Deskripsi:** Menjalankan transisi status perjalanan berbasis event (`START_PICKUP`, `DRIVER_ARRIVED` *[opsional/TBD `PRD_S:D-23`]`, `START_TRIP`, `COMPLETE_TRIP`) menggunakan validasi *state machine* dan `version` *optimistic locking* di server. Klien tidak mengirim `status_pesanan` bebas.
> **Penting:** Event `COMPLETE_TRIP` menetapkan `orders.status_pesanan = 'COMPLETED'`, **tetapi tidak pernah otomatis menandai `payments.status_pembayaran = 'PAID'`** (`AC-I03`, `TD-14`). Penetapan nilai `orders.tarif` final menunggu formula tarif `TD-11`.

**Request Headers:** `Authorization: Bearer <access_token>`, `Content-Type: application/json`

**Path Parameters:** `id` (`string` integer) — ID pesanan.

**Request Body**
```json
{
  "event": "START_PICKUP",
  "version": 3,
  "note": "Menuju titik jemput"
}
```
*(Nilai `event` yang sah: `"START_PICKUP"` [ACCEPTED → DRIVER_EN_ROUTE], `"DRIVER_ARRIVED"` [TBD `PRD_S:D-23`], `"START_TRIP"` [DRIVER_EN_ROUTE/DRIVER_ARRIVED → IN_TRIP], `"COMPLETE_TRIP"` [IN_TRIP → COMPLETED]).*

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "orderId": "1001",
    "previousStatus": "ACCEPTED",
    "currentStatus": "DRIVER_EN_ROUTE",
    "version": 4,
    "finalFare": null,
    "paymentStatus": "PENDING",
    "updatedAt": "2026-12-04T05:19:00.000Z"
  },
  "meta": {
    "requestId": "req-trp-001"
  }
}
```

**Response Error**
```json
{
  "error": {
    "code": "INVALID_STATE_TRANSITION",
    "message": "Perubahan status perjalanan tidak sesuai urutan."
  },
  "requestId": "req-trp-001"
}
```
Kode error lain: `403 Forbidden`, `404 Not Found`, `409 Conflict` (`INVALID_STATE_TRANSITION`, `VERSION_CONFLICT`).

**Validasi:** Pastikan `orders.driver_id = callerDriverId`; cocokkan `version` dengan `orders.version`; terapkan transisi state machine resmi; saat `COMPLETE_TRIP`, kembalikan `drivers.status_ketersediaan = 'ONLINE'` dan catat `order_status_history`.
**Hak Akses:** Hanya Driver yang ditugaskan; Pelanggan **dilarang** memicu `COMPLETE_TRIP`.
**Tabel Database Terlibat:** `orders` (SELECT, UPDATE `status_pesanan`, `version`, `tarif`, `waktu_selesai`), `order_status_history` (INSERT), `drivers` (UPDATE `status_ketersediaan` saat selesai), `payments` (SELECT/UPDATE `'UNPAID'` bila disepakati).
**Referensi Kebutuhan:** `PRD_S:FR-14`, `PRD_S:AC-D07`, `PRD_S:AC-P10`, `PRD_S:AC-I02`, `PRD_S:AC-I03`, `LP:FR-14`, `TD-11`, `TD-13`, `TD-14`.

---

### Modul 10: Pembatalan (`CNC`)

#### **EP-CNC-001 — Ajukan atau Konfirmasi Pembatalan Pesanan *(Gated `TD-13`)***

| Atribut | Keterangan |
|---|---|
| Modul | Pembatalan (`CNC`) |
| Aktor | Pelanggan (pemilik), Driver (assigned — kelayakan `TBD` `PRD_S:D-09`) |
| Method | `POST` |
| Endpoint | `/api/v1/orders/{id}/cancellations` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Pelanggan pemilik atau Driver assigned sesuai matriks pembatalan **`PRD_S:D-09` (`TD-13`)** |

**Deskripsi:** Memeriksa kelayakan pembatalan berdasarkan status order (`SEARCHING`, `ACCEPTED`, `DRIVER_EN_ROUTE`, sedangkan `IN_TRIP` masih nonaktif/`TBD`) dan mengeksekusi pembatalan. Mode `"preview"` menampilkan pratinjau apakah ada biaya pembatalan; mode `"confirm"` mengubah status menjadi `CANCELLED`.
> **Ketentuan Gate `TD-13` (`PRD_S:D-09`, `DP:D-17`):** Aturan siapa yang boleh membatalkan per status, batas waktu gratis, alasan wajib, dan nominal `cancellation_fee` tetap **`TBD`**. Klien tidak pernah mengirim angka biaya.

**Request Headers:** `Authorization: Bearer <access_token>`, `Content-Type: application/json`

**Path Parameters:** `id` (`string` integer) — ID pesanan.

**Request Body**
```json
{
  "action": "confirm",
  "reason": "Waktu tunggu terlalu lama",
  "version": 3
}
```

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "orderId": "1001",
    "action": "confirm",
    "orderStatus": "CANCELLED",
    "cancelledByRole": "customer",
    "cancellationFee": 0.00,
    "currency": "IDR",
    "paymentStatus": "CANCELLED",
    "cancelledAt": "2026-12-04T05:20:00.000Z"
  },
  "meta": {
    "requestId": "req-cnc-001"
  }
}
```

**Response Error**
```json
{
  "error": {
    "code": "CANCELLATION_NOT_ALLOWED",
    "message": "Pesanan pada status saat ini tidak dapat dibatalkan."
  },
  "requestId": "req-cnc-001"
}
```
Kode error lain: `403 Forbidden`, `404 Not Found`, `409 Conflict` (`CANCELLATION_NOT_ALLOWED`, `ALREADY_TERMINAL`, `VERSION_CONFLICT`).

**Validasi:** `action` `"preview"` atau `"confirm"`; status order belum terminal dan diperbolehkan untuk role pemanggil sesuai kebijakan `TD-13`; pada `confirm`, batalkan `order_offers` `PENDING`, kembalikan `drivers.status_ketersediaan` jika Driver sudah ditugaskan, dan sesuaikan `payments` (`CANCELLED` jika tanpa biaya).
**Hak Akses:** Pemilik order atau Driver assigned sesuai aturan `TD-13`.
**Tabel Database Terlibat:** `orders` (UPDATE `status_pesanan`, `cancelled_by_role`, `cancelled_by_user_id`, `cancellation_reason`, `cancellation_fee`, `waktu_selesai`, `version`), `order_offers` (UPDATE), `order_status_history` (INSERT), `drivers` (UPDATE), `payments` (UPDATE).
**Referensi Kebutuhan:** `PRD_S:FR-09`, `PRD_S:§7.5`, `PRD_S:§12.3`, `PRD_S:AC-P12`, `PRD_S:D-09`, `DP:D-17`, `TD-13`.


---

### Modul 11: Pembayaran Tunai (`PAY`)

#### **EP-PAY-001 — Lihat Status & Rincian Pembayaran Pesanan**

| Atribut | Keterangan |
|---|---|
| Modul | Pembayaran Tunai (`PAY`) |
| Aktor | Pelanggan (pemilik), Driver (assigned), Admin (berizin baca `TD-29`) |
| Method | `GET` |
| Endpoint | `/api/v1/orders/{id}/payment` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | `customer` pemilik order, `driver` assigned pada order, atau `admin` berizin baca transaksi |

**Deskripsi:** Mengembalikan data pembayaran terpisah dari status order. Kontrak lama menjamin `CASH` hanya untuk Ojek/Mobil. Metode dan payment lifecycle FOOD/DELIVERY tetap TBD (`CR001-TBD-08`); gateway/non-tunai tunduk pada `TD-34`.

**Request Headers:** `Authorization: Bearer <access_token>`

**Path Parameters:** `id` (`string` integer) — ID pesanan.

**Query Parameters:** Tidak ada.

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "paymentId": "801",
    "orderId": "1001",
    "orderStatus": "COMPLETED",
    "paymentMethod": "CASH",
    "amount": 12000.00,
    "currency": "IDR",
    "paymentStatus": "PENDING",
    "paidAt": null
  },
  "meta": {
    "requestId": "req-pay-001"
  }
}
```
*(Catatan `TD-14` / `PRD_S:AC-I03`: walaupun `orderStatus` sudah `"COMPLETED"`, `paymentStatus` tetap `"PENDING"` / `"UNPAID"` dan tidak otomatis menjadi `"PAID"`).*

**Response Error:** `401 Unauthorized`, `403 Forbidden`, `404 Not Found` (`PAYMENT_NOT_FOUND`).

**Validasi:** Periksa kepemilikan order (`orders.customer_id` / `orders.driver_id`) atau izin baca Admin.
**Hak Akses:** Pelanggan pemilik, Driver assigned, Admin berizin. **Manajer tidak mengakses endpoint per-order ini**.
**Tabel Database Terlibat:** `payments` (SELECT), `orders` (SELECT).
**Referensi Kebutuhan:** `PRD_S:FR-16`, `PRD_S:AC-P13`, `PRD_S:AC-A06`, `PRD_S:AC-I03`, `LP:FR-16`, `LP:FR-17`, `TD-14`.

---

#### **EP-PAY-002 — Konfirmasi Pelunasan Tunai *(Placeholder `TBD` `TD-14` — JANGAN AKTIFKAN)***

| Atribut | Keterangan |
|---|---|
| Modul | Pembayaran Tunai (`PAY`) |
| Aktor | **Belum Diputuskan (`TBD` `PRD_S:D-18` / `TD-14`)** *(kandidat: Driver assigned)* |
| Method | `POST` |
| Endpoint | `/api/v1/orders/{id}/payment/cash-confirm` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | **Diblokir / Nonaktif sampai `TD-14` disetujui** |

**Deskripsi:** *Placeholder* batas kontrak untuk konfirmasi penerimaan pembayaran Tunai (`payments.status_pembayaran = 'PAID'`, `payments.confirmed_by`, `payments.waktu_bayar`). Sesuai **`TECHNICAL_PLAN.md` §8.2 & §13.2**, endpoint ini **dilarang diaktifkan** sebelum pemilik proyek dan operasional menetapkan: (1) aktor pengonfirmasi, (2) waktu pencatatan lunas, (3) bukti konfirmasi, dan (4) penanganan sengketa (`PRD_S:D-18`, `TD-14` Release Gate).

**Request Headers:** `Authorization: Bearer <access_token>`, `Content-Type: application/json`

**Path Parameters:** `id` (`string` integer) — ID pesanan.

**Request Body *(Placeholder — belum final)***
```json
{
  "confirmedAmount": 12000.00
}
```

**Response Sukses *(Placeholder — hanya berlaku setelah `TD-14` disahkan)***
```json
{
  "data": {
    "paymentId": "801",
    "orderId": "1001",
    "paymentStatus": "PAID",
    "paidAt": "2026-12-04T05:32:00.000Z"
  },
  "meta": {
    "requestId": "req-pay-002"
  }
}
```

**Response Error (Status Saat Ini Sebelum `TD-14` Disetujui — `501 Not Implemented` / `403 Forbidden`)**
```json
{
  "error": {
    "code": "CASH_CONFIRMATION_NOT_ENABLED",
    "message": "Mekanisme konfirmasi pembayaran tunai belum diaktifkan sebelum keputusan operasional disahkan."
  },
  "requestId": "req-pay-002"
}
```

**Validasi:** Saat ini wajib mengembalikan penolakan terklasifikasi (`501` / feature-gate nonaktif). Setelah `TD-14` disetujui: validasi aktor sah, `orders.status_pesanan = 'COMPLETED'`, dan cegah konfirmasi ganda (`409`).
**Hak Akses:** Diblokir hingga `TD-14` disahkan.
**Tabel Database Terlibat:** `payments` (UPDATE `status_pembayaran`, `confirmed_by`, `waktu_bayar`), `orders` (SELECT), `audit_logs` (INSERT bila disyaratkan).
**Referensi Kebutuhan:** `PRD_S:FR-16`, `PRD_S:§7.6`, `PRD_S:AC-D10`, `PRD_S:D-18`, `TD-14`.

---

### Modul 12: Komisi dan Pendapatan Driver (`ERN`)

#### **EP-ERN-001 — Lihat Riwayat & Ringkasan Pendapatan Driver *(Gated `TD-15`)***

| Atribut | Keterangan |
|---|---|
| Modul | Komisi dan Pendapatan Driver (`ERN`) |
| Aktor | Driver |
| Method | `GET` |
| Endpoint | `/api/v1/drivers/me/earnings` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `driver` (`ownership = me`) |

**Deskripsi:** Mengembalikan ringkasan dan daftar catatan pendapatan Driver dari tabel `driver_earnings`.
> **Release Gate `TD-15` (`PRD_S:D-17`):** Nilai `commissionAmount` (`komisi_perusahaan`) dan `netEarnings` (`pendapatan_driver`) tidak boleh dihitung atau dikembalikan sebagai data final sebelum formula komisi, pembulatan, waktu pengakuan, dan aturan pada pembatalan disetujui. Sebelum `TD-15` disahkan, baris berstatus `PENDING_RULE` hanya mengembalikan metadata dengan nilai komisi/pendapatan bersih `null`.

**Request Headers:** `Authorization: Bearer <access_token>`

**Path Parameters:** Tidak ada.

**Query Parameters:** `from` (ISO-8601 UTC, opsional), `to` (ISO-8601 UTC, opsional), `page` (default `1`), `limit` (default `20`).

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "summary": {
      "currency": "IDR",
      "totalGrossFare": 12000.00,
      "totalCommission": null,
      "totalNetEarnings": null,
      "calculationRuleStatus": "PENDING_APPROVAL_TD_15"
    },
    "items": [
      {
        "earningId": "901",
        "orderId": "1001",
        "grossFare": 12000.00,
        "commissionAmount": null,
        "netEarnings": null,
        "earningStatus": "PENDING_RULE",
        "calculatedAt": null,
        "createdAt": "2026-12-04T05:32:00.000Z"
      }
    ]
  },
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 1,
    "totalPages": 1,
    "requestId": "req-ern-001"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden`, `422 Unprocessable Entity` (`INVALID_DATE_RANGE`).

**Validasi:** Filter `driver_earnings.driver_id = callerDriverId`; rentang tanggal `from <= to`.
**Hak Akses:** Hanya `driver` pemilik data.
**Tabel Database Terlibat:** `driver_earnings` (SELECT), `orders` (SELECT).
**Referensi Kebutuhan:** `PRD_S:FR-18`, `PRD_S:AC-D09`, `LP:FR-18`, `PRD_S:D-17`, `TD-15`.

---

### Modul 13: Riwayat Perjalanan (`HST`)

#### **EP-HST-001 — Daftar Riwayat Pesanan dan Transaksi**

| Atribut | Keterangan |
|---|---|
| Modul | Riwayat Perjalanan (`HST`) |
| Aktor | Pelanggan, Driver |
| Method | `GET` |
| Endpoint | `/api/v1/orders` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | `customer` (`orders.customer_id = user.id`) atau `driver` (`orders.driver_id = driver.id`). *(Admin memakai `EP-ADM-002`)* |

**Deskripsi:** Mengambil daftar riwayat pesanan pengguna terurut terbaru (`waktu_pesan DESC`). Untuk kebutuhan tab **Transaksi** Pelanggan (`DP §24.7`), query parameter `?view=transactions` mengecualikan pesanan berstatus `NO_DRIVER` dan `CANCELLED` tanpa biaya pembatalan (`cancellation_fee IS NULL OR cancellation_fee = 0`).

**Request Headers:** `Authorization: Bearer <access_token>`

**Path Parameters:** Tidak ada.

**Query Parameters:**
- `view`: `"orders"` (default) | `"transactions"`
- `status`: filter status `orders.status_pesanan` (opsional)
- `from`, `to`: rentang waktu `waktu_pesan` ISO-8601 UTC (opsional)
- `page` (default `1`), `limit` (default `20`, maks `100`)

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": [
    {
      "orderId": "1001",
      "serviceCode": "OJEK",
      "serviceName": "Ojek",
      "status": "COMPLETED",
      "pickupAddress": "Jl. Pemuda No. 10, Kebumen",
      "dropoffAddress": "Alun-Alun Kebumen",
      "estimatedFare": 12000.00,
      "finalFare": null,
      "cancellationFee": null,
      "currency": "IDR",
      "payment": {
        "method": "CASH",
        "status": "PENDING"
      },
      "orderedAt": "2026-12-04T05:18:00.000Z",
      "completedAt": "2026-12-04T05:31:00.000Z"
    }
  ],
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 1,
    "totalPages": 1,
    "requestId": "req-hst-001"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden`, `422 Unprocessable Entity` (`INVALID_FILTER_PARAMETER`).

**Validasi:** Abaikan parameter pemilik arbitrer bila dikirim klien; selalu ikat filter ke `user.id` / `driver.id` dari token.
**Hak Akses:** Hanya Pelanggan atau Driver untuk riwayat masing-masing.
**Tabel Database Terlibat:** `orders` (SELECT), `services` (SELECT), `payments` (SELECT).
**Referensi Kebutuhan:** `PRD_S:FR-15`, `PRD_S:AC-P14`, `PRD_S:AC-D08`, `LP:FR-15`, `DP §24.7`.

---

#### **EP-HST-002 — Detail Pesanan & Riwayat Status Perjalanan**

| Atribut | Keterangan |
|---|---|
| Modul | Riwayat Perjalanan (`HST`) |
| Aktor | Pelanggan (pemilik), Driver (assigned), Admin (berizin baca) |
| Method | `GET` |
| Endpoint | `/api/v1/orders/{id}` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | `customer` pemilik, `driver` assigned, atau `admin` berizin baca (`TD-29`). **Manajer ditolak (`403`)**. |

**Deskripsi:** Mengembalikan detail lengkap satu pesanan, info minimal Driver & kendaraan (`AC-P09` setelah Driver ditugaskan), rincian biaya/pembatalan, status pembayaran terpisah, serta linimasa dari `order_status_history`. Menerapkan minimisasi data antar-aktor (Driver hanya menerima nama panggilan/nama tampilan Pelanggan yang diperlukan untuk penjemputan, tanpa email/data akun lengkap).

**Request Headers:** `Authorization: Bearer <access_token>`

**Path Parameters:** `id` (`string` integer) — ID pesanan.

**Query Parameters:** Tidak ada.

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "orderId": "1001",
    "serviceCode": "OJEK",
    "serviceName": "Ojek",
    "status": "ACCEPTED",
    "version": 3,
    "pickup": {
      "address": "Jl. Pemuda No. 10, Kebumen",
      "lat": -7.6701234,
      "lng": 109.6543210
    },
    "dropoff": {
      "address": "Alun-Alun Kebumen",
      "lat": -7.6685000,
      "lng": 109.6512000
    },
    "distanceKm": 2.45,
    "durationMinutes": 8,
    "estimatedFare": 12000.00,
    "finalFare": null,
    "cancellationFee": null,
    "cancelledByRole": null,
    "currency": "IDR",
    "driver": {
      "driverId": "201",
      "name": "Andi Pratama",
      "vehicle": {
        "vehicleType": "MOTOR",
        "brandModel": "Honda Vario 125",
        "plateNumber": "AA1234XY"
      }
    },
    "payment": {
      "method": "CASH",
      "status": "PENDING",
      "paidAt": null
    },
    "statusHistory": [
      {
        "fromStatus": null,
        "toStatus": "CREATED",
        "actorRole": "customer",
        "createdAt": "2026-12-04T05:18:00.000Z"
      },
      {
        "fromStatus": "CREATED",
        "toStatus": "SEARCHING",
        "actorRole": "system",
        "createdAt": "2026-12-04T05:18:00.120Z"
      },
      {
        "fromStatus": "SEARCHING",
        "toStatus": "ACCEPTED",
        "actorRole": "driver",
        "createdAt": "2026-12-04T05:18:08.000Z"
      }
    ],
    "orderedAt": "2026-12-04T05:18:00.000Z",
    "completedAt": null
  },
  "meta": {
    "requestId": "req-hst-002"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden`, `404 Not Found` (`ORDER_NOT_FOUND`).

**Validasi:** Pastikan `orders.id` ada dan lolos cek kepemilikan/penugasan/permission Admin.
**Hak Akses:** Pelanggan pemilik, Driver assigned, Admin berizin baca.
**Tabel Database Terlibat:** `orders` (SELECT), `services` (SELECT), `drivers` (SELECT), `users` (SELECT nama), `vehicles` (SELECT), `payments` (SELECT), `order_status_history` (SELECT).
**Referensi Kebutuhan:** `PRD_S:FR-15`, `PRD_S:AC-P09`, `PRD_S:AC-P10`, `PRD_S:AC-P13`, `PRD_S:AC-P14`, `PRD_S:AC-D08`, `PRD_S:AC-I05`, `LP:FR-15`.

---

### Modul 14: Notifikasi (`NTF`)

#### **EP-NTF-001 — Daftar Notifikasi In-App Pengguna**

| Atribut | Keterangan |
|---|---|
| Modul | Notifikasi (`NTF`) |
| Aktor | Pelanggan, Driver, Admin, Manajer |
| Method | `GET` |
| Endpoint | `/api/v1/notifications` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Semua peran terautentikasi (`notifications.user_id = user.id`) |

**Deskripsi:** Mengambil daftar notifikasi *in-app* milik pengguna terautentikasi serta jumlah notifikasi yang belum dibaca. Terpisah dari pengiriman push/SMS (`PRD_S:D-19`, `TD-18`).

**Request Headers:** `Authorization: Bearer <access_token>`

**Path Parameters:** Tidak ada.

**Query Parameters:** `isRead` (`true`/`false`, opsional), `page` (default `1`), `limit` (default `20`).

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "unreadCount": 1,
    "items": [
      {
        "notificationId": "1201",
        "orderId": "1001",
        "eventType": "DRIVER_ASSIGNED",
        "channel": "IN_APP",
        "title": "Driver ditemukan",
        "body": "Driver sedang menuju titik penjemputan Anda.",
        "payload": {
          "orderId": "1001"
        },
        "isRead": false,
        "readAt": null,
        "createdAt": "2026-12-04T05:18:08.000Z"
      }
    ]
  },
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 1,
    "totalPages": 1,
    "requestId": "req-ntf-001"
  }
}
```

**Response Error:** `401 Unauthorized`.

**Validasi:** Filter ketat `notifications.user_id = callerUserId`.
**Hak Akses:** Pemilik notifikasi.
**Tabel Database Terlibat:** `notifications` (SELECT).
**Referensi Kebutuhan:** `PRD_S:FR-24`, `PRD_S:AC-I07`, `LP:FR-24`, `TD-18`.

---

#### **EP-NTF-002 — Tandai Notifikasi Telah Dibaca**

| Atribut | Keterangan |
|---|---|
| Modul | Notifikasi (`NTF`) |
| Aktor | Pelanggan, Driver, Admin, Manajer |
| Method | `PATCH` |
| Endpoint | `/api/v1/notifications/{id}` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Pemilik notifikasi (`notifications.user_id = user.id`) |

**Deskripsi:** Memperbarui status `is_read = TRUE` dan `read_at = NOW(3)` pada satu notifikasi milik pengguna sendiri.

**Request Headers:** `Authorization: Bearer <access_token>`, `Content-Type: application/json`

**Path Parameters:** `id` (`string` integer) — ID notifikasi.

**Request Body**
```json
{
  "isRead": true
}
```

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "notificationId": "1201",
    "isRead": true,
    "readAt": "2026-12-04T05:20:00.000Z"
  },
  "meta": {
    "requestId": "req-ntf-002"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden`, `404 Not Found` (`NOTIFICATION_NOT_FOUND`).

**Validasi:** `isRead` harus boolean `true`; pastikan `notifications.user_id = callerUserId`.
**Hak Akses:** Pemilik notifikasi.
**Tabel Database Terlibat:** `notifications` (SELECT, UPDATE `is_read`, `read_at`).
**Referensi Kebutuhan:** `PRD_S:FR-24`, `PRD_S:AC-I07`, `LP:FR-24`, `TD-18`.

---

### Modul 15: Bantuan dan Pengaduan (`SUP`)

#### **EP-SUP-001 — Ambil Konfigurasi Saluran Bantuan & Nomor Darurat**

| Atribut | Keterangan |
|---|---|
| Modul | Bantuan dan Pengaduan (`SUP`) |
| Aktor | Pelanggan, Driver |
| Method | `GET` |
| Endpoint | `/api/v1/support/config` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Pengguna terautentikasi (`customer`, `driver`) |

**Deskripsi:** Mengambil kontak saluran Bantuan dan nomor darurat dari `support_configs` untuk ditampilkan pada `HelpSheet` saat pesanan aktif (`PRD_S:AC-P11`, `DP §24.5`, `PRD1:FR-010`). Jika belum dikonfigurasi pada **`TD-22` (`PRD_S:D-06`, `D-10`)**, backend mengembalikan nilai `null` terstruktur dan **tidak boleh** mengembalikan nomor fiktif.

**Request Headers:** `Authorization: Bearer <access_token>`

**Path / Query Parameters:** Tidak ada.

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "configKey": "CUSTOMER_ACTIVE_ORDER_HELP",
    "supportChannel": {
      "type": null,
      "contactValue": null
    },
    "emergencyNumber": null,
    "isConfigured": false
  },
  "meta": {
    "requestId": "req-sup-001"
  }
}
```

**Response Error:** `401 Unauthorized`.

**Validasi:** Mengambil baris `support_configs` yang `is_active = TRUE`.
**Hak Akses:** Pengguna terautentikasi.
**Tabel Database Terlibat:** `support_configs` (SELECT).
**Referensi Kebutuhan:** `PRD_S:AC-P11`, `PRD_S:D-06`, `PRD_S:D-10`, `PRD1:FR-010`, `DP §24.5`, `TD-22`.

---

#### **EP-SUP-002 — Ajukan Keluhan Pesanan *(Kondisional / Gated `TD-21`)***

| Atribut | Keterangan |
|---|---|
| Modul | Bantuan dan Pengaduan (`SUP`) |
| Aktor | Pelanggan (pemilik), Driver *(cakupan Driver menunggu `PRD_S:D-24` / `TD-21`)* |
| Method | `POST` |
| Endpoint | `/api/v1/orders/{id}/complaints` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | **Kondisional/Gated `TD-21`**: Pelanggan pemilik order (dan Driver assigned hanya jika `PRD_S:D-24` disetujui) |

**Deskripsi:** Mencatat keluhan terkait satu pesanan ke tabel `complaints` dengan status awal `OPEN`.
> **Ketentuan Konflik & Gate `TD-21` (`TECHNICAL_PLAN.md` §2 & §17.1):** `PRD_S:FR-20` menandai keluhan MVP namun baris pemetaan juga mencantumkan `AC-P11` untuk Bantuan, sedangkan `PRD_S:D-24` menanyakan apakah Driver dapat mengajukan keluhan. Endpoint ini **belum diaktifkan** untuk klien sebelum `TD-21` diputuskan.

**Request Headers:** `Authorization: Bearer <access_token>`, `Content-Type: application/json`

**Path Parameters:** `id` (`string` integer) — ID pesanan.

**Request Body**
```json
{
  "category": "TARIF",
  "description": "Kendala terkait perhitungan jarak pada pesanan."
}
```

**Response Sukses (`201 Created`)**
```json
{
  "data": {
    "complaintId": "1301",
    "orderId": "1001",
    "category": "TARIF",
    "status": "OPEN",
    "createdAt": "2026-12-04T06:00:00.000Z"
  },
  "meta": {
    "requestId": "req-sup-002"
  }
}
```

**Response Error:** `403 Forbidden` (`COMPLAINT_SUBMISSION_NOT_ENABLED` sebelum `TD-21` atau jika role tidak berhak), `404 Not Found`, `422 Unprocessable Entity`.

**Validasi:** `category` dan `description` wajib tidak kosong; validasi kepemilikan `orders.id`.
**Hak Akses:** Pemilik order (cakupan final menunggu `TD-21`).
**Tabel Database Terlibat:** `complaints` (INSERT), `orders` (SELECT).
**Referensi Kebutuhan:** `PRD_S:FR-20`, `PRD_S:D-24`, `LP:FR-20`, `TD-21`.

---

#### **EP-SUP-003 — Daftar Antrean Keluhan Admin *(Gated `TD-21`, `TD-29`)***

| Atribut | Keterangan |
|---|---|
| Modul | Bantuan dan Pengaduan (`SUP`) |
| Aktor | Admin |
| Method | `GET` |
| Endpoint | `/api/v1/admin/complaints` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `admin` berizin `admin.complaints.read` (`TD-29`). **Manajer ditolak (`403`)**. |

**Deskripsi:** Menampilkan daftar keluhan pada `complaints` untuk diperiksa Admin (`AC-A07`).

**Request Headers:** `Authorization: Bearer <access_token>`

**Path Parameters:** Tidak ada.

**Query Parameters:** `status` (`OPEN`, `IN_PROGRESS`, `RESOLVED`, `CLOSED`, `REJECTED`), `from`, `to`, `page` (default `1`), `limit` (default `20`).

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": [
    {
      "complaintId": "1301",
      "orderId": "1001",
      "reporterId": "101",
      "category": "TARIF",
      "description": "Kendala terkait perhitungan jarak pada pesanan.",
      "status": "OPEN",
      "handledBy": null,
      "resolutionNote": null,
      "createdAt": "2026-12-04T06:00:00.000Z",
      "closedAt": null
    }
  ],
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 1,
    "totalPages": 1,
    "requestId": "req-sup-003"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden`.

**Validasi:** Validasi permission Admin sesuai `TD-29`.
**Hak Akses:** Hanya Admin berizin keluhan.
**Tabel Database Terlibat:** `complaints` (SELECT), `orders` (SELECT), `users` (SELECT).
**Referensi Kebutuhan:** `PRD_S:FR-20`, `PRD_S:AC-A07`, `LP:FR-20`, `TD-21`, `TD-29`.

---

#### **EP-SUP-004 — Tindak Lanjut & Pembaruan Status Keluhan Admin *(Gated `TD-21`, `TD-29`)***

| Atribut | Keterangan |
|---|---|
| Modul | Bantuan dan Pengaduan (`SUP`) |
| Aktor | Admin |
| Method | `PATCH` |
| Endpoint | `/api/v1/admin/complaints/{id}` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `admin` berizin `admin.complaints.manage` (`TD-29`). **Manajer ditolak (`403`)**. |

**Deskripsi:** Menyimpan tindak lanjut (`tindak_lanjut`) dan memperbarui `status_keluhan` (`IN_PROGRESS`, `RESOLVED`, `CLOSED`, `REJECTED`), mengisi `ditangani_oleh` dan `closed_at` bila selesai, serta mencatat perubahan ke `audit_logs`. Tidak mengubah nominal `orders` atau `payments` secara langsung (`TECHNICAL_PLAN.md` §8.2).

**Request Headers:** `Authorization: Bearer <access_token>`, `Content-Type: application/json`

**Path Parameters:** `id` (`string` integer) — ID keluhan.

**Request Body**
```json
{
  "status": "RESOLVED",
  "resolutionNote": "Admin telah memverifikasi detail rute pesanan dan memberikan penjelasan kepada pelapor."
}
```

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "complaintId": "1301",
    "status": "RESOLVED",
    "handledBy": "301",
    "resolutionNote": "Admin telah memverifikasi detail rute pesanan dan memberikan penjelasan kepada pelapor.",
    "closedAt": "2026-12-04T06:30:00.000Z",
    "updatedAt": "2026-12-04T06:30:00.000Z"
  },
  "meta": {
    "requestId": "req-sup-004"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `409 Conflict` (`INVALID_COMPLAINT_TRANSITION`), `422 Unprocessable Entity` (`RESOLUTION_NOTE_REQUIRED`).

**Validasi:** `resolutionNote` wajib saat `RESOLVED`/`CLOSED`/`REJECTED`; wajib menulis `audit_logs`.
**Hak Akses:** Hanya Admin berizin keluhan.
**Tabel Database Terlibat:** `complaints` (SELECT, UPDATE), `audit_logs` (INSERT).
**Referensi Kebutuhan:** `PRD_S:FR-20`, `PRD_S:AC-A07`, `PRD_S:AC-A09`, `LP:FR-20`, `LP:NFR-12`, `TD-21`, `TD-29`.

---

### Modul 16: Dashboard Admin (`ADM-DSH`)

#### **EP-ADM-001 — Ringkasan Dashboard Operasional Admin**

| Atribut | Keterangan |
|---|---|
| Modul | Dashboard Admin (`ADM-DSH`) |
| Aktor | Admin |
| Method | `GET` |
| Endpoint | `/api/v1/admin/dashboard` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `admin` berizin `admin.dashboard.read` (`TD-29`) |

**Deskripsi:** Menyediakan ringkasan metrik operasional real-time untuk Website Admin (`PRD_S:§6.3.A`): jumlah pelanggan, jumlah driver (per status verifikasi & ketersediaan), jumlah pesanan berjalan/selesai, dan ringkasan pembayaran berdasarkan data aktual MySQL (tanpa angka simulasi).

**Request Headers:** `Authorization: Bearer <access_token>`

**Path / Query Parameters:** `from`, `to` (opsional, ISO-8601 UTC).

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "totalCustomers": 120,
    "drivers": {
      "total": 45,
      "pendingVerification": 5,
      "approved": 38,
      "online": 14
    },
    "orders": {
      "active": 4,
      "completed": 310,
      "cancelled": 18,
      "noDriver": 7
    },
    "payments": {
      "cashPendingCount": 310,
      "cashPaidCount": 0
    },
    "openComplaints": 2
  },
  "meta": {
    "requestId": "req-adm-001"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden`.

**Validasi:** Query agregasi membaca data aktual tanpa data dummy/simulasi.
**Hak Akses:** Admin berizin operasional (`TD-29`).
**Tabel Database Terlibat:** `users` (SELECT), `drivers` (SELECT), `orders` (SELECT), `payments` (SELECT), `complaints` (SELECT).
**Referensi Kebutuhan:** `PRD_S:§6.3.A`, `PRD_S:FR-23`, `PRD_S:AC-A05`, `PRD_S:AC-A06`, `LP:FR-23`.

---

#### **EP-ADM-002 — Pemantauan Daftar Pesanan oleh Admin**

| Atribut | Keterangan |
|---|---|
| Modul | Dashboard Admin (`ADM-DSH`) |
| Aktor | Admin |
| Method | `GET` |
| Endpoint | `/api/v1/admin/orders` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `admin` berizin `admin.orders.read` (`TD-29`) |

**Deskripsi:** Memantau seluruh pesanan di sistem dengan filter status, layanan, dan periode waktu (`AC-A05`).

**Request Headers:** `Authorization: Bearer <access_token>`

**Path Parameters:** Tidak ada.

**Query Parameters:** `status`, `serviceCode` (`OJEK` | `MOBIL` | `FOOD` | `DELIVERY`), `from`, `to`, `page` (default `1`), `limit` (default `20`), `sortOrder` (`desc` | `asc`). Hasil dibatasi pada scope permission Admin; service code baru hanya muncul jika order/data terkait tersedia.

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": [
    {
      "orderId": "1001",
      "customerId": "101",
      "driverId": "201",
      "serviceCode": "OJEK",
      "status": "COMPLETED",
      "estimatedFare": 12000.00,
      "finalFare": null,
      "paymentStatus": "PENDING",
      "orderedAt": "2026-12-04T05:18:00.000Z",
      "completedAt": "2026-12-04T05:31:00.000Z"
    }
  ],
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 1,
    "totalPages": 1,
    "requestId": "req-adm-002"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden`, `422 Unprocessable Entity`.

**Validasi:** Parameter filter mengikuti allowlist status dan layanan MVP.
**Hak Akses:** Admin berizin monitoring order (`TD-29`).
**Tabel Database Terlibat:** `orders` (SELECT), `services` (SELECT), `payments` (SELECT).
**Referensi Kebutuhan:** `PRD_S:FR-23`, `PRD_S:AC-A05`, `LP:FR-22`, `LP:FR-23`.

---

#### **EP-ADM-003 — Pemantauan Daftar Pembayaran oleh Admin**

| Atribut | Keterangan |
|---|---|
| Modul | Dashboard Admin (`ADM-DSH`) |
| Aktor | Admin |
| Method | `GET` |
| Endpoint | `/api/v1/admin/payments` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `admin` berizin `admin.payments.read` (`TD-29`) |

**Deskripsi:** Memantau catatan pembayaran dan status pelunasannya (`AC-A06`). Bersifat baca-saja; tidak ada aksi *mark-paid* oleh Admin sebelum `TD-14` menetapkan aktor yang sah.

**Request Headers:** `Authorization: Bearer <access_token>`

**Path Parameters:** Tidak ada.

**Query Parameters:** `status` (`PENDING`, `UNPAID`, `PAID`, `CANCELLED`, `VOID`), `method` (`CASH`), `from`, `to`, `page`, `limit`.

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": [
    {
      "paymentId": "801",
      "orderId": "1001",
      "orderStatus": "COMPLETED",
      "paymentMethod": "CASH",
      "amount": 12000.00,
      "currency": "IDR",
      "paymentStatus": "PENDING",
      "paidAt": null,
      "createdAt": "2026-12-04T05:18:00.000Z"
    }
  ],
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 1,
    "totalPages": 1,
    "requestId": "req-adm-003"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden`.

**Validasi:** Hanya menampilkan transaksi pembayaran yang tercatat di `payments`.
**Hak Akses:** Admin berizin baca transaksi (`TD-29`).
**Tabel Database Terlibat:** `payments` (SELECT), `orders` (SELECT).
**Referensi Kebutuhan:** `PRD_S:FR-16`, `PRD_S:FR-23`, `PRD_S:AC-A06`, `PRD_S:AC-I03`, `TD-14`.

---

#### **EP-ADM-004 — Laporan Operasional Admin *(Gated `TD-29`)***

| Atribut | Keterangan |
|---|---|
| Modul | Dashboard Admin (`ADM-DSH`) |
| Aktor | Admin |
| Method | `GET` |
| Endpoint | `/api/v1/admin/reports/{type}` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `admin` berizin `admin.reports.read` (`TD-29`) |

**Deskripsi:** Mengembalikan rekap laporan operasional harian/periodik untuk Admin (mis. `orders`, `verifications`, `complaints`) sesuai cakupan `PRD_S:§6.3.E`. Komisi final tetap tidak ditampilkan sebelum `TD-15` disahkan.

**Request Headers:** `Authorization: Bearer <access_token>`

**Path Parameters:** `type` — `"orders"` | `"verifications"` | `"complaints"` | `"services"`.

**Query Parameters:** `from` (wajib ISO-8601 UTC), `to` (wajib ISO-8601 UTC).

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "reportType": "orders",
    "period": {
      "from": "2026-12-01T00:00:00.000Z",
      "to": "2026-12-04T23:59:59.999Z"
    },
    "metrics": {
      "totalOrders": 335,
      "completedOrders": 310,
      "cancelledOrders": 18,
      "noDriverOrders": 7
    }
  },
  "meta": {
    "requestId": "req-adm-004"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden`, `422 Unprocessable Entity` (`UNSUPPORTED_REPORT_TYPE`, `INVALID_DATE_RANGE`).

**Validasi:** `type` dalam allowlist; `from < to`.
**Hak Akses:** Admin berizin laporan operasional.
**Tabel Database Terlibat:** `orders`, `drivers`, `complaints`, `services` (SELECT agregat).
**Referensi Kebutuhan:** `PRD_S:§6.3.E`, `PRD_S:FR-23`, `LP:FR-23`, `TD-29`.

---

### Modul 17: Manajemen Data oleh Admin (`ADM-MGT`)

#### **EP-ADM-005 — Daftar & Filter Akun Pengguna**

| Atribut | Keterangan |
|---|---|
| Modul | Manajemen Data oleh Admin (`ADM-MGT`) |
| Aktor | Admin |
| Method | `GET` |
| Endpoint | `/api/v1/admin/users` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `admin` berizin `admin.users.read` (`TD-29`) |

**Deskripsi:** Menampilkan daftar pengguna (`customer`, `driver`) dengan filter peran, status akun, dan pencarian aman tanpa mengembalikan `password_hash`.

**Request Headers:** `Authorization: Bearer <access_token>`

**Path Parameters:** Tidak ada.

**Query Parameters:** `role` (`customer` | `driver`), `status` (`PENDING_OTP` | `ACTIVE` | `SUSPENDED` | `BLOCKED`), `search`, `page`, `limit`.

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": [
    {
      "userId": "101",
      "name": "Budi Santoso",
      "phone": "6281234567890",
      "email": "budi@example.com",
      "role": "customer",
      "accountStatus": "ACTIVE",
      "createdAt": "2026-12-04T04:00:00.000Z"
    }
  ],
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 1,
    "totalPages": 1,
    "requestId": "req-adm-005"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden`.

**Validasi:** Parameter query tervalidasi; jangan kembalikan `password_hash`.
**Hak Akses:** Admin berizin baca pengguna (`TD-29`).
**Tabel Database Terlibat:** `users` (SELECT).
**Referensi Kebutuhan:** `PRD_S:§6.3.B`, `PRD_S:AC-A02`, `LP:FR-21`.

---

#### **EP-ADM-006 — Ubah Status Akun Pengguna *(Gated `TD-29`)***

| Atribut | Keterangan |
|---|---|
| Modul | Manajemen Data oleh Admin (`ADM-MGT`) |
| Aktor | Admin |
| Method | `PATCH` |
| Endpoint | `/api/v1/admin/users/{id}` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `admin` berizin `admin.users.manage_status` (`TD-29`, `PRD_S:D-16`) |

**Deskripsi:** Mengubah `users.status_akun` (mis. `ACTIVE`, `SUSPENDED`, `BLOCKED`) pada akun Pelanggan atau Driver sesuai matriks kewenangan `PRD_S:D-16`. Jika disuspend/diblokir, seluruh sesi aktif pada `user_sessions` dicabut dan perubahan dicatat ke `audit_logs`. Admin tidak boleh memutasi `role` lewat endpoint ini.

**Request Headers:** `Authorization: Bearer <access_token>`, `Content-Type: application/json`

**Path Parameters:** `id` (`string` integer) — ID pengguna target.

**Request Body**
```json
{
  "accountStatus": "SUSPENDED",
  "reason": "Pelanggaran SOP operasional terverifikasi"
}
```

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "userId": "101",
    "accountStatus": "SUSPENDED",
    "updatedAt": "2026-12-04T07:00:00.000Z"
  },
  "meta": {
    "requestId": "req-adm-006"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `422 Unprocessable Entity` (`CANNOT_MODIFY_PRIVILEGED_ROLE`, `REASON_REQUIRED`).

**Validasi:** `accountStatus` hanya boleh `ACTIVE`, `SUSPENDED`, `BLOCKED`; `reason` wajib diisi; blokir perubahan terhadap akun `admin`/`manager` melalui endpoint operasional ini.
**Hak Akses:** Hanya Admin dengan izin eksplisit `D-16` (`AC-A11`).
**Tabel Database Terlibat:** `users` (SELECT, UPDATE `status_akun`), `user_sessions` (UPDATE `revoked_at` saat suspend/block), `audit_logs` (INSERT).
**Referensi Kebutuhan:** `PRD_S:§6.3.B`, `PRD_S:AC-A08`, `PRD_S:AC-A09`, `PRD_S:AC-A11`, `PRD_S:D-16`, `LP:FR-21`, `TD-29`.

---

#### **EP-ADM-007 — Daftar & Filter Profil Driver**

| Atribut | Keterangan |
|---|---|
| Modul | Manajemen Data oleh Admin (`ADM-MGT`) |
| Aktor | Admin |
| Method | `GET` |
| Endpoint | `/api/v1/admin/drivers` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `admin` berizin `admin.drivers.read` (`TD-29`) |

**Deskripsi:** Menampilkan daftar Driver beserta status verifikasi, status ketersediaan, dan ringkasan kendaraan terdaftar (`AC-A02`).

**Request Headers:** `Authorization: Bearer <access_token>`

**Path Parameters:** Tidak ada.

**Query Parameters:** `verificationStatus`, `availabilityStatus`, `page`, `limit`.

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": [
    {
      "driverId": "201",
      "userId": "102",
      "name": "Andi Pratama",
      "phone": "6281298765432",
      "verificationStatus": "APPROVED",
      "availabilityStatus": "ONLINE",
      "activeVehicleId": "301",
      "createdAt": "2026-12-04T04:15:00.000Z"
    }
  ],
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 1,
    "totalPages": 1,
    "requestId": "req-adm-007"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden`.

**Validasi:** Parameter filter allowlist; tidak membocorkan `nomor_dokumen_encrypted` pada daftar ringkas.
**Hak Akses:** Admin berizin baca Driver.
**Tabel Database Terlibat:** `drivers` (SELECT), `users` (SELECT).
**Referensi Kebutuhan:** `PRD_S:§6.3.B`, `PRD_S:AC-A02`, `LP:FR-21`.

---

#### **EP-ADM-008 — Daftar Antrean Verifikasi Dokumen Driver**

| Atribut | Keterangan |
|---|---|
| Modul | Manajemen Data oleh Admin (`ADM-MGT`) |
| Aktor | Admin |
| Method | `GET` |
| Endpoint | `/api/v1/admin/driver-verifications` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `admin` berizin `admin.driver_verification.read` (`TD-29`). **Manajer ditolak (`403`)**. |

**Deskripsi:** Menampilkan daftar pendaftaran Driver dan metadata dokumen (`KTP`, `SIM`, `STNK`) serta kendaraan yang menunggu pemeriksaan Admin (`AC-A03`).

**Request Headers:** `Authorization: Bearer <access_token>`

**Path Parameters:** Tidak ada.

**Query Parameters:** `status` (`PENDING`, `UNDER_REVIEW`, `APPROVED`, `REJECTED`), `page`, `limit`.

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": [
    {
      "driverId": "201",
      "name": "Andi Pratama",
      "verificationStatus": "UNDER_REVIEW",
      "documents": [
        {
          "documentId": "401",
          "documentType": "KTP",
          "documentVersion": 1,
          "verificationStatus": "PENDING",
          "mimeType": "image/jpeg",
          "createdAt": "2026-12-04T04:25:00.000Z"
        }
      ],
      "vehicles": [
        {
          "vehicleId": "301",
          "serviceCode": "OJEK",
          "brandModel": "Honda Vario 125",
          "plateNumber": "AA1234XY",
          "verificationStatus": "PENDING"
        }
      ]
    }
  ],
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 1,
    "totalPages": 1,
    "requestId": "req-adm-008"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden`.

**Validasi:** Abaikan dokumen berstatus `SUPERSEDED` pada daftar aktif; jangan mengirim URL publik file dokumen.
**Hak Akses:** Admin berizin verifikasi Driver.
**Tabel Database Terlibat:** `drivers` (SELECT), `users` (SELECT), `driver_documents` (SELECT), `vehicles` (SELECT), `services` (SELECT).
**Referensi Kebutuhan:** `PRD_S:FR-05`, `PRD_S:AC-A03`, `LP:FR-04`.

---

#### **EP-ADM-009 — Akses Berkas Dokumen Privat Driver *(Proposed `TD-27`)***

| Atribut | Keterangan |
|---|---|
| Modul | Manajemen Data oleh Admin (`ADM-MGT`) |
| Aktor | Admin |
| Method | `GET` |
| Endpoint | `/api/v1/admin/driver-verifications/{id}/documents/{docId}/file` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `admin` berizin `admin.driver_verification.read` (`TD-27`, `TD-29`). **Manajer ditolak (`403`)**. |

**Deskripsi:** Mengalirkan (*stream*) berkas dokumen dari *private storage* menggunakan `driver_documents.file_storage_key` atau menerbitkan *short-lived signed URL* untuk keperluan pemeriksaan oleh Admin. Setiap akses wajib dicatat ke `audit_logs` (`LP:NFR-12`, `TECHNICAL_PLAN.md` §8.2).

**Request Headers:** `Authorization: Bearer <access_token>`

**Path Parameters:**
- `id` (`string` integer) — ID Driver (`drivers.id`)
- `docId` (`string` integer) — ID Dokumen (`driver_documents.id`)

**Query Parameters:** Tidak ada.

**Request Body:** Tidak ada.

**Response Sukses (`200 OK` binary stream atau JSON signed URL sementara)**
```json
{
  "data": {
    "documentId": "401",
    "mimeType": "image/jpeg",
    "temporaryAccessUrl": "<short_lived_signed_url>",
    "expiresAt": "2026-12-04T06:05:00.000Z"
  },
  "meta": {
    "requestId": "req-adm-009"
  }
}
```
*(Catatan: apabila memakai stream langsung, `Content-Type` mengikuti `driver_documents.mime_type` dengan header `Cache-Control: no-store`).*

**Response Error:** `401 Unauthorized`, `403 Forbidden`, `404 Not Found` (`DOCUMENT_NOT_FOUND`).

**Validasi:** Pastikan `driver_documents.driver_id = id` dan `docId` valid; wajib catat `DOCUMENT_FILE_ACCESSED` ke `audit_logs`.
**Hak Akses:** Admin berizin verifikasi Driver.
**Tabel Database Terlibat:** `driver_documents` (SELECT), `audit_logs` (INSERT).
**Referensi Kebutuhan:** `PRD_S:FR-05`, `PRD_S:AC-A03`, `PRD_S:AC-A09`, `LP:FR-04`, `LP:NFR-06`, `LP:NFR-12`, `TD-27`.

---

#### **EP-ADM-010 — Keputusan Persetujuan / Penolakan Verifikasi Driver**

| Atribut | Keterangan |
|---|---|
| Modul | Manajemen Data oleh Admin (`ADM-MGT`) |
| Aktor | Admin |
| Method | `POST` |
| Endpoint | `/api/v1/admin/driver-verifications/{id}/decision` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `admin` berizin `admin.driver_verification.decide` (`TD-29`). **Manajer ditolak (`403`)**. |

**Deskripsi:** Menyimpan keputusan Admin (`APPROVED` atau `REJECTED`) atas pendaftaran Driver beserta status per dokumen dan kendaraan (`TD-36`). Jika `REJECTED`, alasan penolakan wajib diisi (`LP:FR-04`). Menulis jejak audit ke `audit_logs` dan mengirim notifikasi ke Driver via `notifications`.

**Request Headers:** `Authorization: Bearer <access_token>`, `Content-Type: application/json`

**Path Parameters:** `id` (`string` integer) — ID Driver (`drivers.id`).

**Request Body**
```json
{
  "decision": "REJECTED",
  "reason": "Foto SIM buram dan tidak terbaca.",
  "documentDecisions": [
    {
      "documentId": "401",
      "status": "APPROVED",
      "note": null
    },
    {
      "documentId": "402",
      "status": "REJECTED",
      "note": "Foto SIM buram."
    }
  ],
  "vehicleDecisions": [
    {
      "vehicleId": "301",
      "status": "APPROVED"
    }
  ]
}
```

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "driverId": "201",
    "verificationStatus": "REJECTED",
    "verificationNote": "Foto SIM buram dan tidak terbaca.",
    "verifiedBy": "301",
    "verifiedAt": "2026-12-04T06:10:00.000Z"
  },
  "meta": {
    "requestId": "req-adm-010"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `409 Conflict` (`VERIFICATION_CONFLICT`), `422 Unprocessable Entity` (`REJECTION_REASON_REQUIRED`).

**Validasi:** `decision` hanya `"APPROVED"` atau `"REJECTED"`; jika `"REJECTED"`, `reason` wajib tidak kosong; jalankan dalam transaksi DB dengan *row lock* untuk mencegah dua Admin memutus bersamaan; wajib tulis `audit_logs` dan `notifications`.
**Hak Akses:** Hanya Admin berizin `admin.driver_verification.decide`.
**Tabel Database Terlibat:** `drivers` (SELECT FOR UPDATE, UPDATE), `driver_documents` (UPDATE), `vehicles` (UPDATE), `audit_logs` (INSERT), `notifications` (INSERT).
**Referensi Kebutuhan:** `PRD_S:FR-05`, `PRD_S:AC-D03`, `PRD_S:AC-A04`, `PRD_S:AC-A09`, `LP:FR-04`, `LP:NFR-12`, `TD-36`.

---

#### **EP-ADM-011 — Ubah Status Layanan resmi *(Gated `TD-29`)***

| Atribut | Keterangan |
|---|---|
| Modul | Manajemen Data oleh Admin (`ADM-MGT`) |
| Aktor | Admin |
| Method | `PATCH` |
| Endpoint | `/api/v1/admin/services/{id}` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `admin` berizin `admin.services.manage` (`TD-29`, `PRD_S:D-16`) |

**Deskripsi:** Mengubah metadata layanan dalam katalog empat code resmi. Tarif, fase rilis dan aktivasi transaksi mengikuti permission/policy masing-masing; perubahan diaudit.

**Request Headers:** `Authorization: Bearer <access_token>`, `Content-Type: application/json`

**Path Parameters:** `id` (`string` integer) — ID layanan (`services.id`).

**Request Body**
```json
{
  "name": "Ojek",
  "isActive": true
}
```

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "serviceId": "1",
    "code": "OJEK",
    "name": "Ojek",
    "isActive": true,
    "updatedAt": "2026-12-04T07:05:00.000Z"
  },
  "meta": {
    "requestId": "req-adm-011"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `422 Unprocessable Entity`.

**Validasi:** serviceCode salah satu OJEK, MOBIL, FOOD, DELIVERY; field dibatasi permission dan policy layanan. Perubahan dicatat di audit_logs.
**Hak Akses:** Admin berizin master layanan (`TD-29`).
**Tabel Database Terlibat:** `services` (SELECT, UPDATE), `audit_logs` (INSERT).
**Referensi Kebutuhan:** `PRD_S:FR-21`, `PRD_S:AC-A08`, `PRD_S:AC-A09`, `PRD_S:AC-A10`, `LP:FR-21`, `TD-29`.

---

#### **EP-ADM-012 — Ubah Parameter Tarif Layanan *(Gated `TD-11`, `TD-29`)***

| Atribut | Keterangan |
|---|---|
| Modul | Manajemen Data oleh Admin (`ADM-MGT`) |
| Aktor | Admin |
| Method | `PATCH` |
| Endpoint | `/api/v1/admin/pricing/{id}` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | Hanya `admin` berizin `admin.pricing.manage` (`TD-29`, `PRD_S:D-16`). **Nonaktif sampai `TD-11` disahkan**. |

**Deskripsi:** Mengubah parameter tarif yang telah ditetapkan pada tabel `services`. Komponen Ojek/Mobil mengikuti keputusan lama; tarif Makanan/Kirim TBD dan tidak boleh dihitung sebelum ditetapkan. Perubahan tidak memengaruhi pesanan yang sudah dibuat (karena `orders` menyimpan snapshot tarif) dan wajib dicatat ke `audit_logs`.

**Request Headers:** `Authorization: Bearer <access_token>`, `Content-Type: application/json`

**Path Parameters:** `id` (`string` integer) — ID layanan (`services.id`).

**Request Body**
```json
{
  "baseFare": 5000.00,
  "perKmFare": 2500.00,
  "perMinuteFare": 0.00,
  "minimumFare": 8000.00
}
```
*(Angka di atas hanya contoh format; angka produksi dan komponen aktif menunggu keputusan `TD-11` / `PRD_S:D-25`).*

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "serviceId": "1",
    "code": "OJEK",
    "baseFare": 5000.00,
    "perKmFare": 2500.00,
    "perMinuteFare": 0.00,
    "minimumFare": 8000.00,
    "updatedAt": "2026-12-04T07:10:00.000Z"
  },
  "meta": {
    "requestId": "req-adm-012"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden` (`PRICING_MANAGEMENT_GATED_TD_11`), `404 Not Found`, `422 Unprocessable Entity` (`NEGATIVE_FARE_NOT_ALLOWED`).

**Validasi:** Semua komponen tarif `>= 0`; wajib menulis `audit_logs`. Tidak ada endpoint promo maupun komisi aktif di MVP (`PRD_S:FR-21`).
**Hak Akses:** Admin berizin tarif setelah `TD-11` & `TD-29` disetujui.
**Tabel Database Terlibat:** `services` (SELECT, UPDATE), `audit_logs` (INSERT).
**Referensi Kebutuhan:** `PRD_S:FR-21`, `PRD_S:AC-A08`, `PRD_S:AC-A09`, `PRD_S:AC-A10`, `PRD_S:D-25`, `LP:FR-21`, `TD-11`, `TD-29`.

---

#### **EP-ADM-013 — Antrean Tinjauan Aktivitas Mencurigakan *(Nonaktif / `TBD` `TD-32`)***

| Atribut | Keterangan |
|---|---|
| Modul | Manajemen Data oleh Admin (`ADM-MGT`) |
| Aktor | Admin *(khusus izin peninjau bila disetujui)* |
| Method | `GET` |
| Endpoint | `/api/v1/admin/activity-flags` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | **Nonaktif / `TBD` sampai `PRD_S:D-21` (`TD-32`) disetujui** |

**Deskripsi:** Endpoint usulan untuk meninjau indikasi aktivitas mencurigakan (`LP:FR-22`). Sesuai **`PRD_S` §8** dan **`TECHNICAL_PLAN.md` §8.2 & `TD-32`**, fitur ini **nonaktif** dan tabel penyimpanannya (`activity_flags`) belum dimasukkan ke skema inti `DATABASE.md` sebelum katalog sinyal, aktor peninjau, dan mekanisme banding `PRD_S:D-21` ditetapkan.

**Request Headers:** `Authorization: Bearer <access_token>`

**Path / Query Parameters:** `page`, `limit` *(placeholder)*.

**Request Body:** Tidak ada.

**Response Sukses *(Placeholder — belum aktif sebelum `TD-32`)*:** Tidak tersedia sebelum skema dan aturan disahkan.

**Response Error (Status Saat Ini — `501 Not Implemented` / `403 Forbidden`)**
```json
{
  "error": {
    "code": "FEATURE_NOT_ENABLED_TBD",
    "message": "Fitur pemantauan aktivitas mencurigakan belum diaktifkan sebelum keputusan ruang lingkup disahkan."
  },
  "requestId": "req-adm-013"
}
```

**Validasi:** Diblokir sampai `TD-32` (`PRD_S:D-21`) diputuskan dan skema `DATABASE.md` direvisi bila diperlukan.
**Hak Akses:** Nonaktif.
**Tabel Database Terlibat:** *Belum ada di `DATABASE.md` (`activity_flags` ditandai `TBD` pada `DATABASE.md` §F.3 & §P)*.
**Referensi Kebutuhan:** `PRD_S:FR-22`, `PRD_S:D-21`, `LP:FR-22`, `TD-32`.

---

### Modul 18: Dashboard Manajer (`MGR-DSH`)

#### **EP-MGR-001 — Dashboard Ringkasan KPI Manajer *(Read-Only Default; Gated `TD-15`, `TD-23`)***

| Atribut | Keterangan |
|---|---|
| Modul | Dashboard Manajer (`MGR-DSH`) |
| Aktor | Manajer |
| Method | `GET` |
| Endpoint | `/api/v1/manager/dashboard` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | **Hanya `manager`** dengan permission baca yang sesuai; tidak ada mutasi. Admin ditolak (`403`) agar terpisah dari Website Manajer (`TD-10`). |

**Deskripsi:** Mengembalikan ringkasan KPI Website Manajer (`PRD_S:§6.4.A`): jumlah transaksi, total nilai transaksi bruto bila definisi `TD-23` disetujui, aktivitas Driver, distribusi empat layanan resmi bila data tersedia, serta pendapatan bersih/komisi hanya setelah `TD-15` disetujui. Sebelum `TD-15`, nilai komisi dan pendapatan bersih wajib `null`, tanpa angka simulasi (`PRD_S:§3.2`, `§6.4`).

**Request Headers:** `Authorization: Bearer <access_token>`

**Path Parameters:** Tidak ada.

**Query Parameters:** `from` (ISO-8601 UTC), `to` (ISO-8601 UTC).

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "period": {
      "from": "2026-12-01T00:00:00.000Z",
      "to": "2026-12-04T23:59:59.999Z",
      "dataSource": "mysql_operational_tables"
    },
    "transactions": {
      "completedOrdersCount": 310,
      "cancelledOrdersCount": 18,
      "noDriverOrdersCount": 7,
      "grossTransactionValue": 4650000.00,
      "currency": "IDR"
    },
    "financials": {
      "totalCompanyCommission": null,
      "totalDriverNetEarnings": null,
      "commissionRuleStatus": "PENDING_APPROVAL_TD_15"
    },
    "serviceBreakdown": [
      {
        "serviceCode": "OJEK",
        "completedOrdersCount": 240
      },
      {
        "serviceCode": "MOBIL",
        "completedOrdersCount": 70
      }
    ],
    "driverActivity": {
      "approvedDriversCount": 38,
      "activeDriversInPeriod": 29
    }
  },
  "meta": {
    "requestId": "req-mgr-001"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden`, `422 Unprocessable Entity` (`INVALID_DATE_RANGE`).

**Validasi:** Hanya mengembalikan KPI yang memiliki definisi & sumber data jelas (`AC-M06`); tanpa angka rekaan/simulasi.
**Hak Akses:** Hanya `manager` (read-only).
**Tabel Database Terlibat:** `orders` (SELECT), `payments` (SELECT), `driver_earnings` (SELECT), `services` (SELECT), `drivers` (SELECT).
**Referensi Kebutuhan:** `PRD_S:§6.4.A`, `PRD_S:FR-23`, `PRD_S:AC-M02`, `PRD_S:AC-M03`, `PRD_S:AC-M04`, `PRD_S:AC-M06`, `PRD_S:AC-M07`, `TD-15`, `TD-23`.

---

### Modul 19: Laporan Manajemen (`MGR-RPT`)

#### **EP-MGR-002 — Laporan Analisis Terperinci Manajer *(Read-Only Default; Gated `TD-15`, `TD-23`)***

| Atribut | Keterangan |
|---|---|
| Modul | Laporan Manajemen (`MGR-RPT`) |
| Aktor | Manajer |
| Method | `GET` |
| Endpoint | `/api/v1/manager/reports/{type}` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | **Hanya `manager`** dengan permission laporan yang sesuai; tidak ada mutasi data operasional. |

**Deskripsi:** Menampilkan rincian laporan teragregasi berdasarkan periode (`AC-M04`, `AC-M05`) untuk analisis tren transaksi, pendapatan, komisi (setelah `TD-15`), dan kinerja empat layanan resmi tanpa mengekspos PII mentah Pelanggan/Driver (`KTP`, `SIM`, koordinat individu).

**Request Headers:** `Authorization: Bearer <access_token>`

**Path Parameters:** `type` — `"transactions"` | `"revenue"` | `"commission"` | `"services"` | `"driver-performance"`.

**Query Parameters:** `from` (wajib ISO-8601 UTC), `to` (wajib ISO-8601 UTC), `groupBy` (`"day"` | `"week"` | `"month"`), `serviceCode` (`"OJEK"` | `"MOBIL"` | `"FOOD"` | `"DELIVERY"`, opsional), `page`, `limit`.

**Request Body:** Tidak ada.

**Response Sukses (`200 OK`)**
```json
{
  "data": {
    "reportType": "transactions",
    "period": {
      "from": "2026-12-01T00:00:00.000Z",
      "to": "2026-12-04T23:59:59.999Z",
      "groupBy": "day",
      "dataSource": "orders,payments,services"
    },
    "rows": [
      {
        "bucketDate": "2026-12-04",
        "serviceCode": "OJEK",
        "completedOrdersCount": 65,
        "cancelledOrdersCount": 4,
        "grossTransactionValue": 910000.00,
        "companyCommission": null,
        "driverNetEarnings": null
      }
    ]
  },
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 1,
    "totalPages": 1,
    "requestId": "req-mgr-002"
  }
}
```

**Response Error:** `401 Unauthorized`, `403 Forbidden`, `422 Unprocessable Entity` (`UNSUPPORTED_REPORT_TYPE`, `COMMISSION_REPORT_GATED_TD_15`).

**Validasi:** `type` dalam allowlist; `from < to`; untuk `type = "commission"`, kembalikan `null` atau penolakan terklasifikasi sebelum `TD-15` disetujui; tidak menampilkan dokumen identitas atau koordinat GPS mentah.
**Hak Akses:** Hanya `manager` (read-only).
**Tabel Database Terlibat:** `orders`, `payments`, `driver_earnings`, `services`, `drivers` (SELECT agregat).
**Referensi Kebutuhan:** `PRD_S:§6.4.B`, `PRD_S:§6.4.C`, `PRD_S:FR-18`, `PRD_S:FR-23`, `PRD_S:AC-M03`–`AC-M07`, `LP:FR-23`, `TD-15`, `TD-23`.

---

#### **EP-MGR-003 — Ekspor CSV Laporan Manajer *(Rancangan; belum aktif; gated data dan permission)***

| Atribut | Keterangan |
|---|---|
| Modul | Laporan Manajemen (`MGR-RPT`) |
| Aktor | Manajer *(hanya bila sumber/data tersedia dan permission ekspor mengizinkan sesuai kebijakan Phase 6F-A)* |
| Method | `GET` |
| Endpoint | `/api/v1/manager/reports/{type}/export` |
| Authentication | Diperlukan (Bearer JWT) |
| Authorization | **Default-deny** sampai autentikasi, permission granular, data, dan gate terkait tersedia/terpenuhi (`TD-09`, `TD-10`, `TD-23`, `TD-26`, `TD-29`; gate finansial sesuai tipe). |

**Deskripsi:** Rancangan mengunduh salinan data laporan dalam CSV sesuai `MANAGER_CSV_EXPORT_POLICY.md`. Endpoint ini belum diimplementasikan/aktif. Jika kelak dibuat, permintaan ditolak bila autentikasi, permission, sumber/data, definisi, atau gate terkait tidak terpenuhi. Ekspor tidak boleh mengubah record operasional.

**Request Headers:** `Authorization: Bearer <access_token>`

**Path Parameters:** `type` — `"transactions"` | `"revenue"` | `"commission"` | `"services"` | `"driver-performance"`.

**Query Parameters:** `from`, `to`, `format` (`"csv"`).

**Request Body:** Tidak ada.

**Response Sukses *(rancangan placeholder; belum aktif)*:** Mengembalikan stream `text/csv` hanya untuk data terotorisasi dan tervalidasi. Audit event ekspor serta bentuk pencatatannya harus ditetapkan sebelum implementasi.

**Response Error (Status Saat Ini — `403 Forbidden`)**
```json
{
  "error": {
    "code": "REPORT_EXPORT_NOT_AUTHORIZED",
    "message": "Fitur ekspor laporan manajemen belum diaktifkan."
  },
  "requestId": "req-mgr-003"
}
```

**Validasi:** Default-deny bila izin atau prasyarat data/gate tidak terpenuhi. Cegah formula injection dan tangani delimiter, quote, baris baru, serta karakter khusus. Minimisasi PII. Kebijakan audit ekspor masih perlu ditetapkan.
**Hak Akses:** Belum aktif. Jika diimplementasikan, hanya untuk permission ekspor eksplisit sesuai kebijakan Manager dan tanpa hak mutasi.
**Tabel Database Terlibat:** `orders`, `payments`, `driver_earnings`, `services` (SELECT), `audit_logs` (INSERT saat unduh diaktifkan).
**Referensi Kebutuhan:** `PRD_S:§6.4.C`, `PRD_S:§6.4.D`, `PRD_S:AC-M08`, `PRD_S:D-15`, `TD-10`, `TD-23`, `TD-29`.


---

## H. Alur Bisnis API

### 1. Registrasi dan Login

1. **Pelanggan & Driver:**
   - Klien memanggil `EP-AUTH-001` (`POST /auth/registrations`) dengan `role` `"customer"` atau `"driver"`. Backend menyimpan `users` (`status_akun = 'PENDING_OTP'`) dan membuat `otp_challenges`.
   - Klien memanggil `EP-AUTH-002` (`POST /auth/otp/verify`) (atau `EP-AUTH-003` bila resend). Jika valid, `users.status_akun` menjadi `'ACTIVE'`.
   - Khusus Driver: melanjutkan ke `EP-DRV-001` (`POST /drivers/registrations`), `EP-VEH-001` (`POST /drivers/me/vehicles`), dan `EP-DRV-004` (`POST /drivers/me/documents`), lalu memantau status lewat `EP-DRV-005` (`GET /drivers/me/verification`).
2. **Login & Sesi:**
   - Keempat aplikasi masuk melalui `EP-AUTH-004` (`POST /auth/sessions`) dengan validasi `clientType` ↔ `role`.
   - Pembaruan token memakai `EP-AUTH-005` (`Proposed TD-09`), pemulihan sandi memakai `EP-AUTH-006` + `EP-AUTH-002` + `EP-AUTH-007`, dan keluar memakai `EP-AUTH-008`.

### 2. Pemesanan Perjalanan

1. Pelanggan membaca kode resmi dan ketersediaan server melalui `EP-PRC-001`. Kode resmi tidak menjamin layanan siap menerima order.
2. Ojek/Mobil memakai quote koordinat `EP-PRC-002`; FOOD/DELIVERY memakai kontrak khusus Bagian P hanya setelah quote/policy disahkan. Klien tidak menghitung total.
3. Ojek/Mobil mempertahankan Tunai dan `EP-ORD-001`. FOOD/DELIVERY memakai create-order service-specific dan hanya berjalan setelah pricing, payment, state serta release gate terkait disahkan.

### 3. Pencarian Driver

1. Backend menyaring kandidat Driver (`status_verifikasi = 'APPROVED'`, `status_ketersediaan = 'ONLINE'`, kendaraan layak sesuai layanan `TD-36`, lokasi fresh `TD-37`) dan membuat `order_offers` (`PENDING`).
2. Aplikasi Driver mengambil tawaran aktif via `EP-MTC-001` (`GET /drivers/me/offers`) dan notifikasi (`EP-NTF-001`).
3. Driver merespons melalui `EP-MTC-002` (`POST /orders/{id}/accept`) secara atomik atau `EP-MTC-003` (`POST /orders/{id}/reject`). Jika ditolak/timeout, backend menawarkan ke kandidat berikutnya; jika habis, backend menetapkan status `NO_DRIVER`.
4. Aplikasi Pelanggan membaca detail Driver & kendaraan via `EP-HST-002` (`GET /orders/{id}`).

### 4. Perjalanan

1. Driver mengirim koordinat GPS berkala via `EP-LOC-001` (`PUT /drivers/me/location`).
2. Driver memperbarui status perjalanan secara bertahap via `EP-TRP-001` (`POST /orders/{id}/events`) dengan `event`: `START_PICKUP` → (`DRIVER_ARRIVED` opsional `TBD D-23`) → `START_TRIP` → `COMPLETE_TRIP` dan `version` lock.
3. Pelanggan memantau posisi dan status melalui `EP-LOC-002` (`GET /orders/{id}/tracking`) dan `EP-HST-002` (`GET /orders/{id}`).
4. Jika terjadi pembatalan sebelum selesai, Pelanggan/Driver memanggil `EP-CNC-001` (`POST /orders/{id}/cancellations`) sesuai aturan `TD-13`.

```mermaid
sequenceDiagram
  actor P as Pelanggan
  participant CP as App Pelanggan
  participant API as Backend REST API
  participant DB as MySQL
  participant AD as App Driver
  actor D as Driver

  P->>CP: Pilih layanan tersedia serta lokasi/konteks pesanan
  CP->>API: POST /api/v1/pricing/estimates
  API->>DB: SELECT services
  API-->>CP: estimateRef dan Perkiraan biaya
  P->>CP: Konfirmasi pesanan Tunai
  CP->>API: POST /api/v1/orders (Idempotency-Key)
  API->>DB: Transaksi buat orders + payments (SEARCHING)
  API->>DB: INSERT order_offers (PENDING)
  AD->>API: GET /api/v1/drivers/me/offers
  API-->>AD: Daftar tawaran aktif
  D->>AD: Terima pesanan
  AD->>API: POST /api/v1/orders/{id}/accept
  API->>DB: Klaim atomik ACCEPTED + update ON_TRIP
  API-->>AD: Berhasil diterima
  CP->>API: GET /api/v1/orders/{id}
  API-->>CP: Status ACCEPTED + info Driver dan kendaraan
  loop Selama perjalanan aktif
    AD->>API: PUT /api/v1/drivers/me/location
    API->>DB: UPDATE drivers + INSERT driver_locations
    AD->>API: POST /api/v1/orders/{id}/events
    API->>DB: UPDATE orders + INSERT order_status_history
    CP->>API: GET /api/v1/orders/{id}/tracking
    API-->>CP: Koordinat, heading, status terkini
  end
  D->>AD: Selesaikan perjalanan
  AD->>API: POST /api/v1/orders/{id}/events (COMPLETE_TRIP)
  API->>DB: UPDATE orders COMPLETED (payments tetap PENDING)
  API-->>CP: Layar Selesai + status pembayaran Tunai terpisah
```

### 5. Pembayaran Tunai (`TD-14`)

- Saat pesanan dibuat melalui `EP-ORD-001`, baris `payments` dibuat dengan `metode_pembayaran = 'CASH'` dan `status_pembayaran = 'PENDING'`.
- Ketika Driver mengirim `COMPLETE_TRIP` pada `EP-TRP-001`, `orders.status_pesanan` menjadi `COMPLETED`, **namun `payments.status_pembayaran` tidak otomatis berubah menjadi `PAID`** (`PRD_S:§7.6`, `AC-I03`).
- Status pembayaran dibaca melalui `EP-PAY-001` (`GET /orders/{id}/payment`).
- Endpoint `EP-PAY-002` (`POST /orders/{id}/payment/cash-confirm`) masih **GATED (`501`)** sampai detail aktor/bukti konfirmasi `TD-14` ditetapkan. QRIS/E-Wallet eksternal pascalayanan adalah requirement final; payment attempt/webhook belum terimplementasi dan tetap GATED/PROPOSED sesuai addendum Tahap 2B.

### 6. Komisi dan Pendapatan Driver (`TD-15`)

- Formula persentase/nominal komisi, pembulatan, waktu pengakuan pendapatan, dan perlakuan pada pembatalan **tidak boleh dikarang** dan tetap **`TBD` (`TD-15` / `PRD_S:D-17`)**.
- Selama `TD-15` belum disahkan, `EP-ERN-001` (`GET /drivers/me/earnings`) serta laporan keuangan Admin/Manajer mengembalikan `commissionAmount: null`, `netEarnings: null`, dan `earningStatus: "PENDING_RULE"`.

### 7. Operasional Admin

- Admin masuk lewat `EP-AUTH-004` (`ADMIN_WEB`), memantau empat layanan dengan endpoint operasional yang tersedia, menjalankan fungsi lama sesuai permission, dan mengelola Promo melalui `EP-ADM-PRO-*` hanya setelah rule/permission disahkan. Operasi merchant/menu tetap TBD. Aksi sensitif diaudit.

### 8. Analisis dan Pelaporan Manajer

- Manajer masuk lewat `EP-AUTH-004` (`MANAGER_WEB`) dan hanya mengakses `EP-MGR-001` (`GET /manager/dashboard`) dan `EP-MGR-002` (`GET /manager/reports/{type}`) secara **read-only**.
- Manajer tidak memiliki akses ke endpoint operasional Admin (`/admin/*`) dan tidak dapat mengubah tarif/komisi/status akun. `EP-MGR-003` belum aktif; rancangan ekspor hanya dapat digunakan setelah sumber/data, permission, autentikasi, dan gate terkait terpenuhi sesuai kebijakan Phase 6F-A.

---

## I. Validasi dan Error Handling

1. **Validasi Request & Tipe Data:** Seluruh header, path parameter (`id` integer positif), query parameter, dan JSON body divalidasi oleh middleware *schema validation* sebelum masuk ke lapisan *service*. Field yang tidak dikenal atau mutasi terlarang (`role`, `status_akun` pada profil, nominal harga dari klien) ditolak dengan `400` atau `422`.
2. **Validasi Autentikasi (`401`):** Token hilang, tanda tangan JWT tidak valid, token kedaluwarsa (`TOKEN_EXPIRED`), atau sesi sudah dicabut (`SESSION_REVOKED`) mengembalikan `401 Unauthorized`.
3. **Validasi Otorisasi (`403`):** Pelanggaran `role`, permission Admin/Manajer (`TD-29`), kepemilikan resource (`customer_id`/`driver_id`), atau Driver belum `APPROVED` mencoba `ONLINE`/ambil order mengembalikan `403 Forbidden`.
4. **Validasi Status Pemesanan (`409` / `422`):** Transisi state machine pada `EP-TRP-001`, klaim `EP-MTC-002`, atau pembatalan `EP-CNC-001` memeriksa status terkini dan `orders.version`. Jika status sudah berubah oleh proses lain, backend mengembalikan `409 Conflict` (`INVALID_STATE_TRANSITION`, `ORDER_ALREADY_CLAIMED`, `VERSION_CONFLICT`).
5. **Penanganan Data Tidak Ditemukan (`404`):** Resource yang tidak ditemukan atau tidak boleh diungkap keberadaannya mengembalikan `404 Not Found` (`ORDER_NOT_FOUND`, `DOCUMENT_NOT_FOUND`, dll.) tanpa membocorkan detail internal.
6. **Penanganan Konflik Transaksi & Kegagalan Database:** Operasi kritis (`EP-ORD-001`, `EP-MTC-002`, `EP-ADM-010`) dibungkus dalam transaksi MySQL (`BEGIN`…`COMMIT` / `ROLLBACK`). Kegagalan koneksi/query DB dipetakan menjadi `500 Internal Server Error` (`INTERNAL_SERVER_ERROR`) dengan pesan generik Bahasa Indonesia sambil mencatat detail error ke log server terstruktur berdasarkan `requestId`.
7. **Penanganan Request Berulang (Idempotensi):** `EP-ORD-001` mewajibkan header `Idempotency-Key` yang dijaga oleh `UNIQUE(customer_id, idempotency_key)` pada tabel `orders`. Pengiriman ulang dengan key dan payload identik mengembalikan order yang sama (`200 OK`); key sama dengan payload berbeda ditolak `409 Conflict` (`IDEMPOTENCY_PAYLOAD_MISMATCH`).
8. **Kegagalan Layanan Eksternal (`503`):** Bila adapter peta (`EP-PRC-002`) atau adapter OTP (`EP-AUTH-001`, `EP-AUTH-003`) gagal sementara, API mengembalikan `503 Service Unavailable` dan dilarang mengarang harga, ETA, atau status `NO_DRIVER`.

---

## J. Keamanan API

Seluruh kontrol merujuk **`TECHNICAL_PLAN.md` §15** dan **`DATABASE.md` §L**:

1. **Password Hashing:** Policy konseptual Owner memilih **Argon2id** untuk `users.password_hash`; password tidak pernah dikirim balik atau dicatat di log. Parameter dan implementasi produksi tetap TBD dan tidak ada penyimpanan kredensial yang diaktifkan.
2. **Token Authentication (technical proposal, belum disetujui):** Sketsa sebelumnya mengusulkan access JWT dan refresh token; format, lifetime, rotasi, penyimpanan, serta mekanisme pencabutan tetap OPEN/TBD (`TD-09`). Batas sesi konseptual (idle 30 menit, maksimum 7 hari) tidak menentukan lifetime token. Jika kelak disetujui, secret penandatangan tidak boleh berada di kode klien.
3. **Role-Based Access Control (RBAC):** *Default-deny* pada seluruh route non-publik, memeriksa `role`, `permission` granular (`TD-29`), serta *ownership/assignment* pada setiap endpoint (`AC-I04`).
4. **Input Validation & SQL Injection Prevention:** Validasi skema ketat pada seluruh input + kewajiban *parameterized queries* / *prepared statements* pada akses MySQL (termasuk validasi *allowlist* kolom `sortBy`).
5. **Rate Limiting:** Diterapkan ketat per IP dan/atau identitas pada endpoint berisiko tinggi: `EP-AUTH-001`..`006` (registrasi, OTP, login, reset), `EP-PRC-002` (estimasi peta), dan `EP-ORD-001` (pembuatan pesanan).
6. **CORS & Transport Security (HTTPS):** Seluruh komunikasi produksi wajib **HTTPS/TLS** (`LP:NFR-04`). CORS pada Express hanya mengizinkan origin resmi `FrontEnd/Admin` dan `FrontEnd/Manager` (bukan wildcard `*` di produksi).
7. **Perlindungan Data Pribadi (`LP:NFR-06`, UU No. 27 Tahun 2022 PDP):**
   - Nomor KTP/SIM/STNK dienkripsi `AES-256-GCM` di DB dan tidak dikembalikan mentah di API list/detail umum.
   - Berkas dokumen Driver hanya diakses lewat `EP-ADM-009` dengan izin verifikasi + audit log (`TD-27`), bukan folder statis publik.
   - Minimisasi payload per aktor (`AC-I05`): Driver tidak menerima email/data pribadi Pelanggan yang tidak diperlukan; Manajer tidak menerima PII mentah maupun koordinat GPS individu.
8. **Logging Tanpa Kebocoran Informasi Sensitif:** Log terstruktur mencatat `timestamp`, `requestId`, `method`, `path`, `statusCode`, `durationMs`, `actorRole`, dan `errorCode`, serta **dilarang keras** mencatat `password`, kode OTP, `Authorization` header, refresh token, nomor KTP/SIM/STNK, atau payload berkas dokumen.

---

## K. Integrasi Eksternal

| Integrasi | Endpoint Terkait | Status di MVP | Keterangan & Ketergantungan |
|---|---|---|---|
| **Layanan Peta, Rute, Geocoding, ETA** | `EP-PRC-002` (`POST /pricing/estimates`), `EP-LOC-002` | **Aktif Wajib di MVP *(Provider `TBD`)*** | Dipanggil dari backend melalui adapter (`MapProvider`) agar API key tidak bocor ke klien. Provider final (`Google Maps Platform` pada Laporan vs alternatif) menunggu **`TD-07` (`PRD_S:D-03`, `DP:D-05`)**. |
| **Layanan Pengiriman OTP** | Rancangan `EP-AUTH-*`; belum aktif | **Kebutuhan produk; integrasi GATED** | Kanal konseptual SMS/WhatsApp/email telah disetujui Revision 9. Provider, kanal operasional, biaya/kontrak, credentials, consent/legal, dan konfigurasi produksi masih TBD; adapter bukan provider aktif. |
| **Layanan Notifikasi Push / SMS** | `EP-NTF-001`, pemicu `EP-MTC-001`, `EP-TRP-001`, `EP-ADM-010` | **Sebagian Aktif *(In-App siap; Push/SMS `TBD`)*** | Penyimpanan `notifications` in-app disiapkan; integrasi push eksternal (mis. FCM) dan pemetaan kanal per peristiwa menunggu **`TD-18` (`PRD_S:D-19`)**. |
| **Payment Gateway (provider TBD / QRIS / E-Wallet eksternal)** | Tidak ada endpoint digital attempt/webhook yang terimplementasi pada audit lokal | Product requirement **CONFIRMED**; API integration **GATED/PROPOSED** | Pembayaran digital pascalayanan, timeout 5 menit, retry dan fallback Tunai final. Provider, webhook, max retry dan idempotensi terbuka; catatan TD-34 lama tetap konflik dan status TD tidak diubah. |

---

## L. Traceability Matrix

> **Catatan Audit:**
> - Kolom **FR PRD** menggunakan ID literal dari baseline `PRD_SistemTransportasiOnline.md` (`PRD_S:FR-01`…`FR-24`) dan menandai apabila ada kebutuhan turunan atau catatan khusus (mis. `LP:FR-05` tidak bernomor FR di `PRD_S`, `PRD1:FR-010` untuk Bantuan, dan konflik `PRD_S:FR-20` vs `AC-P11`).
> - Seluruh endpoint yang belum memiliki Acceptance Criteria langsung di `PRD_S` (mis. fitur administratif/pendukung tertentu) ditandai secara jujur sebagai **`TBD`** atau turunan sesuai audit `TECHNICAL_PLAN.md` §8.3.

| ID Endpoint | Modul | FR PRD (`PRD_S:` / Sumber) | Acceptance Criteria (`PRD_S`) | Tabel Database (`DATABASE.md`) | Aktor |
|---|---|---|---|---|---|
| `EP-AUTH-001` | `AUTH` | `PRD_S:FR-01`, `FR-02`, `FR-03` | `AC-P01`, `AC-D01`, `AC-P02` | `users`, `otp_challenges` | Pelanggan, Driver |
| `EP-AUTH-002` | `AUTH` | `PRD_S:FR-03` | `AC-P02` | `otp_challenges`, `users`, `user_sessions` | Pelanggan, Driver |
| `EP-AUTH-003` | `AUTH` | `PRD_S:FR-03` | `AC-P02` | `otp_challenges` | Pelanggan, Driver |
| `EP-AUTH-004` | `AUTH` | *(Tidak bernomor FR di `PRD_S`; `LP:FR-05`)* | `AC-P01` *(turunan)*, `AC-D11` *(turunan)*, `AC-A01`, `AC-M01` | `users`, `user_sessions`, `audit_logs` | Pelanggan, Driver, Admin, Manajer |
| `EP-AUTH-005` | `AUTH` | (Turunan sesi `PRD_S:D-08`; `LP:FR-05`) | Proposed; implementasi gated oleh TD-09/16/17 | `user_sessions`, `users` | Pelanggan, Driver, Admin, Manager |
| `EP-AUTH-006` | `AUTH` | *(Tidak bernomor FR di `PRD_S`; `LP:FR-05` Alt #3)* | `TBD` *(tidak ada AC khusus reset di `PRD_S`)* | `users`, `otp_challenges` | Pelanggan, Driver |
| `EP-AUTH-007` | `AUTH` | *(Tidak bernomor FR di `PRD_S`; `LP:FR-05` Alt #3)* | `TBD` *(tidak ada AC khusus reset di `PRD_S`)* | `otp_challenges`, `users`, `user_sessions` | Pelanggan, Driver |
| `EP-AUTH-008` | `AUTH` | *(Turunan `PRD_S:§6.1.A`, `§6.2.A`; `LP:FR-05`)* | `TBD` *(turunan manajemen sesi)* | `user_sessions` | Pelanggan, Driver, Admin, Manajer |
| `EP-CUST-001` | `CUST` | `PRD_S:FR-01`, `§6.1.E` | `AC-P01` *(turunan profil)* | `users` | Pelanggan |
| `EP-CUST-002` | `CUST` | `PRD_S:§6.1.E`, `D-11` | `TBD` *(menunggu `PRD_S:D-11`)* | `users` | Pelanggan |
| `EP-DRV-001` | `DRV` | `PRD_S:FR-02` | `AC-D01` | `drivers`, `users` | Driver |
| `EP-DRV-002` | `DRV` | `PRD_S:FR-02`, `§6.2.C` | `AC-D01`, `AC-D03` | `drivers`, `users` | Driver |
| `EP-DRV-003` | `DRV` | `PRD_S:§6.2.C` | `AC-D04` | `drivers`, `vehicles`, `orders` | Driver |
| `EP-DRV-004` | `DRV` | `PRD_S:FR-04` | `AC-D02` | `driver_documents`, `drivers` | Driver |
| `EP-DRV-005` | `DRV` | `PRD_S:FR-05`, `§6.2.B` | `AC-D03` | `drivers`, `driver_documents` | Driver |
| `EP-VEH-001` | `VEH` | `PRD_S:FR-02`, `§6.2.B` | `AC-D01`, `AC-P09` | `vehicles`, `services`, `drivers` | Driver |
| `EP-VEH-002` | `VEH` | `PRD_S:§6.2.B` | `AC-D04`, `AC-P09` | `vehicles`, `services`, `drivers` | Driver |
| `EP-LOC-001` | `LOC` | `PRD_S:FR-13` | `AC-P15`, `AC-I02` | `drivers`, `driver_locations`, `orders` | Driver |
| `EP-LOC-002` | `LOC` | `PRD_S:FR-13` | `AC-P15`, `AC-P09`, `AC-P10`, `AC-I02` | `orders`, `drivers`, `driver_locations` | Pelanggan, Driver, Admin |
| `EP-PRC-001` | `PRC` | `PRD_S:FR-06` | `AC-P04` | `services` | Pelanggan, Driver |
| `EP-PRC-002` | `PRC` | `PRD_S:FR-07`, `FR-08` | `AC-P03`, `AC-P05` | `services` | Pelanggan |
| `EP-ORD-001` | `ORD` | `PRD_S:FR-09`, `FR-16` | `AC-P06`, `AC-P07` | `orders`, `payments`, `order_status_history`, `services` | Pelanggan |
| `EP-MTC-001` | `MTC` | `PRD_S:FR-11` | `AC-D06`, `AC-I07` | `order_offers`, `orders`, `services`, `drivers` | Driver |
| `EP-MTC-002` | `MTC` | `PRD_S:FR-10`, `FR-12` | `AC-D05`, `AC-P08`, `AC-P09` | `orders`, `order_offers`, `drivers`, `order_status_history` | Driver |
| `EP-MTC-003` | `MTC` | `PRD_S:FR-12` | `AC-D05` | `order_offers`, `orders` | Driver |
| `EP-TRP-001` | `TRP` | `PRD_S:FR-14` | `AC-D07`, `AC-P10`, `AC-I02`, `AC-I03` | `orders`, `order_status_history`, `drivers`, `payments` | Driver |
| `EP-CNC-001` | `CNC` | `PRD_S:FR-09`, `D-09` | `AC-P12` *(aturan Driver & biaya `TBD` `D-09`)* | `orders`, `order_offers`, `order_status_history`, `drivers`, `payments` | Pelanggan, Driver *(TBD)* |
| `EP-PAY-001` | `PAY` | `PRD_S:FR-16` | `AC-P13`, `AC-A06`, `AC-I03` | `payments`, `orders` | Pelanggan, Driver, Admin |
| `EP-PAY-002` | `PAY` | `PRD_S:FR-16`, `D-18` | `AC-D10` *(Placeholder TBD `TD-14`)* | `payments`, `orders`, `audit_logs` | `TBD` (`TD-14`) |
| `EP-ERN-001` | `ERN` | `PRD_S:FR-18` | `AC-D09` *(nilai final gated `TD-15`)* | `driver_earnings`, `orders` | Driver |
| `EP-HST-001` | `HST` | `PRD_S:FR-15` | `AC-P14`, `AC-D08` | `orders`, `services`, `payments` | Pelanggan, Driver |
| `EP-HST-002` | `HST` | `PRD_S:FR-15` | `AC-P09`, `AC-P10`, `AC-P13`, `AC-P14`, `AC-D08`, `AC-I05` | `orders`, `services`, `drivers`, `users`, `vehicles`, `payments`, `order_status_history` | Pelanggan, Driver, Admin |
| `EP-NTF-001` | `NTF` | `PRD_S:FR-24` | `AC-I07`, `AC-I02` | `notifications` | Pelanggan, Driver, Admin, Manajer |
| `EP-NTF-002` | `NTF` | `PRD_S:FR-24` | `AC-I07` | `notifications` | Pelanggan, Driver, Admin, Manajer |
| `EP-SUP-001` | `SUP` | `PRD_S:§6.1.E` *(di `PRD1:FR-010`; `AC-P11` terpetakan keliru di baris `FR-20` `PRD_S`)* | `AC-P11` | `support_configs` | Pelanggan, Driver |
| `EP-SUP-002` | `SUP` | `PRD_S:FR-20` | Intake Customer/Driver final; endpoint GATED TD-21/schema/permission | `complaints`, `orders` | Customer atau Driver pemilik order |
| `EP-SUP-003` | `SUP` | `PRD_S:FR-20` | `AC-A07` | `complaints`, `orders`, `users` | Admin |
| `EP-SUP-004` | `SUP` | `PRD_S:FR-20` | `AC-A07`, `AC-A09` | `complaints`, `audit_logs` | Admin |
| `EP-ADM-001` | `ADM-DSH` | `PRD_S:FR-23`, `§6.3.A` | `AC-A05`, `AC-A06` | `users`, `drivers`, `orders`, `payments`, `complaints` | Admin |
| `EP-ADM-002` | `ADM-DSH` | `PRD_S:FR-23`, `§6.3.D` | `AC-A05` | `orders`, `services`, `payments` | Admin |
| `EP-ADM-003` | `ADM-DSH` | `PRD_S:FR-16`, `FR-23` | `AC-A06`, `AC-I03` | `payments`, `orders` | Admin |
| `EP-ADM-004` | `ADM-DSH` | `PRD_S:FR-23`, `§6.3.E` | `AC-A05`, `AC-A06` | `orders`, `drivers`, `complaints`, `services` | Admin |
| `EP-ADM-005` | `ADM-MGT` | `PRD_S:§6.3.B` *(tidak ada FR khusus di `PRD_S`; `LP:FR-21`)* | `AC-A02` | `users` | Admin |
| `EP-ADM-006` | `ADM-MGT` | `PRD_S:§6.3.B` *(tidak ada FR khusus di `PRD_S`; `LP:FR-21`)* | `AC-A08`, `AC-A09`, `AC-A11` | `users`, `user_sessions`, `audit_logs` | Admin |
| `EP-ADM-007` | `ADM-MGT` | `PRD_S:§6.3.B` *(tidak ada FR khusus di `PRD_S`; `LP:FR-21`)* | `AC-A02` | `drivers`, `users` | Admin |
| `EP-ADM-008` | `ADM-MGT` | `PRD_S:FR-05` | `AC-A03` | `drivers`, `users`, `driver_documents`, `vehicles`, `services` | Admin |
| `EP-ADM-009` | `ADM-MGT` | `PRD_S:FR-05` | `AC-A03`, `AC-A09` *(usulan teknis `TD-27`)* | `driver_documents`, `audit_logs` | Admin |
| `EP-ADM-010` | `ADM-MGT` | `PRD_S:FR-05` | `AC-A04`, `AC-A09`, `AC-D03` | `drivers`, `driver_documents`, `vehicles`, `audit_logs`, `notifications` | Admin |
| `EP-ADM-011` | `ADM-MGT` | `PRD_S:FR-21` | `AC-A08`, `AC-A09`, `AC-A10` | `services`, `audit_logs` | Admin |
| `EP-ADM-012` | `ADM-MGT` | `PRD_S:FR-21`, `D-25` | `AC-A08`, `AC-A09`, `AC-A10` *(gated `TD-11`)* | `services`, `audit_logs` | Admin |
| `EP-ADM-013` | `ADM-MGT` | `PRD_S:FR-22` | `TBD` *(menunggu `PRD_S:D-21` / `TD-32`)* | *Belum ada di `DATABASE.md`* | Admin *(nonaktif)* |
| `EP-MGR-001` | `MGR-DSH` | `PRD_S:FR-23`, `§6.4.A` | `AC-M02`, `AC-M03`, `AC-M04`, `AC-M06`, `AC-M07` | `orders`, `payments`, `driver_earnings`, `services`, `drivers` | Manajer |
| `EP-MGR-002` | `MGR-RPT` | `PRD_S:FR-18`, `FR-23`, `§6.4.B–C` | `AC-M03`–`AC-M07` | `orders`, `payments`, `driver_earnings`, `services`, `drivers` | Manajer |
| `EP-MGR-003` | `MGR-RPT` | `PRD_S:FR-23`, `§6.4.C–D`, `D-15` | `AC-M08` *(nonaktif sampai `TD-10`/`TD-29`)* | `orders`, `payments`, `driver_earnings`, `services`, `audit_logs` | Manajer *(nonaktif)* |

---

## M. Daftar Keputusan TBD & Catatan Celah Database

### M.1 Daftar Keputusan `TBD` yang Memengaruhi API

| ID Keputusan | Deskripsi | Endpoint Terdampak | Dampak Teknis | Rekomendasi | Pihak yang Harus Menyetujui |
|---|---|---|---|---|---|
| **`TD-05`** | Konvensi final prefix `/api/v1` dan format *envelope* JSON (`data/meta` vs format alternatif). | Seluruh 54 endpoint (`EP-*`) | Mengunci struktur parser klien Flutter & React. | Gunakan konvensi `TECHNICAL_PLAN.md` §8.1 (`data`/`meta` dan `error`/`requestId`) di seluruh endpoint. | Tim Backend, Tim Mobile & Web |
| **`TD-06`** | Mekanisme real-time (Polling REST vs WebSocket/SSE) untuk tracking dan offer Driver. | `EP-LOC-001`, `EP-LOC-002`, `EP-MTC-001` | Menentukan apakah perlu kanal WebSocket tambahan di luar polling REST. | Mulai dengan kontrak REST sebagai baseline fallback dan evaluasi WebSocket via spike teknis. | Tim Teknis/Backend, Produk |
| **`TD-07`** (`PRD_S:D-03`, `DP:D-05`) | Pemilihan penyedia peta, rute, geocoding, dan ETA. | `EP-PRC-002`, `EP-LOC-002` | Menentukan sumber jarak/durasi di `POST /pricing/estimates` dan syarat atribusi. | Lakukan uji teknis adapter peta sebelum Fase 1A dikunci. | Pemilik Proyek, Teknis/Backend, Keuangan |
| **`TD-08` & `TD-09`** (`PRD_S:D-07`, `D-08`) | Policy konseptual identitas, kanal/limit OTP, password, sesi/perangkat dan recovery disetujui Revision 9; provider dan detail teknis tetap TBD. | `EP-AUTH-001`...`EP-AUTH-008` (rancangan, belum aktif) | Menetapkan detail kontrak/schema dan integrasi setelah gate; tidak membuka endpoint. | Selaraskan sketsa API dengan policy konseptual; pertahankan semua gate implementasi. | Produk, Backend, Keamanan |
| **`TD-11`** (`PRD_S:D-25`, `DP:D-13`) | Formula tarif per layanan (Makanan/Kirim TBD; aturan Ojek/Mobil dipertahankan), komponen rincian, pembulatan, tarif minimum, dan masa berlaku `estimateRef`. | `EP-PRC-002`, `EP-ORD-001`, `EP-TRP-001`, `EP-ADM-012` | Mengunci kalkulasi `estimatedFare`, `finalFare`, `breakdown`, dan validasi `estimateRef`. | Blokir tarif operasional final dan pengisian `orders.tarif` riil sampai rumus disahkan. | Manajemen, Bisnis, Keuangan, Backend |
| **`TD-12` & `TD-13`** (`PRD_S:D-09`, `D-13`, `D-23`) | Radius & timeout matching, status `DRIVER_ARRIVED` (status tersendiri vs event), aturan aktor/batas/biaya pembatalan, dan kondisi darurat `IN_TRIP`. | `EP-MTC-001`…`003`, `EP-TRP-001`, `EP-CNC-001` | Menentukan daftar `event` sah pada `EP-TRP-001` serta hak/biaya pada `EP-CNC-001`. | Pertahankan `DRIVER_ARRIVED` sebagai opsional dan nonaktifkan biaya pembatalan serta batal `IN_TRIP` sebelum disahkan. | Produk, Operasional, Bisnis, Backend |
| **`TD-14` — Release Gate** (`PRD_S:D-18`) | Aktor pengonfirmasi, waktu pencatatan, bukti, dan penanganan sengketa pelunasan Tunai. | `EP-PAY-001`, `EP-PAY-002`, `EP-TRP-001`, `EP-ADM-003` | Mengunci apakah `EP-PAY-002` (`cash-confirm`) diaktifkan untuk Driver dan kapan `status_pembayaran` menjadi `PAID`. | Biarkan `EP-PAY-002` mengembalikan `501` sampai aturan Tunai disahkan; jaga pemisahan `COMPLETED` ≠ `PAID`. | Operasional, Keuangan, Backend |
| **`TD-15` — Release Gate** (`PRD_S:D-17`) | Formula komisi perusahaan, pendapatan bersih Driver, pembulatan, dan aturan pada pembatalan. | `EP-ERN-001`, `EP-MGR-001`, `EP-MGR-002` | Menentukan nilai `commissionAmount` dan `netEarnings` pada API Driver dan Manajer. | Kembalikan `null` + `PENDING_RULE` sampai rumus `TD-15` disetujui resmi. | Manajemen, Keuangan, Backend |
| **`TD-36`** | Mekanisme pemilihan & verifikasi kendaraan aktif untuk Driver multi-kendaraan. | `EP-DRV-003`, `EP-VEH-001`, `EP-VEH-002`, `EP-ADM-010`, `EP-MTC-002` | Mengunci kewajiban `vehicleId` pada `PATCH /drivers/me/availability` dan `vehicleDecisions` pada Admin. | Wajibkan 1 kendaraan aktif terverifikasi yang cocok dengan `serviceId` sebelum `ONLINE`. | Produk, Operasional Driver, Backend |
| **`TD-37` & `TD-28`** (`PRD_S:D-20`) | Ambang *freshness/stale* koordinat, perilaku GPS background/izin dicabut/replay offline, dan retensi data lokasi. | `EP-LOC-001`, `EP-LOC-002` | Menentukan kapan `EP-LOC-001` menolak koordinat usang dan kapan `isStale = true` di `EP-LOC-002`. | Tolak replay yang menimpa timestamp lebih baru dan tandai `isStale` secara jujur di response tracking. | Produk, Operasional Driver, Keamanan/Privasi, Backend |
| **`TD-10`, `TD-26`, `TD-29`** (`PRD_S:D-15`, `D-16`) | Matriks permission granular Admin/Manager, model role, hak teknis dan MFA web; kebijakan ekspor bersyarat mengikuti Phase 6F-A. | `EP-ADM-001`…`012`, `EP-SUP-003`, `EP-SUP-004`, `EP-MGR-003` | Menetapkan permission per route/data/aksi serta status implementasi `EP-MGR-003`. | Terapkan *default-deny*; mutasi Manager tetap ditolak dan CSV hanya bila seluruh prasyarat akses/data terpenuhi. | Manajemen, Operasional, Keamanan |
| **`TD-21`** (`PRD_S:D-24`) | Scope rating opsional dua arah dan pengaduan Customer/Driver sudah final; pisahkan Bantuan dari intake. Detail acceptance, permission, model data, serta interaksi legacy `LP:FR-22` tetap perlu ditetapkan. | EP-RATE-001/002; EP-SUP-002/003/004 | Menetapkan kontrak teknis/acceptance tanpa membuka ulang scope aktor/fitur. | Jangan jadikan rating syarat completion; siapkan intake untuk Customer dan Driver; tetap gate handler sampai schema/permission siap. | Produk, Dukungan, Backend |
| **`TD-22`** (`PRD_S:D-06`, `D-10`, `D-11`) | Saluran Bantuan, nomor darurat, serta field profil yang boleh diedit di menu Akun Pelanggan. | `EP-SUP-001`, `EP-CUST-002` | Mengisi nilai `support_configs` dan memvalidasi allowlist `PATCH /customers/me`. | Kembalikan `null` terstruktur bila kontak Bantuan belum diisi; jangan mengarang nomor darurat. | Produk, Dukungan, Hukum |
| **`TD-23`** (`PRD_S:D-14`) | Definisi KPI Manajer, zona waktu agregasi, periode default, dan strategi agregasi laporan. | `EP-MGR-001`, `EP-MGR-002` | Mengunci definisi metrik, parameter `groupBy`/timezone, dan query agregasi. | Cantumkan `dataSource` dan `period` pada setiap respons laporan dan dilarang memakai angka simulasi. | Manajemen, Produk, Backend |
| **`TD-27`** | Penyedia private storage dokumen Driver dan mekanisme stream vs *signed URL*. | `EP-DRV-004`, `EP-ADM-009` | Menentukan apakah `EP-ADM-009` mengembalikan *binary stream* atau JSON `temporaryAccessUrl`. | Gunakan *private storage* dengan audit log wajib di setiap akses Admin. | Backend, Keamanan, Infrastruktur |
| **`TD-32`** (`PRD_S:D-21`) | Ruang lingkup `LP:FR-22` (pemantauan manual Admin vs deteksi otomatis Fase 2). | `EP-ADM-013` | Menentukan apakah `GET /admin/activity-flags` aktif di MVP beserta kebutuhan skema DB. | Pertahankan nonaktif (`501`) sampai `PRD_S:D-21` disetujui. | Produk, Operasional, Keamanan |
| **`TD-18`** (`PRD_S:D-19`) | Pemetaan kanal notifikasi (in-app vs push/SMS) per event dan penyedia push. | `EP-NTF-001`, `EP-NTF-002` | Menentukan kebutuhan penyimpanan token perangkat push (mis. FCM token) di masa depan. | Gunakan `notifications` in-app terlebih dahulu; tambah penyimpanan token perangkat hanya bila push provider disahkan. | Produk, Backend |
| **`TD-34`** (`PRD_S:D-01`, `DP:D-01`) | Aktivasi pembayaran non-tunai/Midtrans di Fase 2. | `EP-ORD-001`, `EP-PAY-001` | Menentukan penambahan metode non-tunai dan endpoint webhook di Fase 2. | Tolak nilai selain `"CASH"` pada `EP-ORD-001` di sepanjang MVP. | Produk, Keuangan, Backend |

### M.2 Catatan Celah & Usulan Revisi terhadap `DATABASE.md` (Tanpa Mengubah `DATABASE.md` Diam-Diam)

Selama pemetaan endpoint `TECHNICAL_PLAN.md` §8.2 terhadap `DATABASE.md` v0.1, teridentifikasi **4 poin teknis** yang tidak menambah tabel secara sepihak dan dicatat sebagai masukan tinjauan `DATABASE.md`:
1. **Lockout Login Gagal Berulang (`EP-AUTH-004`):** `DATABASE.md` belum memiliki kolom `failed_login_attempts` / `locked_until` pada `users`. Jika mekanisme lockout tidak diletakkan di store in-memory/Redis, `DATABASE.md` perlu menambah dua kolom tersebut pada `users`.
2. **Validasi `estimateRef` (`EP-PRC-002` → `EP-ORD-001`):** `DATABASE.md` menyimpan `orders.estimate_ref` dan `pricing_snapshot_json` tanpa tabel `pricing_estimates` terpisah. Implementasi dapat memakai *stateless signed token* (HMAC/JWT pendek) atau Redis; bila tim memilih menyimpan estimasi pra-order di MySQL, perlu penambahan tabel `pricing_estimates` pada revisi `DATABASE.md`.
3. **Antrean Aktivitas Mencurigakan (`EP-ADM-013` / `TD-32`):** Endpoint `GET /admin/activity-flags` belum memiliki tabel pendukung di skema inti `DATABASE.md` dan tetap nonaktif hingga `PRD_S:D-21` disetujui.
4. **Master Layanan `AC-A10` (`EP-ADM-011/012`):** `PRD_S:AC-A10` menyebut *"menambah, mengubah, dan menonaktifkan layanan atau tarif"*, namun `TECHNICAL_PLAN.md` section 8.2 hanya menyediakan `PATCH /admin/services/{id}` dan `PATCH /admin/pricing/{id}`. Kontrak Admin untuk membaca daftar/nilai layanan-tarif dan membuat layanan (`POST`) belum didefinisikan; `EP-PRC-001` adalah daftar layanan untuk Pelanggan/Driver, bukan API pengelolaan Admin. Empat kode layanan resmi sudah menjadi scope produk, tetapi CRUD/permission Admin, aktivasi dan tarif layanan baru belum diputuskan. Jangan menambah endpoint sebelum cakupan AC-A10 dikonfirmasi.

---

## N. API Testing Checklist

| Kategori Uji | Skenario Uji Minimum |
|---|---|
| **Authentication** | Registrasi `customer`/`driver` sukses (`201`), tolak registrasi publik `role = admin/manager` (`403`/`422`), OTP benar/salah/expired/max-attempts/resend-cooldown (`EP-AUTH-002`, `003`), login sesuai `clientType` (`EP-AUTH-004`), lockout gagal berulang (`429`), refresh token rotation & deteksi *token reuse* (`EP-AUTH-005`), reset sandi mencabut sesi lama (`EP-AUTH-007`), logout (`EP-AUTH-008`). |
| **Authorization (RBAC & Ownership)** | Uji negatif akses lintas peran (`403`): Pelanggan akses `/drivers/*` atau `/admin/*`; Driver akses `/customers/*` atau order bukan miliknya; Driver belum `APPROVED` mencoba `ONLINE` (`EP-DRV-003`); Admin akses `/manager/*`; Manajer mencoba mutasi operasional atau ekspor tanpa permission/data/gate yang sah (`EP-MGR-003`). |
| **CRUD & Master Data** | Profil/kendaraan dengan ownership; katalog empat service code; operasi merchant/menu setelah policy disahkan; Promo Admin dan audit. Rule baru tetap gated. |
| **Validasi Input** | Format JSON rusak (`400`), koordinat di luar rentang (`422`), `pickup == dropoff` (`422`), metode pembayaran non-tunai ditolak di MVP (`422`), MIME/ukuran dokumen invalid (`422`/`413`), parameter `sortBy` di luar allowlist ditolak, pencegahan SQL injection pada query filter. |
| **Transaksi & Idempotensi** | `POST /orders` tanpa `Idempotency-Key` ditolak (`400`), retry dengan key & payload sama mengembalikan order yang sama tanpa duplikat (`AC-P07`), key sama dengan payload berbeda ditolak (`409`), uji *concurrency* dua Driver melakukan `POST /orders/{id}/accept` bersamaan (hanya satu `200`, lainnya `409`). |
| **Status Perjalanan** | Urutan transisi sah (`CREATED` → `SEARCHING` → `ACCEPTED` → `DRIVER_EN_ROUTE` → `IN_TRIP` → `COMPLETED`), penolakan lompatan status (`409`), `version` mismatch (`409`), penolakan Driver lain atau Pelanggan memicu `COMPLETE_TRIP` (`403`), lokasi stale/out-of-order di `EP-LOC-001`, dan klien offline tidak memicu `NO_DRIVER`. |
| **Pembayaran Tunai & Pendapatan** | `orders` menjadi `COMPLETED` tidak otomatis mengubah `payments.status_pembayaran` menjadi `PAID` (`AC-I03`), `POST /orders/{id}/payment/cash-confirm` mengembalikan gate nonaktif (`501`) sebelum `TD-14`, `GET /drivers/me/earnings` tidak menampilkan komisi final sebelum `TD-15`, tab Transaksi (`?view=transactions`) mengecualikan `NO_DRIVER` dan batal gratis. |
| **Hak Akses & Audit Admin** | Admin berizin dapat memeriksa antrean (`EP-ADM-008`), akses berkas dokumen privat mencatat `audit_logs` (`EP-ADM-009`), keputusan tolak wajib alasan & mengaudit (`EP-ADM-010`), mutasi status akun & layanan/tarif teraudit, `EP-ADM-013` tetap nonaktif sebelum `TD-32`. |
| **Hak Akses & Laporan Manajer** | Manajer login terpisah (`MANAGER_WEB`), `EP-MGR-001` & `EP-MGR-002` menampilkan sumber/periode jelas tanpa angka simulasi, komisi bernilai `null` sebelum `TD-15`, Manajer ditolak pada endpoint operasional Admin, `EP-MGR-003` tetap ditolak (`403`) sebelum `TD-10`/`TD-29`. |
| **Error Handling & Provider Failure** | Simulasi kegagalan adapter peta (`503`) dan adapter OTP (`503`) menghasilkan envelope error Bahasa Indonesia tanpa stack trace/PII dan tanpa mengarang tarif/ETA. |
| **Integrasi Database** | Verifikasi seluruh mutasi tersimpan konsisten di MySQL InnoDB (`orders` + `payments` atomik, `order_status_history` tercatat, `audit_logs` tidak dapat di-`UPDATE`/`DELETE` oleh akun aplikasi, `nomor_dokumen_encrypted` & `no_stnk_encrypted` tersimpan terenkripsi). |

---

## O. Riwayat Perubahan

| Versi | Tanggal | Perubahan | Status |
|---|---|---|---|
| `0.1` | 4 Desember 2026 | Penyusunan awal spesifikasi lengkap 19 modul (54 endpoint), standar API, keamanan, alur bisnis, traceability matrix terhadap `PRD_S` v1.1.4 & `DATABASE.md` v0.1, daftar konflik/celah, daftar keputusan `TBD`, dan checklist pengujian API. | **Draft untuk Ditinjau** *(belum final / belum siap implementasi produksi)* |

## P. Kontrak API CR-001 - Makanan, Kirim, dan Promo

Versi 0.2 — 6 Desember 2026. Bagian ini melengkapi PRD v1.2.0 dan DATABASE v0.2. Bukan bukti endpoint telah diimplementasikan. Semua request JSON memakai UTF-8, prefix `/api/v1`, autentikasi bearer sesuai modul E, validasi server, error envelope bagian I, correlation ID, rate limit, dan idempotensi untuk pembuatan order.

### P.1 Katalog empat layanan

| ID | Method dan path | Auth/permission | Query/body | Response dan aturan |
|---|---|---|---|---|
| EP-PRC-001 | GET /services | Pelanggan/Driver; catalog.read | Tidak ada body | serviceCode, displayName, availability. Nilai code dibatasi OJEK, MOBIL, FOOD, DELIVERY. Availability dari konfigurasi backend; fase yang belum rilis tidak dianggap tersedia. |
| EP-CAT-001 | GET /catalog/food/merchants | Pelanggan; customer auth | page, limit opsional | Hanya merchant/menu yang boleh terlihat; response id, displayName, publicLocation jika disetujui, availability. Operasi merchant dan definisi availability TBD. |
| EP-CAT-002 | GET /catalog/food/merchants/{merchantId}/menu | Pelanggan; customer auth | page, limit opsional | Item id, name, description, price, availability dari backend. Item tanpa harga/availability sah tidak dapat dipesan. |

### P.2 Pesanan Makanan

**EP-FOD-001 ? POST /orders/food**

- Auth: Pelanggan. Idempotency-Key wajib; customerId ditetapkan dari token, bukan body.
- Request: merchantId; items[] berisi menuItemId dan quantity; dropoff berisi address/location sesuai kontrak lokasi; promoCode atau promoId opsional jika validasi Promo aktif; quoteRef wajib bila skema quote disahkan.
- Validasi: merchant/item orderable; quantity positif; harga, biaya, diskon dan total dihitung backend. Tolak jika harga/aturan belum dikonfigurasi (422 RULES_NOT_CONFIGURED atau PRICE_NOT_AVAILABLE). Jangan menerima total harga dari klien.
- Response 201: orderId, serviceCode FOOD, server-defined status, item snapshot, price breakdown, payment status terpisah, promo outcome bila tersedia, createdAt. Nilai uang decimal string; tidak ada nilai simulasi.
- Retry key sama dan payload sama mengembalikan order sama; payload berbeda menghasilkan 409 IDEMPOTENCY_CONFLICT.

**EP-FOD-002 ? GET /orders/{orderId}/food-details**

Auth Pelanggan pemilik, Driver assigned, atau Admin dengan permission/field allowlist. Mengembalikan merchant/item snapshot dan status yang boleh dilihat aktor. GET /orders/{orderId} yang sudah ada tetap menjadi sumber order umum. State merchant, waktu persiapan, acceptance/decline, split merchant dan pembatalan/refund TBD.

### P.3 Pesanan Kirim

**EP-DEL-001 ? POST /orders/deliveries**

- Auth: Pelanggan; Idempotency-Key wajib.
- Request: pickup dan dropoff sesuai kontrak alamat/koordinat; package berisi description dan attributes hanya berdasarkan field yang disahkan. Promo opsional setelah rule check aktif; quoteRef wajib jika tersedia.
- Validasi: penerimaan barang, dimensi/berat/nilai, vehicle capability, area layanan, tarif dan biaya mengikuti policy backend. Jika policy belum disetel, 422 RULES_NOT_CONFIGURED tanpa membuat order. Server menghitung seluruh biaya.
- Response 201: orderId, serviceCode DELIVERY, server-defined status, shipment summary yang diizinkan, quote/payment/promo state bila tersedia, createdAt. Informasi Driver tidak dikirim sebelum assignment/otorisasi.
- Idempotensi sama dengan EP-FOD-001.

**EP-DEL-002 ? GET /orders/{orderId}/shipment-details**

Auth Pelanggan pemilik, Driver assigned, Admin sesuai permission. Response meminimalkan kontak/detail barang menurut role; status mengikuti state machine yang disahkan. Bentuk proof of delivery dan status khusus TBD.

### P.4 Promo

**EP-PRO-001 ? GET /promos**

Auth Pelanggan. Query serviceCode opsional dari empat kode resmi. Response promoId, title, terms, startsAt, endsAt, applicableServiceCodes bila tersedia, dan publication state. Periode/terms wajib sebelum publikasi. Kuota/eligibility tidak ditebak klien.

**EP-PRO-002 ? POST /promos/validate**

Auth Pelanggan. Request promoCode atau promoId, serviceCode, quoteRef backend, dan order/cart reference bila tersedia. Server mengembalikan eligible, reasonCode, discountAmount, payableAmount, dan reservation reference hanya setelah rule dikonfigurasi. Klien tidak mengirim total sebagai sumber kebenaran. Jika rules belum siap, 422 RULES_NOT_CONFIGURED.

**EP-ADM-PRO-001 ? GET /admin/promos**

Admin dengan permission promo.read; filter status/periode/serviceCode, pagination dan sort allowlist.

**EP-ADM-PRO-002 ? POST /admin/promos**

Admin dengan permission promo.write; request code, title, terms, startsAt, endsAt, dan rule object. Struktur rule TBD; endpoint hanya menyimpan draft jika model draft disetujui. Publikasi memerlukan rule valid, periode, terms dan permission.

**EP-ADM-PRO-003 ? GET/PATCH /admin/promos/{promoId}**

GET memerlukan promo.read. PATCH memerlukan promo.write, version/If-Match untuk optimistic concurrency, allowlist field, dan audit before/after. Publikasi/aktivasi dapat memerlukan promo.publish terpisah setelah disetujui. Tidak ada hard delete.

**EP-MGR-PRO-001 ? GET /manager/reports/promotions**

Manajer read-only. Query from, to, serviceCode, groupBy allowlist. Response agregat jumlah redemption dan diskon hanya bila kolom/definisi tersedia. Tanpa sumber/definisi, metric ditandai unavailable, bukan angka simulasi.

### P.5 Error, status, transaksi, dan keamanan

- 400 malformed JSON/query; 401 token tidak valid; 403 permission/ownership gagal; 404 resource tidak ditemukan; 409 idempotency/concurrency conflict; 422 input/rule tidak terpenuhi; 429 rate limit; 500 generic tanpa detail sensitif.
- Kode bisnis CR001: RULES_NOT_CONFIGURED, PRICE_NOT_AVAILABLE, PROMO_NOT_ELIGIBLE, PROMO_EXPIRED, QUOTA_UNAVAILABLE (hanya jika backend memiliki kuota), INVALID_SERVICE.
- Order, price snapshot, promo redemption dan status awal disimpan atomik. Gunakan unique/idempotency constraint dan transaksi untuk kuota; replay tidak boleh membuat duplikat.
- Cek role, ownership, assignment, permission granular Admin, field allowlist, input sanitization dan audit log. Manajer hanya GET agregat; response tidak memuat PII atau koordinat individu.
- Nominal, tanggal/periode, status dan promo outcome adalah nilai server. Integrasi merchant/pembayaran/notifikasi pihak ketiga tetap TBD.

### P.6 Traceability CR-001

| API | PRD | Database |
|---|---|---|
| EP-PRC-001 | FR-25, AC-P16 | services, orders |
| EP-CAT-001/002 | FR-26, AC-P17 | merchants, menu_items |
| EP-FOD-001/002 | FR-26, AC-P17, AC-D12 | orders, food_orders, food_order_items |
| EP-DEL-001/002 | FR-27, AC-P18, AC-D13 | orders, shipment_details |
| EP-PRO-001/002 | FR-28, AC-P19, AC-I08 | promos, promo_redemptions |
| EP-ADM-PRO-001..003 | FR-28, AC-A12 | promos, audit_logs |
| EP-MGR-PRO-001 | FR-30, AC-M10 | promo_redemptions, orders, payments |
| EP-MGR-001/002 (reuse) | FR-29, AC-M09 | orders, services, payments |
| Tidak ada endpoint baru di dokumen ini | FR-31, AC-A14 | Tidak ada skema SAW baru; ikuti sumber terdahulu yang disahkan atau TBD |

Semua endpoint ini Proposed/Blocked sampai keputusan CR001-TBD relevan disetujui, DDL/API final direview, dan implementasi diuji. Tidak ada route merchant write API sebelum model operasi merchant disetujui.

## Riwayat Revisi

| Versi | Tanggal | Perubahan |
|---|---|---|
| 0.2 | 6 Desember 2026 | Menambahkan kontrak katalog Makanan, pesanan Makanan/Kirim, Promo Admin/Pelanggan dan analitik Manajer; rule TBD ditandai. |



## CR-001 - Batas kontrak SPK SAW

SPK SAW untuk pemilihan Driver dan Pelanggan terbaik tetap modul terpisah dari layanan pemesanan dan Promo. Kontrak endpoint, model input/bobot/periode, akses hasil, dan audit belum ditentukan oleh spesifikasi yang ditemukan; jangan menambahkan atau mengaktifkan endpoint sampai kontrak bisnis dan keamanan disahkan. Jika keputusan terdahulu ditemukan dalam baseline berikutnya, keputusan tersebut tetap menjadi acuan.

## Addendum Kontrak Final Requirement Lock — Tahap 2B (9 Desember 2026)

### Aturan status endpoint

- **ACTIVE**: source menyediakan perilaku endpoint yang dimaksud, bukan sekadar route/kontrak tercantum. Status ini tidak menyatakan provider pihak ketiga tersedia.
- **PROPOSED**: kontrak rancangan baru; belum aktif.
- **GATED**: route/kontrak atau rancangan menunggu TD/CR, izin, atau keputusan teknis.
- **BLOCKED**: belum ada kontrak siap dijalankan atau syarat penting belum dipenuhi.

Status di bawah diverifikasi terhadap audit readiness 9 Desember 2026 dan route backend yang tersedia. Existing gated route tetap GATED meskipun memiliki validasi dan route Express. `EP-SUP-001` adalah ACTIVE hanya untuk response konfigurasi placeholder/null; layanan kontak/SOS tetap tidak terkonfigurasi. Semua endpoint baru dalam addendum PROPOSED atau BLOCKED; tidak ada kontrak baru yang dinyatakan ACTIVE.

### Kontrak payment (rancangan, bukan integrasi)

Semua pembayaran dipilih setelah order/service berstatus selesai; state order dan payment terpisah. `paymentMethod` di API lama yang membatasi `CASH` dan catatan TD-34 nonaktif MVP adalah konflik historis terhadap lock produk. Status TD tidak diubah di sini.

| ID rancangan / endpoint | Status | Pengguna dan intent | Kontrak minimum / gate |
|---|---|---|---|
| EP-PAY-001 `GET /orders/{id}/payment` | GATED (route ada, handler TD-16/17) | Customer/Driver terkait; Admin dengan permission | Baca state pembayaran; ownership dan data minimization wajib. Tidak aktif secara fungsional saat ini. |
| EP-PAY-002 `POST /orders/{id}/payment/cash-confirm` | GATED (route merespons 501, TD-14) | Actor konfirmasi Tunai menunggu TD-14 | Hanya sesudah layanan selesai; catat event secara idempoten; jangan menyamakan COMPLETED dengan PAID. Aktor/bukti/rekonsiliasi masih TD-14. |
| EP-PAY-003 `POST /orders/{id}/payment-attempts` | PROPOSED | Customer membuat attempt QRIS/E-Wallet untuk order selesai dan belum lunas | Minta metode, provider-facing reference server side dan idempotency key; server membentuk attempt dengan batas waktu 5 menit. Jangan menerima nominal dari klien. Provider dan payload aktual TBD. |
| EP-PAY-004 `GET /orders/{id}/payment-attempts/{attemptId}` | PROPOSED | Customer membaca status attempt milik order | Kembalikan status internal, `expiresAt`, metode, dan instruksi lanjutan yang aman; tidak membocorkan credential/provider secret. |
| EP-PAY-005 `POST /payments/webhooks/{provider}` | BLOCKED | Provider callback ke backend | Belum ada provider/protokol/signature final. Sebelum aktif perlu verifikasi signature dan freshness, deduplikasi/replay protection, pemetaan status, audit, serta uji callback terlambat. |
| EP-PAY-006 `POST /orders/{id}/payment/fallback-cash` | PROPOSED | Customer memilih fallback Tunai setelah digital timeout/gagal atau retry | Gunakan hanya untuk order selesai dan belum lunas; transisi payment atomik, satu metode efektif; audit. Konflik callback race dan aturan retry perlu dirancang. |
| EP-PAY-007 `POST /orders/{id}/payment-attempts/{attemptId}/retry` | PROPOSED | Customer memulai retry yang diizinkan | Retry tersedia sebagai requirement. `maxAttempts`, jendela/eligibility dan idempotency semantics masih TBD; jangan hard-code angka sebelum keputusan. |

State konseptual attempt: `CREATED`, `PENDING`, `SUCCEEDED`, `FAILED`, `EXPIRED`, `CANCELLED` adalah nama status kerja untuk diskusi kontrak, bukan enum disahkan. Timeout terjadi pada lima menit sejak attempt dibuat. Expiry menghentikan attempt lokal; hasil callback sukses yang datang terlambat harus masuk jalur rekonsiliasi dan tidak boleh dianggap settled otomatis sebelum kebijakan disepakati. Fallback Tunai tidak memberi refund/void otomatis. Refund, void dan sengketa pembayaran digital terverifikasi tetap **NEEDS OWNER APPROVAL**. Provider, callback, settlement, jumlah maksimum retry dan detail idempotensi tetap terbuka. Status ini mengikuti TD-14/16/17/34 dan CR001-TBD-08/09/10.

### Kontrak Promo, rating, pengaduan dan kebutuhan pendukung

| ID / endpoint | Status | Intent dan aktor | Entitas/gate |
|---|---|---|---|
| EP-PRO-001 `GET /promos?serviceCode=` | GATED (route CR-001 ada, handler blocked) | Customer melihat Promo yang berlaku untuk salah satu dari empat layanan | `promos`; visibility dan phase CR001-TBD-07/10. |
| EP-PRO-002 `POST /promos/validate` | GATED | Backend mengevaluasi kode Promo untuk quote/order | Rules CR001-TBD-07; interaksi pembayaran TBD-08. |
| EP-PRO-003 `POST /orders/{id}/promo-redemptions` | PROPOSED | Reserve/redeem sesuai lifecycle yang kelak diputuskan | `promo_redemptions`; ledger atomik, stacking/kuota/reversal belum final. |
| EP-ADM-PRO-001…004 `/admin/promos` | GATED (route ada, handler blocked/default deny) | Admin melihat/mengelola Promo sesuai permission | TD-29 + TBD-07/10; semua mutasi audit. |
| EP-MGR-PRO-001 `GET /manager/reports/promotions` | GATED (route ada, handler blocked) | Manager membaca agregat redemption | read-only; TBD-07/10 dan TD-23. Tidak ada ekspor. |
| EP-RATE-001 `POST /orders/{id}/ratings` | PROPOSED | Customer memberi rating Driver atau Driver memberi rating Customer | Opsional, satu penilaian per pasangan aktor/order (constraint masih usulan); TD-16/21; tidak memblokir completion. |
| EP-RATE-002 `GET /orders/{id}/ratings` | PROPOSED | Aktor terkait membaca rating yang boleh ditampilkan | Visibility/retensi dan moderasi belum diputuskan; jangan ungkap rating pihak lain di luar aturan. |
| EP-SUP-001 `GET /support/config` | ACTIVE (response null/configured=false tersedia) | Customer/Driver memperoleh konfigurasi bantuan | Endpoint hanya mengembalikan placeholder terstruktur; bukan kontak operasional atau SOS aktif. TD-22. |
| EP-SUP-002 `POST /orders/{id}/complaints` | GATED (route ada, handler 403 sampai gate) | Customer atau Driver mengajukan pengaduan terkait order | Scope aktor telah final; handler masih TD-21; `complaints`. |
| EP-SUP-003 `GET /admin/complaints`; EP-SUP-004 `PATCH /admin/complaints/{id}` | GATED (routes ada; handler TBD/permission) | Admin membaca dan menindaklanjuti pengaduan | TD-21/29; audit; jangan beri Manager akses mentah. |
| EP-SOS-001 `POST /orders/{id}/sos-events` | PROPOSED | Customer/Driver memulai SOS dasar terkait order aktif | Tidak mengirim kontak palsu. Routing, penerima, status ack, SLA, audit dan permission TD-22/29. |
| EP-CHAT-001 `POST /orders/{id}/messages` | BLOCKED | Customer/Driver mengirim teks dalam order yang diotorisasi | Model/transport/retensi belum diputuskan; teks saja pada lock. |
| EP-CHAT-002 `GET /orders/{id}/messages` | BLOCKED | Aktor order membaca pesan yang berhak | Ownership/assignment, pagination dan retensi perlu rancangan. |
| EP-CHAT-003 `POST /orders/{id}/location-shares` | BLOCKED | Berbagi lokasi dalam konteks order | Jangan menyamakan dengan GPS tracking Driver; consent, ketepatan waktu, audience, expiry dan retensi TD-06/28/37. |
| EP-ADDR-001 `GET /customers/me/saved-addresses`; EP-ADDR-002 `POST/PATCH/DELETE /customers/me/saved-addresses/{id}` | PROPOSED | Customer mengelola alamat miliknya | Ownership Customer; field, validasi, batas, delete policy dan retensi belum diputuskan (TD-16/26/29). |
| EP-AUD-001 `GET /admin/audit-logs` | GATED | Admin berizin membaca audit sesuai cakupan | `audit_logs` belum persisten; TD-16/19/27/29. Tidak ada endpoint Manager. Penulisan audit adalah efek backend pada mutasi, bukan endpoint publik. |
| EP-MGR-001/002 dashboard/report GET | GATED (routes ada, handler TD-23/15/16) | Manager membaca agregat yang disetujui | Tidak memberi akses tulis; data/rumus mengikuti TD-23 dan TD-15 untuk nilai finansial. |
| EP-MGR-003 export | Belum diimplementasikan; handler mendatang wajib default-deny sampai prasyarat terpenuhi | Kebijakan CSV bersyarat; belum ada integrasi runtime | Phase 6F-A menggantikan larangan produk lama. Data/sumber, permission granular, autentikasi, dan gate tetap wajib; baris ini tidak mengaktifkan route/API. |

### Entity mapping dan batas runtime

Entitas konseptual yang dirujuk: `orders`, `payments`, kandidat `payment_attempts`, `promos`, `promo_redemptions`, `ratings`, `shipment_details`, referensi storage privat, kandidat `order_messages`, `message_location_shares`, `sos_events`, `support_configs`, `complaints`, kandidat `saved_addresses`, dan `audit_logs`. Tidak ada nama tabel yang berarti tabel telah disahkan. Detail field/ownership/access/retention tercantum dalam addendum konseptual `DATABASE.md`.

### Konflik TD dan CR-001

`TD-21` status register tidak diubah; interpretasi “rating menunggu persetujuan” superseded oleh rating opsional final. TD-21 masih perlu memutus detail teknis/acceptance dan penyelarasan data, bukan scope aktor pengaduan. `TD-34` status register juga tidak diubah; catatan nonaktif MVP kini konflik dengan metode digital yang disetujui dan memerlukan revisi TD eksplisit. CR001-TBD-07 tetap hanya aturan Promo; TBD-08 hanya rincian integrasi/pembayaran baru dan teknis; TBD-10 hanya fase aktivasi, bukan keputusan apakah fitur/layanan ada.

