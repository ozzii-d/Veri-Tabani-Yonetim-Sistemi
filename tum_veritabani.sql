-- HavayoluYolcuYonetimDB.dbo.havalimani definition

-- Drop table

-- DROP TABLE HavayoluYolcuYonetimDB.dbo.havalimani;

CREATE TABLE HavayoluYolcuYonetimDB.dbo.havalimani (
	havalimani_kod char(3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	havalimani_ad nvarchar(150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	CONSTRAINT PK_havalimani PRIMARY KEY (havalimani_kod)
);


-- HavayoluYolcuYonetimDB.dbo.kabin definition

-- Drop table

-- DROP TABLE HavayoluYolcuYonetimDB.dbo.kabin;

CREATE TABLE HavayoluYolcuYonetimDB.dbo.kabin (
	kabin_id int NOT NULL,
	kabin_sinifi nvarchar(30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	rbd_kod char(1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	paket_adi nvarchar(50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	koltuk_kapasite int NOT NULL,
	CONSTRAINT PK_kabin PRIMARY KEY (kabin_id)
);
ALTER TABLE HavayoluYolcuYonetimDB.dbo.kabin WITH NOCHECK ADD CONSTRAINT CK_kabin_kapasite CHECK (([koltuk_kapasite]>(0)));


-- HavayoluYolcuYonetimDB.dbo.kart definition

-- Drop table

-- DROP TABLE HavayoluYolcuYonetimDB.dbo.kart;

CREATE TABLE HavayoluYolcuYonetimDB.dbo.kart (
	kart_no char(16) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	kart_tipi nvarchar(30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	CONSTRAINT PK_kart PRIMARY KEY (kart_no)
);
ALTER TABLE HavayoluYolcuYonetimDB.dbo.kart WITH NOCHECK ADD CONSTRAINT CK_kart_tipi CHECK (([kart_tipi]=N'Amex' OR [kart_tipi]=N'Troy' OR [kart_tipi]=N'Visa' OR [kart_tipi]=N'Mastercard'));


-- HavayoluYolcuYonetimDB.dbo.kisisel_bilgiler definition

-- Drop table

-- DROP TABLE HavayoluYolcuYonetimDB.dbo.kisisel_bilgiler;

CREATE TABLE HavayoluYolcuYonetimDB.dbo.kisisel_bilgiler (
	kimlik_no char(11) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	ad nvarchar(50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	soyad nvarchar(50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	dogum_tarihi date NOT NULL,
	cinsiyet varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	uyruk char(3) COLLATE SQL_Latin1_General_CP1_CI_AS DEFAULT 'TUR' NOT NULL,
	eposta varchar(100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	telefon_no varchar(15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	CONSTRAINT PK_kisisel_bilgiler PRIMARY KEY (kimlik_no),
	CONSTRAINT UQ_kisisel_bilgiler_eposta UNIQUE (eposta),
	CONSTRAINT UQ_kisisel_bilgiler_telefon UNIQUE (telefon_no)
);
ALTER TABLE HavayoluYolcuYonetimDB.dbo.kisisel_bilgiler WITH NOCHECK ADD CONSTRAINT CK_kisisel_bilgiler_cinsiyet CHECK (([cinsiyet]='FEMALE' OR [cinsiyet]='MALE'));


-- HavayoluYolcuYonetimDB.dbo.rezervasyon definition

-- Drop table

-- DROP TABLE HavayoluYolcuYonetimDB.dbo.rezervasyon;

CREATE TABLE HavayoluYolcuYonetimDB.dbo.rezervasyon (
	PNR char(6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	rezervasyon_zamani datetime2(0) DEFAULT sysdatetime() NOT NULL,
	rezervasyon_durumu varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS DEFAULT 'ACTIVE' NOT NULL,
	CONSTRAINT PK_rezervasyon PRIMARY KEY (PNR)
);
ALTER TABLE HavayoluYolcuYonetimDB.dbo.rezervasyon WITH NOCHECK ADD CONSTRAINT CK_rezervasyon_durumu CHECK (([rezervasyon_durumu]='COMPLETED' OR [rezervasyon_durumu]='REFUNDED' OR [rezervasyon_durumu]='CANCELLED' OR [rezervasyon_durumu]='ACTIVE'));


-- HavayoluYolcuYonetimDB.dbo.sadakat_uyeleri definition

-- Drop table

-- DROP TABLE HavayoluYolcuYonetimDB.dbo.sadakat_uyeleri;

CREATE TABLE HavayoluYolcuYonetimDB.dbo.sadakat_uyeleri (
	uye_no int NOT NULL,
	statu_seviyesi varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS DEFAULT 'CLASSIC' NOT NULL,
	CONSTRAINT PK_sadakat_uyeleri PRIMARY KEY (uye_no)
);
ALTER TABLE HavayoluYolcuYonetimDB.dbo.sadakat_uyeleri WITH NOCHECK ADD CONSTRAINT CK_sadakat_statu CHECK (([statu_seviyesi]='ELITE PLUS' OR [statu_seviyesi]='ELITE' OR [statu_seviyesi]='CLASSIC'));


-- HavayoluYolcuYonetimDB.dbo.ucak definition

-- Drop table

-- DROP TABLE HavayoluYolcuYonetimDB.dbo.ucak;

CREATE TABLE HavayoluYolcuYonetimDB.dbo.ucak (
	kuyruk_kodu varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	ucak_tipi_kodu varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	havayolu_kod char(2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	havayolu_ad nvarchar(100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	CONSTRAINT PK_ucak PRIMARY KEY (kuyruk_kodu)
);


-- HavayoluYolcuYonetimDB.dbo.fiyatlandirma definition

-- Drop table

-- DROP TABLE HavayoluYolcuYonetimDB.dbo.fiyatlandirma;

CREATE TABLE HavayoluYolcuYonetimDB.dbo.fiyatlandirma (
	odeme_id int NOT NULL,
	kart_no char(16) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	islem_zamani datetime2(0) DEFAULT sysdatetime() NOT NULL,
	toplam_fiyat decimal(10,2) NOT NULL,
	banka_onay_kodu varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	CONSTRAINT PK_fiyatlandirma PRIMARY KEY (odeme_id),
	CONSTRAINT UQ_fiyatlandirma_onay_kodu UNIQUE (banka_onay_kodu),
	CONSTRAINT FK_fiyatlandirma_kart FOREIGN KEY (kart_no) REFERENCES HavayoluYolcuYonetimDB.dbo.kart(kart_no)
);
ALTER TABLE HavayoluYolcuYonetimDB.dbo.fiyatlandirma WITH NOCHECK ADD CONSTRAINT CK_fiyatlandirma_fiyat CHECK (([toplam_fiyat]>=(0)));


-- HavayoluYolcuYonetimDB.dbo.koltuk definition

-- Drop table

-- DROP TABLE HavayoluYolcuYonetimDB.dbo.koltuk;

CREATE TABLE HavayoluYolcuYonetimDB.dbo.koltuk (
	koltuk_no varchar(5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	kabin_id int NOT NULL,
	koltuk_hiza nvarchar(30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	koltuk_secim_durumu nvarchar(50) COLLATE SQL_Latin1_General_CP1_CI_AS DEFAULT N'Check-in Ataması' NOT NULL,
	kuyruk_kodu varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	CONSTRAINT PK_koltuk PRIMARY KEY (koltuk_no),
	CONSTRAINT FK_koltuk_kabin FOREIGN KEY (kabin_id) REFERENCES HavayoluYolcuYonetimDB.dbo.kabin(kabin_id)
);
ALTER TABLE HavayoluYolcuYonetimDB.dbo.koltuk WITH NOCHECK ADD CONSTRAINT CK_koltuk_hiza CHECK (([koltuk_hiza]=N'Koridor' OR [koltuk_hiza]=N'Orta' OR [koltuk_hiza]=N'Cam Kenarı'));


-- HavayoluYolcuYonetimDB.dbo.ucus_bilgileri definition

-- Drop table

-- DROP TABLE HavayoluYolcuYonetimDB.dbo.ucus_bilgileri;

CREATE TABLE HavayoluYolcuYonetimDB.dbo.ucus_bilgileri (
	ucus_no varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	kuyruk_kodu varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	kalkis_havalimani_kod char(3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	varis_havalimani_kod char(3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	kalkis_terminal varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	varis_terminal varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	kalkis_kapi varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	varis_kapi varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	planlanan_kalkis datetime2(0) NOT NULL,
	planlanan_varis datetime2(0) NOT NULL,
	gercek_kalkis datetime2(0) NULL,
	gercek_varis datetime2(0) NULL,
	mesafe_km int NOT NULL,
	ucus_durumu varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS DEFAULT 'SCHEDULED' NOT NULL,
	CONSTRAINT PK_ucus_bilgileri PRIMARY KEY (ucus_no),
	CONSTRAINT FK_ucus_kalkis_havalimani FOREIGN KEY (kalkis_havalimani_kod) REFERENCES HavayoluYolcuYonetimDB.dbo.havalimani(havalimani_kod),
	CONSTRAINT FK_ucus_ucak FOREIGN KEY (kuyruk_kodu) REFERENCES HavayoluYolcuYonetimDB.dbo.ucak(kuyruk_kodu),
	CONSTRAINT FK_ucus_varis_havalimani FOREIGN KEY (varis_havalimani_kod) REFERENCES HavayoluYolcuYonetimDB.dbo.havalimani(havalimani_kod)
);
ALTER TABLE HavayoluYolcuYonetimDB.dbo.ucus_bilgileri WITH NOCHECK ADD CONSTRAINT CK_ucus_durumu CHECK (([ucus_durumu]='CANCELLED' OR [ucus_durumu]='LANDED' OR [ucus_durumu]='DEPARTED' OR [ucus_durumu]='BOARDING' OR [ucus_durumu]='SCHEDULED'));
ALTER TABLE HavayoluYolcuYonetimDB.dbo.ucus_bilgileri WITH NOCHECK ADD CONSTRAINT CK_ucus_mesafe CHECK (([mesafe_km]>(0)));
ALTER TABLE HavayoluYolcuYonetimDB.dbo.ucus_bilgileri WITH NOCHECK ADD CONSTRAINT CK_ucus_farkli_havalimani CHECK (([kalkis_havalimani_kod]<>[varis_havalimani_kod]));
ALTER TABLE HavayoluYolcuYonetimDB.dbo.ucus_bilgileri WITH NOCHECK ADD CONSTRAINT CK_ucus_planlanan_zaman CHECK (([planlanan_varis]>[planlanan_kalkis]));


-- HavayoluYolcuYonetimDB.dbo.yolcu_bilgileri definition

-- Drop table

-- DROP TABLE HavayoluYolcuYonetimDB.dbo.yolcu_bilgileri;

CREATE TABLE HavayoluYolcuYonetimDB.dbo.yolcu_bilgileri (
	yolcu_id int NOT NULL,
	kimlik_no char(11) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	yolcu_tipi varchar(5) COLLATE SQL_Latin1_General_CP1_CI_AS DEFAULT 'ADT' NOT NULL,
	uye_no int NULL,
	CONSTRAINT PK_yolcu_bilgileri PRIMARY KEY (yolcu_id),
	CONSTRAINT UQ_yolcu_kimlik UNIQUE (kimlik_no),
	CONSTRAINT FK_yolcu_kisisel_bilgiler FOREIGN KEY (kimlik_no) REFERENCES HavayoluYolcuYonetimDB.dbo.kisisel_bilgiler(kimlik_no),
	CONSTRAINT FK_yolcu_sadakat_uyeleri FOREIGN KEY (uye_no) REFERENCES HavayoluYolcuYonetimDB.dbo.sadakat_uyeleri(uye_no)
);
ALTER TABLE HavayoluYolcuYonetimDB.dbo.yolcu_bilgileri WITH NOCHECK ADD CONSTRAINT CK_yolcu_tipi CHECK (([yolcu_tipi]='MIL' OR [yolcu_tipi]='SRC' OR [yolcu_tipi]='STU' OR [yolcu_tipi]='INS' OR [yolcu_tipi]='INF' OR [yolcu_tipi]='CHD' OR [yolcu_tipi]='ADT'));


-- HavayoluYolcuYonetimDB.dbo.bagaj definition

-- Drop table

-- DROP TABLE HavayoluYolcuYonetimDB.dbo.bagaj;

CREATE TABLE HavayoluYolcuYonetimDB.dbo.bagaj (
	bagaj_etiket_no int NOT NULL,
	yolcu_id int NOT NULL,
	bagaj_agirligi decimal(5,2) NOT NULL,
	bagaj_yeri nvarchar(30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	CONSTRAINT PK_bagaj PRIMARY KEY (bagaj_etiket_no),
	CONSTRAINT FK_bagaj_yolcu FOREIGN KEY (yolcu_id) REFERENCES HavayoluYolcuYonetimDB.dbo.yolcu_bilgileri(yolcu_id)
);
ALTER TABLE HavayoluYolcuYonetimDB.dbo.bagaj WITH NOCHECK ADD CONSTRAINT CK_bagaj_agirlik CHECK (([bagaj_agirligi]>(0) AND [bagaj_agirligi]<=(50)));
ALTER TABLE HavayoluYolcuYonetimDB.dbo.bagaj WITH NOCHECK ADD CONSTRAINT CK_bagaj_yeri CHECK (([bagaj_yeri]=N'Uçak Altı' OR [bagaj_yeri]=N'Kabin'));


-- HavayoluYolcuYonetimDB.dbo.bilet_bilgileri definition

-- Drop table

-- DROP TABLE HavayoluYolcuYonetimDB.dbo.bilet_bilgileri;

CREATE TABLE HavayoluYolcuYonetimDB.dbo.bilet_bilgileri (
	bilet_no char(13) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	PNR char(6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	bilet_status varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS DEFAULT 'OPEN' NOT NULL,
	bilet_kesilme_saati datetime2(0) DEFAULT sysdatetime() NOT NULL,
	iade_edilebilir_mi bit DEFAULT 0 NOT NULL,
	degistirilebilir_mi bit DEFAULT 1 NOT NULL,
	ucus_no varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	koltuk_no varchar(5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	odeme_id int NOT NULL,
	kabin_id int NOT NULL,
	yolcu_id int NOT NULL,
	CONSTRAINT PK_bilet_bilgileri PRIMARY KEY (bilet_no),
	CONSTRAINT FK_bilet_fiyatlandirma FOREIGN KEY (odeme_id) REFERENCES HavayoluYolcuYonetimDB.dbo.fiyatlandirma(odeme_id),
	CONSTRAINT FK_bilet_kabin FOREIGN KEY (kabin_id) REFERENCES HavayoluYolcuYonetimDB.dbo.kabin(kabin_id),
	CONSTRAINT FK_bilet_koltuk FOREIGN KEY (koltuk_no) REFERENCES HavayoluYolcuYonetimDB.dbo.koltuk(koltuk_no),
	CONSTRAINT FK_bilet_rezervasyon FOREIGN KEY (PNR) REFERENCES HavayoluYolcuYonetimDB.dbo.rezervasyon(PNR),
	CONSTRAINT FK_bilet_ucus FOREIGN KEY (ucus_no) REFERENCES HavayoluYolcuYonetimDB.dbo.ucus_bilgileri(ucus_no),
	CONSTRAINT FK_bilet_yolcu FOREIGN KEY (yolcu_id) REFERENCES HavayoluYolcuYonetimDB.dbo.yolcu_bilgileri(yolcu_id)
);
ALTER TABLE HavayoluYolcuYonetimDB.dbo.bilet_bilgileri WITH NOCHECK ADD CONSTRAINT CK_bilet_status CHECK (([bilet_status]='EXCHANGED' OR [bilet_status]='REFUNDED' OR [bilet_status]='CANCELLED' OR [bilet_status]='USED' OR [bilet_status]='OPEN'));


-- HavayoluYolcuYonetimDB.dbo.binis_karti_verileri definition

-- Drop table

-- DROP TABLE HavayoluYolcuYonetimDB.dbo.binis_karti_verileri;

CREATE TABLE HavayoluYolcuYonetimDB.dbo.binis_karti_verileri (
	bilet_no char(13) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	binis_sirasi_no int NOT NULL,
	binis_saati datetime2(0) NOT NULL,
	binis_grubu nvarchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	yolcu_id int NOT NULL,
	CONSTRAINT PK_binis_karti PRIMARY KEY (bilet_no),
	CONSTRAINT FK_binis_karti_bilet FOREIGN KEY (bilet_no) REFERENCES HavayoluYolcuYonetimDB.dbo.bilet_bilgileri(bilet_no),
	CONSTRAINT FK_binis_karti_yolcu FOREIGN KEY (yolcu_id) REFERENCES HavayoluYolcuYonetimDB.dbo.yolcu_bilgileri(yolcu_id)
);
ALTER TABLE HavayoluYolcuYonetimDB.dbo.binis_karti_verileri WITH NOCHECK ADD CONSTRAINT CK_binis_sirasi CHECK (([binis_sirasi_no]>(0)));


-- HavayoluYolcuYonetimDB.dbo.check_in definition

-- Drop table

-- DROP TABLE HavayoluYolcuYonetimDB.dbo.check_in;

CREATE TABLE HavayoluYolcuYonetimDB.dbo.check_in (
	bilet_no char(13) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	check_in_durumu bit DEFAULT 0 NOT NULL,
	check_in_zamani datetime2(0) NULL,
	CONSTRAINT PK_check_in PRIMARY KEY (bilet_no),
	CONSTRAINT FK_check_in_bilet FOREIGN KEY (bilet_no) REFERENCES HavayoluYolcuYonetimDB.dbo.bilet_bilgileri(bilet_no)
);


-- HavayoluYolcuYonetimDB.dbo.ozel_servis_istekleri definition

-- Drop table

-- DROP TABLE HavayoluYolcuYonetimDB.dbo.ozel_servis_istekleri;

CREATE TABLE HavayoluYolcuYonetimDB.dbo.ozel_servis_istekleri (
	bilet_no char(13) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	tekerlekli_sandalye bit DEFAULT 0 NOT NULL,
	vejetaryen_yemek bit DEFAULT 0 NOT NULL,
	helal_yemek bit DEFAULT 0 NOT NULL,
	refakatsiz_cocuk_yolcu bit DEFAULT 0 NOT NULL,
	kabin_ici_evcilhayvan bit DEFAULT 0 NOT NULL,
	kargo_bolumunde_evcilhayvan bit DEFAULT 0 NOT NULL,
	CONSTRAINT PK_ozel_servis PRIMARY KEY (bilet_no),
	CONSTRAINT FK_ozel_servis_bilet FOREIGN KEY (bilet_no) REFERENCES HavayoluYolcuYonetimDB.dbo.bilet_bilgileri(bilet_no)
);


-- HavayoluYolcuYonetimDB.dbo.pasaport definition

-- Drop table

-- DROP TABLE HavayoluYolcuYonetimDB.dbo.pasaport;

CREATE TABLE HavayoluYolcuYonetimDB.dbo.pasaport (
	pasaport_no varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	yolcu_id int NOT NULL,
	belgeyi_veren_ulke char(3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	belge_son_gecerlilik_tarihi date NOT NULL,
	pasaport_turu nvarchar(30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	CONSTRAINT PK_pasaport PRIMARY KEY (pasaport_no),
	CONSTRAINT FK_pasaport_yolcu FOREIGN KEY (yolcu_id) REFERENCES HavayoluYolcuYonetimDB.dbo.yolcu_bilgileri(yolcu_id)
);
ALTER TABLE HavayoluYolcuYonetimDB.dbo.pasaport WITH NOCHECK ADD CONSTRAINT CK_pasaport_gecerlilik CHECK (([belge_son_gecerlilik_tarihi]>='2025-01-01'));
ALTER TABLE HavayoluYolcuYonetimDB.dbo.pasaport WITH NOCHECK ADD CONSTRAINT CK_pasaport_turu CHECK (([pasaport_turu]=N'Siyah' OR [pasaport_turu]=N'Gri' OR [pasaport_turu]=N'Yeşil' OR [pasaport_turu]=N'Bordo'));
INSERT INTO HavayoluYolcuYonetimDB.dbo.bagaj (bagaj_etiket_no,yolcu_id,bagaj_agirligi,bagaj_yeri) VALUES
	 (101,1001,12.35,N'Uçak Altı'),
	 (102,1002,16.25,N'Kabin'),
	 (103,1003,22.50,N'Uçak Altı');
INSERT INTO HavayoluYolcuYonetimDB.dbo.bilet_bilgileri (bilet_no,PNR,bilet_status,bilet_kesilme_saati,iade_edilebilir_mi,degistirilebilir_mi,ucus_no,koltuk_no,odeme_id,kabin_id,yolcu_id) VALUES
	 (N'2355335101498',N'ZGMCVA',N'OPEN',N'2026-12-16 19:10:20',1,1,N'TK2312',N'2A',104,1,1004),
	 (N'2358401920411',N'A4H8N3',N'OPEN',N'2026-11-26 09:16:53',0,1,N'PC2114',N'23E',101,2,1002),
	 (N'2359014567823',N'K9T2W7',N'OPEN',N'2026-11-28 11:10:00',1,1,N'TK2312',N'14C',103,3,1003);
INSERT INTO HavayoluYolcuYonetimDB.dbo.binis_karti_verileri (bilet_no,binis_sirasi_no,binis_saati,binis_grubu,yolcu_id) VALUES
	 (N'2355335101498',28,N'2026-12-01 17:30:00',N'Grup A',1004),
	 (N'2358401920411',13,N'2026-11-30 06:15:00',N'Grup A',1002),
	 (N'2359014567823',27,N'2026-12-01 17:30:00',N'Grup A',1003);
INSERT INTO HavayoluYolcuYonetimDB.dbo.check_in (bilet_no,check_in_durumu,check_in_zamani) VALUES
	 (N'2355335101498',0,NULL),
	 (N'2358401920411',1,N'2026-11-30 06:00:00'),
	 (N'2359014567823',1,N'2026-12-01 16:45:00');
INSERT INTO HavayoluYolcuYonetimDB.dbo.fiyatlandirma (odeme_id,kart_no,islem_zamani,toplam_fiyat,banka_onay_kodu) VALUES
	 (101,N'4543123456789012',N'2026-11-26 08:30:33',14850.00,N'849201'),
	 (102,N'5406987654321098',N'2026-11-20 14:20:02',2450.00,N'310487'),
	 (103,N'4111222233334444',N'2026-11-28 11:05:10',3750.00,N'652910'),
	 (104,N'1345678909765423',N'2026-12-16 19:10:20',3401.00,N'472735');
INSERT INTO HavayoluYolcuYonetimDB.dbo.havalimani (havalimani_kod,havalimani_ad) VALUES
	 (N'ADB',N'Adnan Menderes Havalimanı'),
	 (N'ESB',N'Esenboğa Havalimanı'),
	 (N'IST',N'İstanbul Havalimanı'),
	 (N'LHR',N'Heathrow Havalimanı'),
	 (N'SAW',N'Sabiha Gökçen Havalimanı');
INSERT INTO HavayoluYolcuYonetimDB.dbo.kabin (kabin_id,kabin_sinifi,rbd_kod,paket_adi,koltuk_kapasite) VALUES
	 (1,N'Business',N'C',N'Business Flex',49),
	 (2,N'Ekonomi',N'Y',N'Süper Eko',180),
	 (3,N'Ekonomi',N'M',N'Avantaj Paket',120);
INSERT INTO HavayoluYolcuYonetimDB.dbo.kart (kart_no,kart_tipi) VALUES
	 (N'1345678909765423',N'Mastercard'),
	 (N'4111222233334444',N'Visa'),
	 (N'4543123456789012',N'Mastercard'),
	 (N'5406987654321098',N'Troy');
INSERT INTO HavayoluYolcuYonetimDB.dbo.kisisel_bilgiler (kimlik_no,ad,soyad,dogum_tarihi,cinsiyet,uyruk,eposta,telefon_no) VALUES
	 (N'123****8901',N'Fatih',N'Seven',N'1996-04-18',N'MALE',N'TUR',N'fatih.seven@example.com',N'905321112233'),
	 (N'12345678910',N'ozi1',N'deneme',N'2006-11-30',N'MALE',N'TUR',N'ozi1deneme@gmail.com',N'5314262213'),
	 (N'362****1175',N'Fatma',N'Hocaoğlu',N'2001-11-03',N'FEMALE',N'TUR',N'fatmahocaoglu@example.com',N'905554443322'),
	 (N'489****6520',N'Ahmet',N'Yılmaz',N'1988-07-25',N'MALE',N'TUR',N'ahmet.yilmaz@example.com',N'905443332211');
INSERT INTO HavayoluYolcuYonetimDB.dbo.koltuk (koltuk_no,kabin_id,koltuk_hiza,koltuk_secim_durumu,kuyruk_kodu) VALUES
	 (N'14C',3,N'Koridor',N'Ücretli Seçim',N'TC-JJI'),
	 (N'23E',2,N'Orta',N'Check-in Ataması',N'TC-LGA'),
	 (N'2A',1,N'Cam Kenarı',N'Ücretli Seçim',N'TC-NCN');
INSERT INTO HavayoluYolcuYonetimDB.dbo.ozel_servis_istekleri (bilet_no,tekerlekli_sandalye,vejetaryen_yemek,helal_yemek,refakatsiz_cocuk_yolcu,kabin_ici_evcilhayvan,kargo_bolumunde_evcilhayvan) VALUES
	 (N'2355335101498',0,0,1,0,0,0),
	 (N'2358401920411',0,0,1,0,0,0),
	 (N'2359014567823',0,0,1,0,1,0);
INSERT INTO HavayoluYolcuYonetimDB.dbo.pasaport (pasaport_no,yolcu_id,belgeyi_veren_ulke,belge_son_gecerlilik_tarihi,pasaport_turu) VALUES
	 (N'P73920481',1002,N'TUR',N'2029-10-22',N'Yeşil'),
	 (N'U18492037',1001,N'TUR',N'2031-05-14',N'Bordo'),
	 (N'U90215478',1003,N'TUR',N'2032-08-10',N'Bordo');
INSERT INTO HavayoluYolcuYonetimDB.dbo.rezervasyon (PNR,rezervasyon_zamani,rezervasyon_durumu) VALUES
	 (N'A4H8N3',N'2026-11-26 08:30:33',N'ACTIVE'),
	 (N'K9T2W7',N'2026-11-28 11:05:10',N'ACTIVE'),
	 (N'M5B9Q1',N'2026-11-20 14:20:02',N'REFUNDED'),
	 (N'ZGMCVA',N'2026-12-16 19:10:20',N'ACTIVE');
INSERT INTO HavayoluYolcuYonetimDB.dbo.sadakat_uyeleri (uye_no,statu_seviyesi) VALUES
	 (123456,N'ELITE'),
	 (654321,N'CLASSIC'),
	 (654322,N'CLASSIC');
INSERT INTO HavayoluYolcuYonetimDB.dbo.ucak (kuyruk_kodu,ucak_tipi_kodu,havayolu_kod,havayolu_ad) VALUES
	 (N'TC-JJI',N'B77W',N'TK',N'Türk Havayolları'),
	 (N'TC-LGA',N'A359',N'TK',N'Türk Havayolları'),
	 (N'TC-NCN',N'A320N',N'PC',N'Pegasus');
INSERT INTO HavayoluYolcuYonetimDB.dbo.ucus_bilgileri (ucus_no,kuyruk_kodu,kalkis_havalimani_kod,varis_havalimani_kod,kalkis_terminal,varis_terminal,kalkis_kapi,varis_kapi,planlanan_kalkis,planlanan_varis,gercek_kalkis,gercek_varis,mesafe_km,ucus_durumu) VALUES
	 (N'PC2114',N'TC-NCN',N'SAW',N'ESB',N'D',N'D',N'204',N'102',N'2026-11-30 06:30:00',N'2026-11-30 07:35:00',N'2026-11-30 06:35:00',N'2026-11-30 07:40:00',350,N'LANDED'),
	 (N'TK1951',N'TC-JJI',N'IST',N'LHR',N'I',N'2',N'B12',N'A4',N'2026-11-29 10:15:00',N'2026-11-29 14:20:00',NULL,NULL,2500,N'SCHEDULED'),
	 (N'TK2312',N'TC-LGA',N'IST',N'ADB',N'D',N'D',N'G05',N'108',N'2026-12-01 18:00:00',N'2026-12-01 19:15:00',NULL,NULL,330,N'SCHEDULED');
INSERT INTO HavayoluYolcuYonetimDB.dbo.yolcu_bilgileri (yolcu_id,kimlik_no,yolcu_tipi,uye_no) VALUES
	 (1001,N'123****8901',N'STU',NULL),
	 (1002,N'362****1175',N'ADT',123456),
	 (1003,N'489****6520',N'ADT',654321),
	 (1004,N'12345678910',N'ADT',654322);
