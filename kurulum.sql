-- ============================================================================
-- Havayolu Yolcu Yönetim Sistemi - Tek Seferlik Veritabanı Kurulum Scripti
-- Hedef DBMS: Microsoft SQL Server (T-SQL)
-- Çalıştırma: SSMS'te doğrudan F5, DBeaver'da Alt + X (Execute SQL Script)
-- ============================================================================

IF DB_ID(N'HavayoluYolcuYonetimDB') IS NULL
BEGIN
    CREATE DATABASE HavayoluYolcuYonetimDB;
END;
GO

USE HavayoluYolcuYonetimDB;
GO

-- ============================================================================
-- 1. TABLOLARIN OLUŞTURULMASI (DDL - Bağımlılık Sırasına Göre)
-- ============================================================================

CREATE TABLE dbo.havalimani (
    havalimani_kod CHAR(3) NOT NULL,
    havalimani_ad NVARCHAR(150) NOT NULL,
    CONSTRAINT PK_havalimani PRIMARY KEY (havalimani_kod)
);

CREATE TABLE dbo.ucak (
    kuyruk_kodu VARCHAR(10) NOT NULL,
    ucak_tipi_kodu VARCHAR(10) NOT NULL,
    havayolu_kod CHAR(2) NOT NULL,
    havayolu_ad NVARCHAR(100) NOT NULL,
    CONSTRAINT PK_ucak PRIMARY KEY (kuyruk_kodu)
);

CREATE TABLE dbo.kabin (
    kabin_id INT NOT NULL,
    kabin_sinifi NVARCHAR(30) NOT NULL,
    rbd_kod CHAR(1) NOT NULL,
    paket_adi NVARCHAR(50) NOT NULL,
    koltuk_kapasite INT NOT NULL,
    CONSTRAINT PK_kabin PRIMARY KEY (kabin_id),
    CONSTRAINT CK_kabin_kapasite CHECK (koltuk_kapasite > 0)
);

CREATE TABLE dbo.koltuk (
    koltuk_no VARCHAR(5) NOT NULL,
    kabin_id INT NOT NULL,
    koltuk_hiza NVARCHAR(30) NOT NULL,
    koltuk_secim_durumu NVARCHAR(50) NOT NULL
        CONSTRAINT DF_koltuk_secim_durumu DEFAULT N'Check-in Ataması',
    CONSTRAINT PK_koltuk PRIMARY KEY (koltuk_no),
    CONSTRAINT FK_koltuk_kabin FOREIGN KEY (kabin_id) REFERENCES dbo.kabin(kabin_id),
    CONSTRAINT CK_koltuk_hiza CHECK (koltuk_hiza IN (N'Cam Kenarı', N'Orta', N'Koridor'))
);

CREATE TABLE dbo.kart (
    kart_no CHAR(16) NOT NULL,
    kart_tipi NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_kart PRIMARY KEY (kart_no),
    CONSTRAINT CK_kart_tipi CHECK (kart_tipi IN (N'Mastercard', N'Visa', N'Troy', N'Amex'))
);

CREATE TABLE dbo.fiyatlandirma (
    odeme_id INT NOT NULL,
    kart_no CHAR(16) NOT NULL,
    islem_zamani DATETIME2(0) NOT NULL
        CONSTRAINT DF_fiyatlandirma_zaman DEFAULT SYSDATETIME(),
    toplam_fiyat DECIMAL(10, 2) NOT NULL,
    banka_onay_kodu VARCHAR(20) NOT NULL,
    CONSTRAINT PK_fiyatlandirma PRIMARY KEY (odeme_id),
    CONSTRAINT FK_fiyatlandirma_kart FOREIGN KEY (kart_no) REFERENCES dbo.kart(kart_no),
    CONSTRAINT UQ_fiyatlandirma_onay_kodu UNIQUE (banka_onay_kodu),
    CONSTRAINT CK_fiyatlandirma_fiyat CHECK (toplam_fiyat >= 0)
);

