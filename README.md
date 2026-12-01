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

Selain MVVM, aplikasi ini juga menerapkan Design Pattern (Creational: Singleton, Factory Method, Abstract Factory, Builder, Prototype; Structural: Adapter, Decorator, Composite; Behavioral: Observer, Strategy, Command) serta Finite State Machine pada alur login, pengambilan tiket, unggah foto, dan siklus status tiket.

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
