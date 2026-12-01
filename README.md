# FixIT Support — Aplikasi Manajemen Support ICT Sekolah

FixIT adalah aplikasi mobile berbasis Flutter untuk membantu guru, staf, dan teknisi ICT sekolah dalam menangani gangguan perangkat teknologi informasi. Aplikasi ini dibuat berdasarkan proposal AFL 1 dengan fitur utama login berbasis peran (User dan Admin), AI Smart Diagnosis untuk pertolongan pertama mandiri, pelaporan tiket kerusakan dengan lampiran foto, template tiket berulang, peta aset perangkat ICT, serta pemantauan progres dan notifikasi SLA.

## Arsitektur MVVM dan Komponennya

Project ini menerapkan pola arsitektur **MVVM (Model-View-ViewModel)** agar tampilan UI terpisah dari logika bisnis dan pengelolaan data:

- **Model (`lib/model/`) & Data/Repository (`lib/data/`, `lib/repository/`)**
  Menyimpan struktur data utama seperti `ItTicket`, `UserAccount`, `PhotoAttachment`, `TicketMessage`, dan `DiagnosisGuide` lengkap dengan serialisasi JSON (`toJson`/`fromJson`). Lapisan `repository` menangani seluruh operasi CRUD serta menyediakan `Stream` untuk pembaruan data, sementara `lib/data/` mengelola pemanggilan HTTP dan pemetaan error melalui `AppException` serta `ApiResponse<T>`.
- **ViewModel (`lib/viewmodel/`)**
  Seluruh ViewModel mewarisi `BaseViewModel` (`extends ChangeNotifier`) untuk menyimpan state layar, menampung `ApiResponse<T>`, menjalankan finite state machine, dan menyediakan method CRUD yang dipanggil oleh UI.
- **View (`lib/view/pages/`, `lib/view/widgets/`)**
  Berisi seluruh halaman dan komponen UI Flutter. Setiap halaman terhubung ke `MultiProvider` dan mendengarkan perubahan state dari ViewModel menggunakan widget `Consumer` dari package `provider`.

Selain MVVM, aplikasi ini juga menerapkan beberapa Design Pattern dan Finite State Machine yang disesuaikan dengan masalah nyata pada alur kerja FixIT.

## Alasan Pemilihan Pattern (Rationale)

Setiap pattern dipilih berdasarkan kendala nyata yang muncul pada fitur FixIT, bukan sekadar menambahkan banyak class:

- **MVVM + Provider (`ChangeNotifier` & `Consumer`)**
  Aplikasi punya banyak layar yang memakai data tiket dan notifikasi yang sama. MVVM dipilih supaya tampilan UI terpisah dari logika bisnis dan pengelolaan CRUD di Repository. Dengan `ChangeNotifier` dan `Consumer`, perubahan data langsung memperbarui UI secara otomatis tanpa perlu menumpuk `setState` di banyak widget.
- **Creational Patterns**
  - **Singleton (`FixItSessionManager`)**: Sesi akun yang sedang login, daftar tiket, dan antrean notifikasi harus konsisten di seluruh halaman, sehingga cukup ada satu instance pusat yang diakses bersama.
  - **Factory Method (`NotificationCreator`)**: Notifikasi FixIT punya beberapa jenis dengan prioritas berbeda (darurat High Urgency, pengingat SLA, dan pembaruan status). Factory Method memisahkan pembuatan tiap jenis notifikasi agar mudah ditambah tanpa mengubah kode pemanggil.
  - **Abstract Factory (`FixItUiFactory`)**: Aplikasi menyediakan mode tema terang dan gelap yang harus seragam pada warna tema, badge status, kartu ringkasan, dan banner peringatan. Abstract Factory memastikan seluruh komponen UI berasal dari satu keluarga tema yang konsisten.
  - **Builder (`StandardTicketBuilder` & `TicketBuildDirector`)**: Objek `ItTicket` memiliki banyak atribut opsional (foto kerusakan maksimal 3, ringkasan AI, kode aset, catatan teknisi) dan perhitungan tenggat SLA. Builder dipilih agar pembuatan tiket dilakukan bertahap dan tervalidasi tanpa constructor yang terlalu panjang.
  - **Prototype (`TicketTemplate` & `TicketTemplateRegistry`)**: Gangguan seperti proyektor *No Signal* atau printer *paper jam* sering terjadi berulang. Prototype memudahkan proses duplikasi template laporan beserta daftar checklist-nya secara independen tanpa mengubah template asli.