CREATE TABLE dbo.rezervasyon (
    PNR CHAR(6) NOT NULL,
    rezervasyon_zamani DATETIME2(0) NOT NULL
        CONSTRAINT DF_rezervasyon_zaman DEFAULT SYSDATETIME(),
    rezervasyon_durumu VARCHAR(20) NOT NULL
        CONSTRAINT DF_rezervasyon_durumu DEFAULT 'ACTIVE',
    CONSTRAINT PK_rezervasyon PRIMARY KEY (PNR),
    CONSTRAINT CK_rezervasyon_durumu CHECK (rezervasyon_durumu IN ('ACTIVE', 'CANCELLED', 'REFUNDED', 'COMPLETED'))
);

CREATE TABLE dbo.kisisel_bilgiler (
    kimlik_no CHAR(11) NOT NULL,
    ad NVARCHAR(50) NOT NULL,
    soyad NVARCHAR(50) NOT NULL,
    dogum_tarihi DATE NOT NULL,
    cinsiyet VARCHAR(10) NOT NULL,
    uyruk CHAR(3) NOT NULL
        CONSTRAINT DF_kisisel_bilgiler_uyruk DEFAULT 'TUR',
    eposta VARCHAR(100) NOT NULL,
    telefon_no VARCHAR(15) NOT NULL,
    CONSTRAINT PK_kisisel_bilgiler PRIMARY KEY (kimlik_no),
    CONSTRAINT UQ_kisisel_bilgiler_eposta UNIQUE (eposta),
    CONSTRAINT UQ_kisisel_bilgiler_telefon UNIQUE (telefon_no),
    CONSTRAINT CK_kisisel_bilgiler_cinsiyet CHECK (cinsiyet IN ('MALE', 'FEMALE'))
);

CREATE TABLE dbo.sadakat_uyeleri (
    uye_no INT NOT NULL,
    statu_seviyesi VARCHAR(20) NOT NULL
        CONSTRAINT DF_sadakat_statu DEFAULT 'CLASSIC',
    CONSTRAINT PK_sadakat_uyeleri PRIMARY KEY (uye_no),
    CONSTRAINT CK_sadakat_statu CHECK (statu_seviyesi IN ('CLASSIC', 'ELITE', 'ELITE PLUS'))
);

CREATE TABLE dbo.yolcu_bilgileri (
    yolcu_id INT NOT NULL,
    kimlik_no CHAR(11) NOT NULL,
    yolcu_tipi VARCHAR(5) NOT NULL
        CONSTRAINT DF_yolcu_tipi DEFAULT 'ADT',
    uye_no INT NULL,
    CONSTRAINT PK_yolcu_bilgileri PRIMARY KEY (yolcu_id),
    CONSTRAINT UQ_yolcu_kimlik UNIQUE (kimlik_no),
    CONSTRAINT FK_yolcu_kisisel_bilgiler FOREIGN KEY (kimlik_no) REFERENCES dbo.kisisel_bilgiler(kimlik_no),
    CONSTRAINT FK_yolcu_sadakat_uyeleri FOREIGN KEY (uye_no) REFERENCES dbo.sadakat_uyeleri(uye_no),
    CONSTRAINT CK_yolcu_tipi CHECK (yolcu_tipi IN ('ADT', 'CHD', 'INF', 'INS', 'STU', 'SRC', 'MIL'))
);

