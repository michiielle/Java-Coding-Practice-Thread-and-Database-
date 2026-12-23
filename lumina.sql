-- ============================================================================
-- BASIS DATA SISTEM LUMINA STUDIO FOTO
-- Database : lumina
-- Total    : 17 Tabel Relasional (8 Data Lengkap di Setiap Tabel Anak/Master)
-- ============================================================================

DROP DATABASE IF EXISTS lumina;
CREATE DATABASE lumina
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE lumina;

-- ============================================================================
-- 1. TABEL PEGAWAI (Superclass — 24 Data: 8 Kasir, 8 Fotografer, 8 Operator)
-- ============================================================================
CREATE TABLE Pegawai (
    id_pegawai VARCHAR(6) NOT NULL,
    nama VARCHAR(50) NOT NULL,
    email VARCHAR(50) NULL,
    no_hp VARCHAR(15) NOT NULL,
    tanggal_masuk DATE NOT NULL,
    peran VARCHAR(20) NOT NULL,
    PRIMARY KEY (id_pegawai)
) ENGINE=InnoDB;

-- ============================================================================
-- 2. TABEL KASIR (Subclass — 8 Data: KSR001..KSR008)
-- ============================================================================
CREATE TABLE Kasir (
    id_kasir VARCHAR(6) NOT NULL,
    id_pegawai VARCHAR(6) NOT NULL UNIQUE,
    shift_kerja VARCHAR(20) NOT NULL,
    no_mesin_kasir VARCHAR(10) NULL,
    PRIMARY KEY (id_kasir),
    CONSTRAINT fk_kasir_pegawai FOREIGN KEY (id_pegawai)
        REFERENCES Pegawai (id_pegawai)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================================
-- 3. TABEL FOTOGRAFER (Subclass — 8 Data: FTG001..FTG008)
-- ============================================================================
CREATE TABLE Fotografer (
    id_fotografer VARCHAR(6) NOT NULL,
    id_pegawai VARCHAR(6) NOT NULL UNIQUE,
    kamera_utama VARCHAR(30) NOT NULL,
    link_portofolio VARCHAR(100) NULL,
    PRIMARY KEY (id_fotografer),
    CONSTRAINT fk_fotografer_pegawai FOREIGN KEY (id_pegawai)
        REFERENCES Pegawai (id_pegawai)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================================
-- 4. TABEL OPERATOR (Subclass — 8 Data: OPR001..OPR008)
-- ============================================================================
CREATE TABLE Operator (
    id_operator VARCHAR(6) NOT NULL,
    id_pegawai VARCHAR(6) NOT NULL UNIQUE,
    keahlian_software VARCHAR(30) NULL,
    PRIMARY KEY (id_operator),
    CONSTRAINT fk_operator_pegawai FOREIGN KEY (id_pegawai)
        REFERENCES Pegawai (id_pegawai)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================================
-- 5. TABEL PELANGGAN (8 Data)
-- ============================================================================
CREATE TABLE Pelanggan (
    id_pelanggan VARCHAR(6) NOT NULL,
    nama VARCHAR(50) NOT NULL,
    email VARCHAR(50) NULL,
    no_hp VARCHAR(15) NOT NULL,
    PRIMARY KEY (id_pelanggan)
) ENGINE=InnoDB;

-- ============================================================================
-- 6. TABEL LAYANAN (8 Data)
-- ============================================================================
CREATE TABLE Layanan (
    id_layanan VARCHAR(6) NOT NULL,
    id_operator VARCHAR(6) NOT NULL,
    nama_layanan VARCHAR(50) NOT NULL,
    jenis_layanan VARCHAR(30) NOT NULL,
    deskripsi VARCHAR(100) NULL,
    PRIMARY KEY (id_layanan),
    CONSTRAINT fk_layanan_operator FOREIGN KEY (id_operator)
        REFERENCES Operator (id_operator)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================================
-- 7. TABEL PAKET_LAYANAN (8 Data)
-- ============================================================================
CREATE TABLE Paket_Layanan (
    id_paket VARCHAR(6) NOT NULL,
    id_layanan VARCHAR(6) NOT NULL,
    nama_paket VARCHAR(50) NOT NULL,
    durasi_menit INT NULL,
    harga INT NOT NULL,
    PRIMARY KEY (id_paket),
    CONSTRAINT fk_paket_layanan FOREIGN KEY (id_layanan)
        REFERENCES Layanan (id_layanan)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================================
-- 8. TABEL RUANGAN_STUDIO (8 Data)
-- ============================================================================
CREATE TABLE Ruangan_Studio (
    id_ruangan VARCHAR(6) NOT NULL,
    nama_ruangan VARCHAR(30) NOT NULL,
    kapasitas INT NULL,
    status VARCHAR(15) NOT NULL,
    PRIMARY KEY (id_ruangan)
) ENGINE=InnoDB;

-- ============================================================================
-- 9. TABEL BOOKING (8 Data)
-- ============================================================================
CREATE TABLE Booking (
    id_booking VARCHAR(6) NOT NULL,
    id_pelanggan VARCHAR(6) NOT NULL,
    tanggal_booking DATE NOT NULL,
    jadwal_sesi DATETIME NULL,
    status VARCHAR(15) NOT NULL,
    PRIMARY KEY (id_booking),
    CONSTRAINT fk_booking_pelanggan FOREIGN KEY (id_pelanggan)
        REFERENCES Pelanggan (id_pelanggan)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================================
-- 10. TABEL DETAIL_BOOKING (8 Data)
-- ============================================================================
CREATE TABLE Detail_Booking (
    id_detail_booking VARCHAR(6) NOT NULL,
    id_booking VARCHAR(6) NOT NULL,
    id_paket VARCHAR(6) NOT NULL,
    qty INT NULL,
    subtotal INT NOT NULL,
    PRIMARY KEY (id_detail_booking),
    CONSTRAINT fk_detail_booking_booking FOREIGN KEY (id_booking)
        REFERENCES Booking (id_booking)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_detail_booking_paket FOREIGN KEY (id_paket)
        REFERENCES Paket_Layanan (id_paket)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================================
-- 11. TABEL TRANSAKSI (8 Data)
-- ============================================================================
CREATE TABLE Transaksi (
    id_transaksi VARCHAR(6) NOT NULL,
    id_booking VARCHAR(6) NOT NULL,
    id_kasir VARCHAR(6) NULL,
    tanggal_transaksi DATE NOT NULL,
    total_bayar INT NOT NULL,
    PRIMARY KEY (id_transaksi),
    CONSTRAINT fk_transaksi_booking FOREIGN KEY (id_booking)
        REFERENCES Booking (id_booking)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_transaksi_kasir FOREIGN KEY (id_kasir)
        REFERENCES Kasir (id_kasir)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================================
-- 12. TABEL PEMBAYARAN (8 Data)
-- ============================================================================
CREATE TABLE Pembayaran (
    id_pembayaran VARCHAR(6) NOT NULL,
    id_transaksi VARCHAR(6) NOT NULL,
    tanggal_pembayaran DATE NULL,
    metode_bayar VARCHAR(10) NOT NULL,
    jumlah_bayar INT NOT NULL,
    status VARCHAR(15) NOT NULL,
    PRIMARY KEY (id_pembayaran),
    CONSTRAINT fk_pembayaran_transaksi FOREIGN KEY (id_transaksi)
        REFERENCES Transaksi (id_transaksi)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================================
-- 13. TABEL ADD_ON (8 Data)
-- ============================================================================
CREATE TABLE Add_On (
    id_addon VARCHAR(6) NOT NULL,
    nama_addon VARCHAR(50) NOT NULL,
    harga INT NULL,
    PRIMARY KEY (id_addon)
) ENGINE=InnoDB;

-- ============================================================================
-- 14. TABEL DETAIL_TRANSAKSI_ADDON (8 Data)
-- ============================================================================
CREATE TABLE Detail_Transaksi_Addon (
    id_detail_addon VARCHAR(6) NOT NULL,
    id_transaksi VARCHAR(6) NOT NULL,
    id_addon VARCHAR(6) NOT NULL,
    qty INT NULL,
    subtotal INT NOT NULL,
    PRIMARY KEY (id_detail_addon),
    CONSTRAINT fk_detail_addon_transaksi FOREIGN KEY (id_transaksi)
        REFERENCES Transaksi (id_transaksi)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_detail_addon_addon FOREIGN KEY (id_addon)
        REFERENCES Add_On (id_addon)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================================
-- 15. TABEL SESI_FOTO (8 Data)
-- ============================================================================
CREATE TABLE Sesi_Foto (
    id_sesi VARCHAR(6) NOT NULL,
    id_booking VARCHAR(6) NOT NULL,
    id_ruangan VARCHAR(6) NOT NULL,
    id_fotografer VARCHAR(6) NULL,
    jam_mulai TIME NOT NULL,
    jam_selesai TIME NOT NULL,
    PRIMARY KEY (id_sesi),
    CONSTRAINT fk_sesi_booking FOREIGN KEY (id_booking)
        REFERENCES Booking (id_booking)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_sesi_ruangan FOREIGN KEY (id_ruangan)
        REFERENCES Ruangan_Studio (id_ruangan)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_sesi_fotografer FOREIGN KEY (id_fotografer)
        REFERENCES Fotografer (id_fotografer)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================================
-- 16. TABEL BERKAS_FOTO (8 Data)
-- ============================================================================
CREATE TABLE Berkas_Foto (
    id_foto VARCHAR(6) NOT NULL,
    id_sesi VARCHAR(6) NOT NULL,
    file_path VARCHAR(100) NOT NULL,
    ukuran_file INT NULL,
    tanggal_upload DATE NOT NULL,
    PRIMARY KEY (id_foto),
    CONSTRAINT fk_berkas_sesi FOREIGN KEY (id_sesi)
        REFERENCES Sesi_Foto (id_sesi)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================================
-- 17. TABEL PERALATAN (8 Data)
-- ============================================================================
CREATE TABLE Peralatan (
    id_peralatan VARCHAR(6) NOT NULL,
    id_ruangan VARCHAR(6) NULL,
    nama_alat VARCHAR(50) NOT NULL,
    jenis_alat VARCHAR(30) NOT NULL,
    kondisi VARCHAR(15) NOT NULL,
    PRIMARY KEY (id_peralatan),
    CONSTRAINT fk_peralatan_ruangan FOREIGN KEY (id_ruangan)
        REFERENCES Ruangan_Studio (id_ruangan)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- ============================================================================
-- INSERT DATA
-- ============================================================================

-- 1. Data Pegawai (24 Data: PGW001..PGW008 Kasir, PGW009..PGW016 Fotografer, PGW017..PGW024 Operator)
INSERT INTO Pegawai (id_pegawai, nama, email, no_hp, tanggal_masuk, peran) VALUES
('PGW001', 'Nadia Maharani', 'nadia.maharani@luminastudio.id', '081234561001', '2024-02-10', 'Kasir'),
('PGW002', 'Alya Rahmawati', NULL, '081234561002', '2024-03-12', 'Kasir'),
('PGW003', 'Tiara Kusuma', 'tiara.kusuma@luminastudio.id', '081234561003', '2024-04-05', 'Kasir'),
('PGW004', 'Dina Oktaviani', 'dina.oktaviani@luminastudio.id', '081234561004', '2024-05-14', 'Kasir'),
('PGW005', 'Putri Ramadhani', NULL, '081234561005', '2024-06-20', 'Kasir'),
('PGW006', 'Zahra Nabila', 'zahra.nabila@luminastudio.id', '081234561006', '2024-08-01', 'Kasir'),
('PGW007', 'Bella Safitri', 'bella.safitri@luminastudio.id', '081234561007', '2024-09-10', 'Kasir'),
('PGW008', 'Cindy Permata', NULL, '081234561008', '2024-11-03', 'Kasir'),
('PGW009', 'Raka Pratama', 'raka.pratama@luminastudio.id', '081234561009', '2024-03-15', 'Fotografer'),
('PGW010', 'Salsaabila Putri', 'salsa.putri@luminastudio.id', '081234561010', '2024-05-01', 'Fotografer'),
('PGW011', 'Bagas Permana', NULL, '081234561011', '2024-06-19', 'Fotografer'),
('PGW012', 'Reza Mahendra', 'reza.mahendra@luminastudio.id', '081234561012', '2024-07-11', 'Fotografer'),
('PGW013', 'Naufal Hakim', 'naufal.hakim@luminastudio.id', '081234561013', '2024-08-22', 'Fotografer'),
('PGW014', 'Kevin Wijaya', NULL, '081234561014', '2024-10-04', 'Fotografer'),
('PGW015', 'Arya Saputra', 'arya.saputra@luminastudio.id', '081234561015', '2025-01-12', 'Fotografer'),
('PGW016', 'Fajar Nugroho', 'fajar.nugroho@luminastudio.id', '081234561016', '2025-02-05', 'Fotografer'),
('PGW017', 'Dimas Aditya', 'dimas.aditya@luminastudio.id', '081234561017', '2024-07-20', 'Operator'),
('PGW018', 'Farah Aulia', 'farah.aulia@luminastudio.id', '081234561018', '2025-01-08', 'Operator'),
('PGW019', 'Gilang Ramadhan', NULL, '081234561019', '2025-02-17', 'Operator'),
('PGW020', 'Hana Pertiwi', 'hana.pertiwi@luminastudio.id', '081234561020', '2025-03-01', 'Operator'),
('PGW021', 'Ilham Akbar', 'ilham.akbar@luminastudio.id', '081234561021', '2025-03-15', 'Operator'),
('PGW022', 'Jihan Fadilah', NULL, '081234561022', '2025-04-02', 'Operator'),
('PGW023', 'Kurnia Sandi', 'kurnia.sandi@luminastudio.id', '081234561023', '2025-04-18', 'Operator'),
('PGW024', 'Larasati Dewi', NULL, '081234561024', '2025-05-01', 'Operator');

-- 2. Data Kasir (8 Data: KSR001..KSR008)
INSERT INTO Kasir (id_kasir, id_pegawai, shift_kerja, no_mesin_kasir) VALUES
('KSR001', 'PGW001', 'Pagi (08:00-15:00)', 'POS-01'),
('KSR002', 'PGW002', 'Siang (14:00-21:00)', NULL),
('KSR003', 'PGW003', 'Pagi (08:00-15:00)', 'POS-02'),
('KSR004', 'PGW004', 'Siang (14:00-21:00)', 'POS-01'),
('KSR005', 'PGW005', 'Pagi (08:00-15:00)', NULL),
('KSR006', 'PGW006', 'Siang (14:00-21:00)', 'POS-02'),
('KSR007', 'PGW007', 'Pagi (08:00-15:00)', 'POS-01'),
('KSR008', 'PGW008', 'Siang (14:00-21:00)', NULL);

-- 3. Data Fotografer (8 Data: FTG001..FTG008)
INSERT INTO Fotografer (id_fotografer, id_pegawai, kamera_utama, link_portofolio) VALUES
('FTG001', 'PGW009', 'Sony A7 IV', 'https://lumina.id/portofolio/raka'),
('FTG002', 'PGW010', 'Canon EOS R6 Mark II', 'https://lumina.id/portofolio/salsa'),
('FTG003', 'PGW011', 'Fujifilm X-T5', NULL),
('FTG004', 'PGW012', 'Nikon Z6 II', 'https://lumina.id/portofolio/reza'),
('FTG005', 'PGW013', 'Sony A7C II', 'https://lumina.id/portofolio/naufal'),
('FTG006', 'PGW014', 'Canon EOS R8', NULL),
('FTG007', 'PGW015', 'Fujifilm X-H2', 'https://lumina.id/portofolio/arya'),
('FTG008', 'PGW016', 'Sony A7 III', NULL);

-- 4. Data Operator (8 Data: OPR001..OPR008)
INSERT INTO Operator (id_operator, id_pegawai, keahlian_software) VALUES
('OPR001', 'PGW017', 'Adobe Lightroom & Photoshop'),
('OPR002', 'PGW018', 'Capture One & Photoshop'),
('OPR003', 'PGW019', NULL),
('OPR004', 'PGW020', 'Adobe Lightroom Classic'),
('OPR005', 'PGW021', 'Affinity Photo & Lightroom'),
('OPR006', 'PGW022', NULL),
('OPR007', 'PGW023', 'Capture One Pro'),
('OPR008', 'PGW024', NULL);

-- 5. Data Pelanggan (8 Data)
INSERT INTO Pelanggan (id_pelanggan, nama, email, no_hp) VALUES
('PLG001', 'Alyssa Khairunnisa', 'alyssa.k@gmail.com', '085237112201'),
('PLG002', 'Bima Sakti Nugraha', 'bima.nugraha@gmail.com', '085237112202'),
('PLG003', 'Citra Dewi Lestari', 'citra.lestari@yahoo.com', '085237112203'),
('PLG004', 'Daffa Ramadhan', 'daffa.ramadhan@gmail.com', '085237112204'),
('PLG005', 'Intan Permatasari', 'intan.permata@gmail.com', '085237112205'),
('PLG006', 'Kayla Azzahra', NULL, '085237112206'),
('PLG007', 'Luthfi Hakim', NULL, '085237112207'),
('PLG008', 'Mawar Melati', NULL, '085237112208');

-- 6. Data Layanan (8 Data)
INSERT INTO Layanan (id_layanan, id_operator, nama_layanan, jenis_layanan, deskripsi) VALUES
('LYN001', 'OPR001', 'Self Photo Studio', 'Self Photo', 'Sesi foto mandiri dengan remote shutter'),
('LYN002', 'OPR001', 'Wisuda & Keluarga', 'Portrait', 'Pemotretan formal dengan pengarah gaya'),
('LYN003', 'OPR002', 'Foto Produk Katalog', 'Commercial', 'Foto produk e-commerce pencahayaan studio'),
('LYN004', 'OPR002', 'Prewedding Indoor', 'Conceptual', 'Sesi foto pasangan dengan set dekorasi'),
('LYN005', 'OPR003', 'Pas Foto & Profil', 'Formal', 'Foto resmi latar polos & retouch cepat'),
('LYN006', 'OPR004', 'Maternity & Baby Studio', 'Portrait', NULL),
('LYN007', 'OPR005', 'Corporate Branding', 'Commercial', NULL),
('LYN008', 'OPR006', 'Graduation Group Express', 'Portrait', NULL);

-- 7. Data Paket_Layanan (8 Data)
INSERT INTO Paket_Layanan (id_paket, id_layanan, nama_paket, durasi_menit, harga) VALUES
('PKT001', 'LYN001', 'Self Basic 15 Menit', 15, 75000),
('PKT002', 'LYN002', 'Wisuda Silver', 45, 350000),
('PKT003', 'LYN003', 'Katalog 10 Produk', 60, 450000),
('PKT004', 'LYN004', 'Prewed Classic Indoor', 90, 850000),
('PKT005', 'LYN005', 'Pas Foto Express', 15, 60000),
('PKT006', 'LYN006', 'Maternity Per-Tema', NULL, 500000),
('PKT007', 'LYN007', 'Corporate Per-Kepala', NULL, 200000),
('PKT008', 'LYN008', 'Paket Fleksibel Custom', NULL, 250000);

-- 8. Data Ruangan_Studio (8 Data)
INSERT INTO Ruangan_Studio (id_ruangan, nama_ruangan, kapasitas, status) VALUES
('RNG001', 'Studio Utama Cyclorama', 12, 'Tersedia'),
('RNG002', 'Studio Tematik Minimalis', 6, 'Tersedia'),
('RNG003', 'Self Photo Box A', 4, 'Digunakan'),
('RNG004', 'Self Photo Box B', 4, 'Tersedia'),
('RNG005', 'Studio Produk & Makro', 3, 'Digunakan'),
('RNG006', 'Hall Event Fleksibel', NULL, 'Renovasi'),
('RNG007', 'Rooftop Open Space', NULL, 'Renovasi'),
('RNG008', 'Area Outdoor Garden', NULL, 'Renovasi');

-- 9. Data Booking (8 Data)
INSERT INTO Booking (id_booking, id_pelanggan, tanggal_booking, jadwal_sesi, status) VALUES
('BKG001', 'PLG001', '2026-05-01', '2026-05-03 10:00:00', 'Selesai'),
('BKG002', 'PLG002', '2026-05-02', '2026-05-04 13:00:00', 'Selesai'),
('BKG003', 'PLG003', '2026-05-03', '2026-05-05 15:30:00', 'Selesai'),
('BKG004', 'PLG004', '2026-05-04', '2026-05-07 11:00:00', 'Terkonfirmasi'),
('BKG005', 'PLG005', '2026-05-05', '2026-05-08 16:00:00', 'Terkonfirmasi'),
('BKG006', 'PLG006', '2026-05-06', NULL, 'Menunggu'),
('BKG007', 'PLG007', '2026-05-07', NULL, 'Menunggu'),
('BKG008', 'PLG008', '2026-05-08', NULL, 'Menunggu');

-- 10. Data Detail_Booking (8 Data)
INSERT INTO Detail_Booking (id_detail_booking, id_booking, id_paket, qty, subtotal) VALUES
('DBK001', 'BKG001', 'PKT001', 1, 75000),
('DBK002', 'BKG002', 'PKT002', 1, 350000),
('DBK003', 'BKG003', 'PKT003', 1, 450000),
('DBK004', 'BKG004', 'PKT004', 1, 850000),
('DBK005', 'BKG005', 'PKT005', 2, 120000),
('DBK006', 'BKG006', 'PKT006', NULL, 500000),
('DBK007', 'BKG007', 'PKT007', NULL, 200000),
('DBK008', 'BKG008', 'PKT008', NULL, 250000);

-- 11. Data Transaksi (8 Data)
INSERT INTO Transaksi (id_transaksi, id_booking, id_kasir, tanggal_transaksi, total_bayar) VALUES
('TRX001', 'BKG001', 'KSR001', '2026-05-03', 100000),
('TRX002', 'BKG002', 'KSR001', '2026-05-04', 400000),
('TRX003', 'BKG003', 'KSR002', '2026-05-05', 485000),
('TRX004', 'BKG004', 'KSR003', '2026-05-04', 925000),
('TRX005', 'BKG005', 'KSR004', '2026-05-05', 140000),
('TRX006', 'BKG006', NULL, '2026-05-06', 560000),
('TRX007', 'BKG007', NULL, '2026-05-07', 300000),
('TRX008', 'BKG008', NULL, '2026-05-08', 295000);

-- 12. Data Pembayaran (8 Data)
INSERT INTO Pembayaran (id_pembayaran, id_transaksi, tanggal_pembayaran, metode_bayar, jumlah_bayar, status) VALUES
('BYR001', 'TRX001', '2026-05-03', 'QRIS', 100000, 'Lunas'),
('BYR002', 'TRX002', '2026-05-04', 'Transfer', 400000, 'Lunas'),
('BYR003', 'TRX003', '2026-05-05', 'Transfer', 485000, 'Lunas'),
('BYR004', 'TRX004', '2026-05-04', 'Transfer', 450000, 'DP 50%'),
('BYR005', 'TRX005', '2026-05-05', 'Tunai', 140000, 'Lunas'),
('BYR006', 'TRX006', NULL, 'QRIS', 0, 'Belum Bayar'),
('BYR007', 'TRX007', NULL, 'Transfer', 0, 'Belum Bayar'),
('BYR008', 'TRX008', NULL, 'QRIS', 0, 'Belum Bayar');

-- 13. Data Add_On (8 Data)
INSERT INTO Add_On (id_addon, nama_addon, harga) VALUES
('ADD001', 'Cetak Foto 4R (5 Lembar)', 25000),
('ADD002', 'Bingkai Kayu Minimalis 10R', 50000),
('ADD003', 'All Softfile Google Drive', 35000),
('ADD004', 'Extra Waktu 15 Menit', 75000),
('ADD005', 'Cetak Pas Foto 3x4 & 4x6', 20000),
('ADD006', 'Gratis Cetak Stiker Foto (Promo)', NULL),
('ADD007', 'Voucher Diskon Sesi Berikutnya', NULL),
('ADD008', 'Bonus Cetak Polaroid (Promo)', NULL);

-- 14. Data Detail_Transaksi_Addon (8 Data)
INSERT INTO Detail_Transaksi_Addon (id_detail_addon, id_transaksi, id_addon, qty, subtotal) VALUES
('DTA001', 'TRX001', 'ADD001', 1, 25000),
('DTA002', 'TRX002', 'ADD002', 1, 50000),
('DTA003', 'TRX003', 'ADD003', 1, 35000),
('DTA004', 'TRX004', 'ADD004', 1, 75000),
('DTA005', 'TRX005', 'ADD005', 1, 20000),
('DTA006', 'TRX006', 'ADD006', NULL, 60000),
('DTA007', 'TRX007', 'ADD007', NULL, 100000),
('DTA008', 'TRX008', 'ADD008', NULL, 45000);

-- 15. Data Sesi_Foto (8 Data)
INSERT INTO Sesi_Foto (id_sesi, id_booking, id_ruangan, id_fotografer, jam_mulai, jam_selesai) VALUES
('SSI001', 'BKG001', 'RNG003', NULL, '10:00:00', '10:15:00'),
('SSI002', 'BKG002', 'RNG001', 'FTG001', '13:00:00', '13:45:00'),
('SSI003', 'BKG003', 'RNG002', 'FTG001', '15:30:00', '16:30:00'),
('SSI004', 'BKG004', 'RNG001', 'FTG002', '11:00:00', '12:30:00'),
('SSI005', 'BKG005', 'RNG004', NULL, '16:00:00', '16:15:00'),
('SSI006', 'BKG006', 'RNG002', 'FTG003', '09:30:00', '10:30:00'),
('SSI007', 'BKG007', 'RNG001', 'FTG004', '14:00:00', '15:30:00'),
('SSI008', 'BKG008', 'RNG004', NULL, '10:30:00', '11:00:00');

-- 16. Data Berkas_Foto (8 Data)
INSERT INTO Berkas_Foto (id_foto, id_sesi, file_path, ukuran_file, tanggal_upload) VALUES
('FTO001', 'SSI001', '/storage/2026/05/SSI001_001.jpg', 4820, '2026-05-03'),
('FTO002', 'SSI002', '/storage/2026/05/SSI002_001.jpg', 8450, '2026-05-04'),
('FTO003', 'SSI002', '/storage/2026/05/SSI002_002.jpg', 8910, '2026-05-04'),
('FTO004', 'SSI003', '/storage/2026/05/SSI003_001.jpg', 10240, '2026-05-05'),
('FTO005', 'SSI004', '/storage/2026/05/SSI004_001.jpg', 9650, '2026-05-07'),
('FTO006', 'SSI006', '/storage/2026/05/SSI006_001.jpg', NULL, '2026-05-09'),
('FTO007', 'SSI007', '/storage/2026/05/SSI007_001.jpg', NULL, '2026-05-10'),
('FTO008', 'SSI008', '/storage/2026/05/SSI008_001.jpg', NULL, '2026-05-11');

-- 17. Data Peralatan (8 Data)
INSERT INTO Peralatan (id_peralatan, id_ruangan, nama_alat, jenis_alat, kondisi) VALUES
('PRL001', 'RNG001', 'Godox SK400II Studio Strobe', 'Lighting', 'Baik'),
('PRL002', 'RNG001', 'Octabox Softbox 120cm', 'Modifier', 'Baik'),
('PRL003', 'RNG002', 'Backdrop Paper Seamless White', 'Background', 'Baik'),
('PRL004', 'RNG003', 'Godox SL60W Continuous Light', 'Lighting', 'Baik'),
('PRL005', 'RNG005', 'Meja Foto Produk & Diffuser', 'Properti', 'Perawatan'),
('PRL006', NULL, 'Lensa Canon RF 50mm f/1.2 Cadangan', 'Lensa', 'Baik'),
('PRL007', NULL, 'Ring Light LED 18 Inch Cadangan', 'Lighting', 'Baik'),
('PRL008', NULL, 'Tripod Manfrotto Cadangan', 'Aksesoris', 'Baik');