- **Structural Patterns**
  - **Adapter (`GeminiResponseAdapter` & `TicketDtoAdapter`)**: Format JSON dari layanan luar seperti Google Gemini API dan REST API berbeda dengan struktur model domain di FixIT. Adapter dipakai sebagai penerjemah agar kode aplikasi tetap bergantung pada model internalnya sendiri.
  - **Decorator (`LoggingApiDecorator`, `CachingApiDecorator`, `AuthApiDecorator`, `CachingTicketRepositoryDecorator`)**: Kebutuhan seperti pencatatan log, caching data untuk teknisi yang mobile, dan penambahan token bisa ditumpuk secara fleksibel tanpa membuat banyak subclass baru pada `NetworkApiService` maupun `TicketRepository`.
  - **Composite (`IctAssetComponent`, `LocationGroupNode`, `DeviceAssetLeaf`)**: Perangkat ICT sekolah tersusun bertingkat dari kampus, lantai, ruangan, hingga tiap perangkat. Composite memungkinkan perhitungan total perangkat dan tiket aktif dilakukan secara seragam baik pada level satu alat maupun satu lantai atau gedung.
- **Behavioral Patterns**
  - **Observer (`TicketSubject`, `FixItEventBus`, `ChangeNotifier`)**: Saat tiket dibuat atau statusnya berubah, beberapa bagian aplikasi (dashboard metrik, badge notifikasi, dan detail tiket) perlu ikut ter-update bersamaan tanpa saling terikat langsung. Seluruh subscription juga dibatalkan di `dispose()` agar tidak terjadi *memory leak*.
  - **Strategy (`TicketSortStrategy` & `DiagnosisStrategy`)**: Pengurutan antrean tiket (prioritas SLA, terbaru, rute lokasi) dan metode diagnosis AI (aturan lokal offline vs Gemini API) dapat diganti langsung saat aplikasi berjalan tanpa menumpuk percabangan `if-else`.
  - **Command (`TicketCommandInvoker` & Concrete Commands)**: Aksi seperti menambah atau menghapus foto, mengubah urgensi, mencentang langkah diagnosis, serta menghapus tiket dibungkus menjadi objek command agar mendukung fitur **Undo / Redo** dan pencatatan riwayat aksi.
- **Finite State Machine (`Login`, `TicketFetch`, `PhotoUpload`, `TicketLifecycle`)**
  Mengatur alur status memakai banyak variabel boolean seperti `isLoading`, `isError`, dan `isSuccess` rawan menghasilkan kondisi yang bertabrakan. State Machine dengan `sealed class` dan fungsi `reduce()` memastikan hanya satu state yang aktif pada satu waktu, mencegah klik ganda saat login, mewajibkan bukti foto sebelum tiket berstatus `Resolved`, serta memisahkan efek sekali jalan (*one-shot effect*) dari state UI.

Secara *trade-off*, pemakaian pattern-pattern ini memang menambah jumlah file di project, tetapi strukturnya menjadi jauh lebih teratur, mudah diuji lewat unit test, dan siap dikembangkan saat nanti terhubung penuh ke Firebase maupun Gemini API.

## Cara Menjalankan Aplikasi

1. Pastikan Flutter SDK dan Dart SDK sudah terpasang.
2. Ambil seluruh dependensi project:
   ```bash
   flutter pub get
   ```
3. Jalankan aplikasi di emulator atau perangkat:
   ```bash
   flutter run
   ```
4. Jalankan pemeriksaan kode dan seluruh pengujian:
   ```bash
   flutter analyze
   flutter test
   ```

**Akun Demo di Halaman Login:**
- **User (Guru / Staf):** `divi.guru@sekolah.sch.id` (klik kartu akun contoh Pak Divi)
- **Admin (Teknisi ICT):** `luwis.ict@sekolah.sch.id` (klik kartu akun contoh Pak Luwis)

## Refleksi

Dari tugas ini saya belajar langsung bagaimana memisahkan tanggung jawab kode dalam aplikasi Flutter menggunakan pola MVVM. Sebelumnya logika pengubahan data, validasi, dan tampilan masih mudah bercampur di dalam widget halaman. Dengan memindahkan seluruh state dan operasi CRUD ke ViewModel yang mewarisi `ChangeNotifier`, lalu menghubungkannya ke UI memakai `Consumer` dari `provider`, kode tiap layar menjadi jauh lebih rapi dan mudah diuji secara terpisah tanpa harus selalu menjalankan antarmuka penuh.

Tantangan terbesar yang saya hadapi adalah menata ulang struktur folder agar konsisten dengan aturan `part` dan `part of`, memindahkan logika pembuatan serta penyuntingan data ke Repository, dan menjaga agar state loading maupun error tidak saling bertabrakan saat terjadi aksi berulang seperti klik tombol dua kali. Menggabungkan MVVM dengan state machine dan unit test sangat membantu saya memastikan alur aplikasi tetap aman sebelum dijalankan.