CREATE TABLE dbo.ucus_bilgileri (
    ucus_no VARCHAR(10) NOT NULL,
    kuyruk_kodu VARCHAR(10) NOT NULL,
    kalkis_havalimani_kod CHAR(3) NOT NULL,
    varis_havalimani_kod CHAR(3) NOT NULL,
    kalkis_terminal VARCHAR(10) NULL,
    varis_terminal VARCHAR(10) NULL,
    kalkis_kapi VARCHAR(10) NULL,
    varis_kapi VARCHAR(10) NULL,
    planlanan_kalkis DATETIME2(0) NOT NULL,
    planlanan_varis DATETIME2(0) NOT NULL,
    gercek_kalkis DATETIME2(0) NULL,
    gercek_varis DATETIME2(0) NULL,
    mesafe_km INT NOT NULL,
    ucus_durumu VARCHAR(20) NOT NULL
        CONSTRAINT DF_ucus_durumu DEFAULT 'SCHEDULED',
    CONSTRAINT PK_ucus_bilgileri PRIMARY KEY (ucus_no),
    CONSTRAINT FK_ucus_ucak FOREIGN KEY (kuyruk_kodu) REFERENCES dbo.ucak(kuyruk_kodu),
    CONSTRAINT FK_ucus_kalkis_havalimani FOREIGN KEY (kalkis_havalimani_kod) REFERENCES dbo.havalimani(havalimani_kod),
    CONSTRAINT FK_ucus_varis_havalimani FOREIGN KEY (varis_havalimani_kod) REFERENCES dbo.havalimani(havalimani_kod),
    CONSTRAINT CK_ucus_mesafe CHECK (mesafe_km > 0),
    CONSTRAINT CK_ucus_farkli_havalimani CHECK (kalkis_havalimani_kod <> varis_havalimani_kod),
    CONSTRAINT CK_ucus_planlanan_zaman CHECK (planlanan_varis > planlanan_kalkis),
    CONSTRAINT CK_ucus_durumu CHECK (ucus_durumu IN ('SCHEDULED', 'BOARDING', 'DEPARTED', 'LANDED', 'CANCELLED'))
);

CREATE TABLE dbo.pasaport (
    pasaport_no VARCHAR(20) NOT NULL,
    yolcu_id INT NOT NULL,
    belgeyi_veren_ulke CHAR(3) NOT NULL,
    belge_son_gecerlilik_tarihi DATE NOT NULL,
    pasaport_turu NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_pasaport PRIMARY KEY (pasaport_no),
    CONSTRAINT FK_pasaport_yolcu FOREIGN KEY (yolcu_id) REFERENCES dbo.yolcu_bilgileri(yolcu_id),
    CONSTRAINT CK_pasaport_turu CHECK (pasaport_turu IN (N'Bordo', N'Yeşil', N'Gri', N'Siyah')),
    CONSTRAINT CK_pasaport_gecerlilik CHECK (belge_son_gecerlilik_tarihi >= '2025-01-01')
);

CREATE TABLE dbo.bagaj (
    bagaj_etiket_no INT NOT NULL,
    yolcu_id INT NOT NULL,
    bagaj_agirligi DECIMAL(5, 2) NOT NULL,
    bagaj_yeri NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_bagaj PRIMARY KEY (bagaj_etiket_no),
    CONSTRAINT FK_bagaj_yolcu FOREIGN KEY (yolcu_id) REFERENCES dbo.yolcu_bilgileri(yolcu_id),
    CONSTRAINT CK_bagaj_agirlik CHECK (bagaj_agirligi > 0 AND bagaj_agirligi <= 50),
    CONSTRAINT CK_bagaj_yeri CHECK (bagaj_yeri IN (N'Kabin', N'Uçak Altı'))
);

