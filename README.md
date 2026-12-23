# Lumina Studio Service Desk – JDBC & Concurrency

Studi kasus **Threads and Databases in Java** dengan antarmuka Swing untuk mengelola data `Layanan` (terhubung ke `Operator`) pada basis data MySQL/MariaDB `lumina`.

## Highlights

- Operasi CRUD (`Add`, `Update`, `Delete`, `Refresh`) untuk tabel `Layanan` dengan referensi `Operator`
- Eksekusi SQL di luar Event Dispatch Thread (`ExecutorService`) agar jendela Swing tetap responsif
- Transaksi eksplisit (`setAutoCommit(false)`, `commit()`, `rollback()`) pada mutasi data
- Penguncian kontrol saat proses berjalan dan pembaruan status badge (`Ready`, `Saved`, `Updated`, `Deleted`)
- Validasi input kosong, dialog konfirmasi/notifikasi, serta skrip uji koneksi awal

## Repository Layout

| Path | Role |
|---|---|
| `src/DBConnectTest.java` | Skrip verifikasi koneksi awal ke skema `lumina` |
| `src/LayananDAO.java` | Akses data JDBC (`PreparedStatement`, `ResultSet`, transaksi) |
| `src/LuminaGUI.java` | Jendela Swing, *event handler*, *worker thread*, dan `main` |
| `lib/mysql-connector-j-26.7.0.jar` | Driver MySQL Connector/J |
| `lumina.sql` | Dump SQL untuk membuat basis data `lumina`, tabel, dan data awal |
| `screenshots/` | Bukti tangkapan layar alur aplikasi |

## Setup

Prasyarat: JDK 17+, MySQL/MariaDB (misalnya via XAMPP), dan file driver di `lib/`.

### 1. Basis Data

Impor `lumina.sql` ke server MySQL/MariaDB kamu, atau siapkan skema `lumina` dengan tabel `Operator` dan `Layanan` sebelum menjalankan aplikasi. Kredensial bawaan di kode: `localhost:3306/lumina`, user `root`, password kosong.

### 2. Driver JDBC

1. Pastikan `mysql-connector-j-26.7.0.jar` berada di `lib/`.
2. Di VS Code, buka **JAVA PROJECTS -> Referenced Libraries -> +** lalu pilih JAR tersebut.

## Execution

Di VS Code, buka `src/LuminaGUI.java` lalu klik **Run**.

Alternatif lewat terminal (sesuaikan versi JAR di `lib/`):

javac -cp "lib/mysql-connector-j-26.7.0.jar" -d out src/*.java

# Windows
java -cp "out;lib/mysql-connector-j-26.7.0.jar" LuminaGUI

# Linux / macOS
java -cp "out:lib/mysql-connector-j-26.7.0.jar" LuminaGUI

## Persistence & Transactions

- **Koneksi:** Dibuka per operasi menggunakan `DriverManager` dan ditutup otomatis lewat `try-with-resources`.
- **Query berparameter:** `PreparedStatement` dipakai untuk `INSERT`, `UPDATE`, dan `DELETE`; `ResultSet` memetakan hasil `SELECT` ke tabel/model.
- **Kontrol transaksi:** Auto-commit dimatikan sementara saat perubahan data, di-`commit()` bila sukses, atau di-`rollback()` saat terjadi `SQLException`.

## Execution Flow

Aksi tombol (EDT)
  -> nonaktifkan tombol & set status sementara
  -> ExecutorService: jalankan DAO + JDBC
  -> SwingUtilities.invokeLater()
  -> refresh tabel, aktifkan tombol, tampilkan dialog & status akhir (EDT)

Karena query ke MySQL lokal selesai sangat cepat, dokumentasi tangkapan layar di bawah menangkap *state* akhir tiap skenario.

## Visual Verification

### Ready State
![Ready State](screenshots/Ready_Stated.png)

### Empty Input State
![Empty Input_State](screenshots/empty_state.png)

### Saved State
![Saved State](screenshots/Saved_State.png)

### Updated State
![Updated State](screenshots/Updated_State.png)

### Delete State
![Delete State](screenshots/Delete_State.png)