CREATE TABLE dbo.bilet_bilgileri (
    bilet_no CHAR(13) NOT NULL,
    PNR CHAR(6) NOT NULL,
    bilet_status VARCHAR(20) NOT NULL
        CONSTRAINT DF_bilet_status DEFAULT 'OPEN',
    bilet_kesilme_saati DATETIME2(0) NOT NULL
        CONSTRAINT DF_bilet_kesilme_saati DEFAULT SYSDATETIME(),
    iade_edilebilir_mi BIT NOT NULL
        CONSTRAINT DF_bilet_iade DEFAULT 0,
    degistirilebilir_mi BIT NOT NULL
        CONSTRAINT DF_bilet_degisim DEFAULT 1,
    ucus_no VARCHAR(10) NOT NULL,
    koltuk_no VARCHAR(5) NOT NULL,
    odeme_id INT NOT NULL,
    kabin_id INT NOT NULL,
    yolcu_id INT NOT NULL,
    CONSTRAINT PK_bilet_bilgileri PRIMARY KEY (bilet_no),
    CONSTRAINT FK_bilet_rezervasyon FOREIGN KEY (PNR) REFERENCES dbo.rezervasyon(PNR),
    CONSTRAINT FK_bilet_ucus FOREIGN KEY (ucus_no) REFERENCES dbo.ucus_bilgileri(ucus_no),
    CONSTRAINT FK_bilet_koltuk FOREIGN KEY (koltuk_no) REFERENCES dbo.koltuk(koltuk_no),
    CONSTRAINT FK_bilet_fiyatlandirma FOREIGN KEY (odeme_id) REFERENCES dbo.fiyatlandirma(odeme_id),
    CONSTRAINT FK_bilet_kabin FOREIGN KEY (kabin_id) REFERENCES dbo.kabin(kabin_id),
    CONSTRAINT FK_bilet_yolcu FOREIGN KEY (yolcu_id) REFERENCES dbo.yolcu_bilgileri(yolcu_id),
    CONSTRAINT CK_bilet_status CHECK (bilet_status IN ('OPEN', 'USED', 'CANCELLED', 'REFUNDED', 'EXCHANGED'))
);

CREATE TABLE dbo.check_in (
    bilet_no CHAR(13) NOT NULL,
    check_in_durumu BIT NOT NULL
        CONSTRAINT DF_check_in_durumu DEFAULT 0,
    check_in_zamani DATETIME2(0) NULL,
    CONSTRAINT PK_check_in PRIMARY KEY (bilet_no),
    CONSTRAINT FK_check_in_bilet FOREIGN KEY (bilet_no) REFERENCES dbo.bilet_bilgileri(bilet_no)
);

CREATE TABLE dbo.binis_karti_verileri (
    bilet_no CHAR(13) NOT NULL,
    binis_sirasi_no INT NOT NULL,
    binis_saati DATETIME2(0) NOT NULL,
    binis_grubu NVARCHAR(20) NOT NULL,
    yolcu_id INT NOT NULL,
    CONSTRAINT PK_binis_karti PRIMARY KEY (bilet_no),
    CONSTRAINT FK_binis_karti_bilet FOREIGN KEY (bilet_no) REFERENCES dbo.bilet_bilgileri(bilet_no),
    CONSTRAINT FK_binis_karti_yolcu FOREIGN KEY (yolcu_id) REFERENCES dbo.yolcu_bilgileri(yolcu_id),
    CONSTRAINT CK_binis_sirasi CHECK (binis_sirasi_no > 0)
);

CREATE TABLE dbo.ozel_servis_istekleri (
    bilet_no CHAR(13) NOT NULL,
    tekerlekli_sandalye BIT NOT NULL CONSTRAINT DF_ozel_tekerlekli DEFAULT 0,
    vejetaryen_yemek BIT NOT NULL CONSTRAINT DF_ozel_vejetaryen DEFAULT 0,
    helal_yemek BIT NOT NULL CONSTRAINT DF_ozel_helal DEFAULT 0,
    refakatsiz_cocuk_yolcu BIT NOT NULL CONSTRAINT DF_ozel_refakatsiz DEFAULT 0,
    kabin_ici_evcilhayvan BIT NOT NULL CONSTRAINT DF_ozel_kabin_hayvan DEFAULT 0,
    kargo_bolumunde_evcilhayvan BIT NOT NULL CONSTRAINT DF_ozel_kargo_hayvan DEFAULT 0,
    CONSTRAINT PK_ozel_servis PRIMARY KEY (bilet_no),
    CONSTRAINT FK_ozel_servis_bilet FOREIGN KEY (bilet_no) REFERENCES dbo.bilet_bilgileri(bilet_no)
);
GO

-- ============================================================================
-- 2. ÖRNEK VERİLERİN EKLENMESİ (DML)
-- ============================================================================

INSERT INTO dbo.havalimani (havalimani_kod, havalimani_ad) VALUES
('SAW', N'Sabiha Gökçen Havalimanı'),
('IST', N'İstanbul Havalimanı'),
('ESB', N'Esenboğa Havalimanı'),
('LHR', N'Heathrow Havalimanı'),
('ADB', N'Adnan Menderes Havalimanı');

INSERT INTO dbo.ucak (kuyruk_kodu, ucak_tipi_kodu, havayolu_kod, havayolu_ad) VALUES
('TC-NCN', 'A320N', 'PC', N'Pegasus'),
('TC-JJI', 'B77W', 'TK', N'Türk Havayolları'),
('TC-LGA', 'A359', 'TK', N'Türk Havayolları');

INSERT INTO dbo.kabin (kabin_id, kabin_sinifi, rbd_kod, paket_adi, koltuk_kapasite) VALUES
(1, N'Business', 'C', N'Business Flex', 49),
(2, N'Ekonomi', 'Y', N'Süper Eko', 180),
(3, N'Ekonomi', 'M', N'Avantaj Paket', 120);

INSERT INTO dbo.koltuk (koltuk_no, kabin_id, koltuk_hiza, koltuk_secim_durumu) VALUES
('23E', 2, N'Orta', N'Check-in Ataması'),
('2A', 1, N'Cam Kenarı', N'Ücretli Seçim'),
('14C', 3, N'Koridor', N'Ücretli Seçim');

INSERT INTO dbo.kart (kart_no, kart_tipi) VALUES
('4543123456789012', N'Mastercard'),
('5406987654321098', N'Troy'),
('4111222233334444', N'Visa');

INSERT INTO dbo.kisisel_bilgiler (kimlik_no, ad, soyad, dogum_tarihi, cinsiyet, uyruk, eposta, telefon_no) VALUES
('123****8901', N'Fatih', N'Seven', '1996-04-18', 'MALE', 'TUR', 'fatih.seven@example.com', '905321112233'),
('362****1175', N'Fatma', N'Hocaoğlu', '2001-11-03', 'FEMALE', 'TUR', 'fatmahocaoglu@example.com', '905554443322'),
('489****6520', N'Ahmet', N'Yılmaz', '1988-07-25', 'MALE', 'TUR', 'ahmet.yilmaz@example.com', '905443332211');

INSERT INTO dbo.sadakat_uyeleri (uye_no, statu_seviyesi) VALUES
(123456, 'ELITE'),
(654321, 'CLASSIC');

INSERT INTO dbo.yolcu_bilgileri (yolcu_id, kimlik_no, yolcu_tipi, uye_no) VALUES
(1001, '123****8901', 'STU', NULL),
(1002, '362****1175', 'ADT', 123456),
(1003, '489****6520', 'ADT', 654321);

INSERT INTO dbo.pasaport (pasaport_no, yolcu_id, belgeyi_veren_ulke, belge_son_gecerlilik_tarihi, pasaport_turu) VALUES
('U18492037', 1001, 'TUR', '2031-05-14', N'Bordo'),
('P73920481', 1002, 'TUR', '2029-10-22', N'Yeşil'),
('U90215478', 1003, 'TUR', '2032-08-10', N'Bordo');

INSERT INTO dbo.bagaj (bagaj_etiket_no, yolcu_id, bagaj_agirligi, bagaj_yeri) VALUES
(101, 1001, 12.35, N'Uçak Altı'),
(102, 1002, 16.25, N'Kabin'),
(103, 1003, 22.50, N'Uçak Altı');

INSERT INTO dbo.ucus_bilgileri (
    ucus_no, kuyruk_kodu, kalkis_havalimani_kod, varis_havalimani_kod,
    kalkis_terminal, varis_terminal, kalkis_kapi, varis_kapi,
    planlanan_kalkis, planlanan_varis, gercek_kalkis, gercek_varis,
    mesafe_km, ucus_durumu
) VALUES
('PC2114', 'TC-NCN', 'SAW', 'ESB', 'D', 'D', '204', '102', '2026-11-30 06:30:00', '2026-11-30 07:35:00', '2026-11-30 06:35:00', '2026-11-30 07:40:00', 350, 'LANDED'),
('TK1951', 'TC-JJI', 'IST', 'LHR', 'I', '2', 'B12', 'A4', '2026-11-29 10:15:00', '2026-11-29 14:20:00', NULL, NULL, 2500, 'SCHEDULED'),
('TK2312', 'TC-LGA', 'IST', 'ADB', 'D', 'D', 'G05', '108', '2026-12-01 18:00:00', '2026-12-01 19:15:00', NULL, NULL, 330, 'SCHEDULED');

INSERT INTO dbo.rezervasyon (PNR, rezervasyon_zamani, rezervasyon_durumu) VALUES
('A4H8N3', '2026-11-26 08:30:33', 'ACTIVE'),
('M5B9Q1', '2026-11-20 14:20:02', 'REFUNDED'),
('K9T2W7', '2026-11-28 11:05:10', 'ACTIVE');

INSERT INTO dbo.fiyatlandirma (odeme_id, kart_no, islem_zamani, toplam_fiyat, banka_onay_kodu) VALUES
(101, '4543123456789012', '2026-11-26 08:30:33', 14850.00, '849201'),
(102, '5406987654321098', '2026-11-20 14:20:02', 2450.00, '310487'),
(103, '4111222233334444', '2026-11-28 11:05:10', 3750.00, '652910');

INSERT INTO dbo.bilet_bilgileri (
    bilet_no, PNR, bilet_status, bilet_kesilme_saati,
    iade_edilebilir_mi, degistirilebilir_mi,
    ucus_no, koltuk_no, odeme_id, kabin_id, yolcu_id
) VALUES
('2358401920411', 'A4H8N3', 'OPEN', '2026-11-26 09:16:53', 0, 1, 'PC2114', '23E', 101, 2, 1002),
('6245109832105', 'M5B9Q1', 'REFUNDED', '2026-11-20 14:40:12', 1, 1, 'TK1951', '2A', 102, 1, 1001),
('2359014567823', 'K9T2W7', 'OPEN', '2026-11-28 11:10:00', 1, 1, 'TK2312', '14C', 103, 3, 1003);

INSERT INTO dbo.check_in (bilet_no, check_in_durumu, check_in_zamani) VALUES
('2358401920411', 1, '2026-11-30 06:00:00'),
('6245109832105', 1, '2026-11-29 09:30:00'),
('2359014567823', 1, '2026-12-01 16:45:00');

INSERT INTO dbo.binis_karti_verileri (bilet_no, binis_sirasi_no, binis_saati, binis_grubu, yolcu_id) VALUES
('2358401920411', 13, '2026-11-30 06:15:00', N'Grup A', 1002),
('6245109832105', 42, '2026-11-29 09:45:00', N'Grup B', 1001),
('2359014567823', 27, '2026-12-01 17:30:00', N'Grup A', 1003);

INSERT INTO dbo.ozel_servis_istekleri (
    bilet_no, tekerlekli_sandalye, vejetaryen_yemek, helal_yemek,
    refakatsiz_cocuk_yolcu, kabin_ici_evcilhayvan, kargo_bolumunde_evcilhayvan
) VALUES
('2358401920411', 0, 0, 1, 0, 0, 0),
('6245109832105', 0, 1, 1, 0, 0, 0),
('2359014567823', 0, 0, 1, 0, 1, 0);
GO
