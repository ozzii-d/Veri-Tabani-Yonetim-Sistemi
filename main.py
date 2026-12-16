from datetime import date, datetime, timedelta
from decimal import Decimal
from pathlib import Path
import random
import string

import pyodbc
from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse
from pydantic import BaseModel, Field

# ================= VERİTABANI AYARLARI =================
import os
from dotenv import load_dotenv

load_dotenv()

SERVER_NAME = os.getenv("DB_SERVER", "localhost,1433")
DATABASE_NAME = os.getenv("DB_NAME", "HavayoluYolcuYonetimDB")
DB_USER = os.getenv("DB_USER", "kullanici")
DB_PASSWORD = os.getenv("DB_PASSWORD", "VTYS_Proje123!")
DB_TRUSTED_CONNECTION = os.getenv("DB_TRUSTED_CONNECTION", "").strip().lower() in (
    "1",
    "true",
    "yes",
)
# =======================================================

app = FastAPI(title="Havayolu Yolcu Yönetim Sistemi")
BASE_DIR = Path(__file__).resolve().parent

TABLES = [
    "bilet_bilgileri",
    "rezervasyon",
    "yolcu_bilgileri",
    "sadakat_uyeleri",
    "kisisel_bilgiler",
    "pasaport",
    "bagaj",
    "check_in",
    "binis_karti_verileri",
    "ozel_servis_istekleri",
    "ucus_bilgileri",
    "ucak",
    "havalimani",
    "kabin",
    "koltuk",
    "fiyatlandirma",
    "kart",
]


def build_conn_str() -> str:
    """Bilgisayarda yüklü SQL Server ODBC sürücüsünü otomatik seçer."""
    installed = pyodbc.drivers()
    for drv in (
        "ODBC Driver 18 for SQL Server",
        "ODBC Driver 17 for SQL Server",
        "SQL Server",
    ):
        if drv in installed:
            extra = "TrustServerCertificate=yes;" if "18" in drv else ""
            auth = (
                "Trusted_Connection=yes;"
                if DB_TRUSTED_CONNECTION
                else f"UID={DB_USER};PWD={DB_PASSWORD};"
            )
            return (
                f"DRIVER={{{drv}}};"
                f"SERVER={SERVER_NAME};"
                f"DATABASE={DATABASE_NAME};"
                f"{auth}"
                f"{extra}"
            )
    raise RuntimeError(
        f"SQL Server ODBC sürücüsü bulunamadı. Yüklü sürücüler: {installed}"
    )


CONN_STR = build_conn_str()


def serialize(val):
    """SQL Server veri tiplerini HTML/JS tarafının beklediği JSON formatına çevirir."""
    if val is None:
        return None
    if isinstance(val, Decimal):
        return float(val)
    if isinstance(val, datetime):
        return val.strftime("%Y-%m-%d %H:%M:%S")
    if isinstance(val, date):
        return val.strftime("%Y-%m-%d")
    if isinstance(val, str):
        return val.strip()
    return val


@app.get("/misafir_girisi.css", include_in_schema=False)
def misafir_girisi_css():
    return FileResponse(BASE_DIR / "misafir_girisi.css", media_type="text/css")


@app.get("/misafir_girisi.js", include_in_schema=False)
def misafir_girisi_js():
    return FileResponse(BASE_DIR / "misafir_girisi.js", media_type="application/javascript")

@app.get("/", include_in_schema=False)
def anasayfa():
    """Aynı klasördeki HTML arayüzünü sunar."""
    return FileResponse(BASE_DIR / "ucus_sistemi.html")

@app.get("/misafir_girisi.html", include_in_schema=False)
def misafir_girisi_sayfasi():
    """Misafir girişi HTML arayüzünü sunar."""
    return FileResponse(BASE_DIR / "misafir_girisi.html")

@app.get("/ucus_sistemi.html", include_in_schema=False)
def ucus_sistemi_sayfasi():
    return FileResponse(BASE_DIR / "ucus_sistemi.html")

@app.get("/odeme.html", include_in_schema=False)
def odeme_sayfasi():
    """Ödeme HTML arayüzünü sunar."""
    return FileResponse(BASE_DIR / "odeme.html")

@app.get("/odeme_css.css", include_in_schema=False)
def odeme_css():
    return FileResponse(BASE_DIR / "odeme_css.css", media_type="text/css")

@app.get("/odeme_js.js", include_in_schema=False)
def odeme_js():
    return FileResponse(BASE_DIR / "odeme_js.js", media_type="application/javascript")

@app.get("/api/db")
def tum_verileri_getir():
    """Veritabanındaki 17 tabloyu okuyup arayüzün beklediği {c, r} formatında döndürür."""
    sonuc = {}
    try:
        with pyodbc.connect(CONN_STR) as conn:
            cur = conn.cursor()
            for tablo in TABLES:
                cur.execute(f"SELECT * FROM dbo.{tablo}")
                sutunlar = [col[0] for col in cur.description]
                satirlar = [[serialize(v) for v in row] for row in cur.fetchall()]
                sonuc[tablo] = {"c": sutunlar, "r": satirlar}
        return sonuc
    except pyodbc.Error as hata:
        raise HTTPException(
            status_code=500, detail=f"Veritabanı bağlantı hatası: {hata}"
        )


@app.get("/api/tablolar/{tablo_adi}")
def tek_tablo_getir(tablo_adi: str):
    """Tek bir tabloyu JSON listesi olarak döndürür (/docs üzerinden test için)."""
    if tablo_adi not in TABLES:
        raise HTTPException(status_code=404, detail="Geçersiz tablo adı.")
    try:
        with pyodbc.connect(CONN_STR) as conn:
            cur = conn.cursor()
            cur.execute(f"SELECT * FROM dbo.{tablo_adi}")
            sutunlar = [col[0] for col in cur.description]
            return [
                dict(zip(sutunlar, (serialize(v) for v in row)))
                for row in cur.fetchall()
            ]
    except pyodbc.Error as hata:
        raise HTTPException(
            status_code=500, detail=f"Veritabanı bağlantı hatası: {hata}"
        )


class KisiselBilgilerIn(BaseModel):
    kimlik_no: str = Field(..., min_length=11, max_length=11)
    ad: str = Field(..., min_length=1, max_length=50)
    soyad: str = Field(..., min_length=1, max_length=50)
    dogum_tarihi: date
    cinsiyet: str
    uyruk: str = Field(..., min_length=3, max_length=3)
    eposta: str = Field(..., min_length=3, max_length=100)
    telefon_no: str = Field(..., min_length=10, max_length=15)


class PasaportIn(BaseModel):
    pasaport_no: str = Field(..., min_length=5, max_length=20)
    belgeyi_veren_ulke: str = Field(..., min_length=3, max_length=3)
    belge_son_gecerlilik_tarihi: date
    pasaport_turu: str


class BagajIn(BaseModel):
    bagaj_agirligi: float = Field(..., gt=0, le=50)
    bagaj_yeri: str


class KartIn(BaseModel):
    kart_no: str = Field(..., min_length=16, max_length=16)
    kart_tipi: str


class OdemeTamamlaIn(BaseModel):
    ucus_no: str
    kabin_id: int
    koltuk_no: str
    toplam_fiyat: float = Field(..., ge=0)
    kisisel: KisiselBilgilerIn
    pasaport: PasaportIn | None = None
    bagaj: BagajIn | None = None
    ozel_servisler: list[str] = Field(default_factory=list)
    kart: KartIn


def _yeni_pnr_uret(cur) -> str:
    karakterler = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
    for _ in range(50):
        pnr = "".join(random.choices(karakterler, k=6))
        cur.execute("SELECT 1 FROM dbo.rezervasyon WHERE PNR = ?", (pnr,))
        if cur.fetchone() is None:
            return pnr
    raise RuntimeError("Benzersiz PNR üretilemedi.")


def _yeni_bilet_no_uret(cur) -> str:
    for _ in range(50):
        bilet_no = "235" + "".join(random.choices(string.digits, k=10))
        cur.execute("SELECT 1 FROM dbo.bilet_bilgileri WHERE bilet_no = ?", (bilet_no,))
        if cur.fetchone() is None:
            return bilet_no
    raise RuntimeError("Benzersiz bilet numarası üretilemedi.")


def _yeni_banka_onay_kodu_uret(cur) -> str:
    for _ in range(50):
        kod = str(random.randint(100000, 999999))
        cur.execute(
            "SELECT 1 FROM dbo.fiyatlandirma WHERE banka_onay_kodu = ?", (kod,)
        )
        if cur.fetchone() is None:
            return kod
    raise RuntimeError("Benzersiz banka onay kodu üretilemedi.")


def _yolcu_tipi_hesapla(dogum_tarihi: date) -> str:
    bugun = date.today()
    yas = (
        bugun.year
        - dogum_tarihi.year
        - ((bugun.month, bugun.day) < (dogum_tarihi.month, dogum_tarihi.day))
    )
    if yas < 2:
        return "INF"
    if yas < 12:
        return "CHD"
    if yas >= 65:
        return "SRC"
    return "ADT"


@app.post("/api/odeme-tamamla")
def odeme_tamamla(payload: OdemeTamamlaIn):
    """Başarılı ödeme sonrası bilet, yolcu, sadakat üyeliği ve ilgili kayıtları veritabanına ekler."""
    now = datetime.now().replace(microsecond=0)

    try:
        with pyodbc.connect(CONN_STR, autocommit=False) as conn:
            cur = conn.cursor()

            # 1. Uçuş ve koltuk uygunluk kontrolü
            cur.execute(
                "SELECT planlanan_kalkis FROM dbo.ucus_bilgileri WHERE ucus_no = ?",
                (payload.ucus_no,),
            )
            ucus_row = cur.fetchone()
            if ucus_row is None:
                raise HTTPException(status_code=404, detail="Seçilen uçuş bulunamadı.")
            planlanan_kalkis = ucus_row[0]

            cur.execute(
                """
                SELECT 1 FROM dbo.bilet_bilgileri
                WHERE ucus_no = ? AND koltuk_no = ?
                  AND bilet_status NOT IN ('CANCELLED', 'REFUNDED')
                """,
                (payload.ucus_no, payload.koltuk_no),
            )
            if cur.fetchone() is not None:
                raise HTTPException(
                    status_code=409,
                    detail="Seçilen koltuk bu uçuş için az önce doldu. Lütfen başka bir koltuk seçin.",
                )

            # 2. Kişisel bilgiler + Sadakat üyesi (admin tarafı için otomatik) + Yolcu bilgileri
            cur.execute(
                "SELECT yolcu_id, uye_no FROM dbo.yolcu_bilgileri WHERE kimlik_no = ?",
                (payload.kisisel.kimlik_no,),
            )
            mevcut_yolcu = cur.fetchone()

            if mevcut_yolcu is None:
                cur.execute(
                    "SELECT 1 FROM dbo.kisisel_bilgiler WHERE kimlik_no = ?",
                    (payload.kisisel.kimlik_no,),
                )
                if cur.fetchone() is None:
                    cur.execute(
                        """
                        INSERT INTO dbo.kisisel_bilgiler
                            (kimlik_no, ad, soyad, dogum_tarihi, cinsiyet, uyruk, eposta, telefon_no)
                        VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                        """,
                        (
                            payload.kisisel.kimlik_no,
                            payload.kisisel.ad,
                            payload.kisisel.soyad,
                            payload.kisisel.dogum_tarihi,
                            payload.kisisel.cinsiyet,
                            payload.kisisel.uyruk.upper(),
                            payload.kisisel.eposta,
                            payload.kisisel.telefon_no,
                        ),
                    )

                cur.execute("SELECT ISNULL(MAX(uye_no), 100000) + 1 FROM dbo.sadakat_uyeleri")
                uye_no = int(cur.fetchone()[0])
                cur.execute(
                    "INSERT INTO dbo.sadakat_uyeleri (uye_no, statu_seviyesi) VALUES (?, 'CLASSIC')",
                    (uye_no,),
                )

                cur.execute("SELECT ISNULL(MAX(yolcu_id), 1000) + 1 FROM dbo.yolcu_bilgileri")
                yolcu_id = int(cur.fetchone()[0])
                yolcu_tipi = _yolcu_tipi_hesapla(payload.kisisel.dogum_tarihi)
                cur.execute(
                    """
                    INSERT INTO dbo.yolcu_bilgileri (yolcu_id, kimlik_no, yolcu_tipi, uye_no)
                    VALUES (?, ?, ?, ?)
                    """,
                    (yolcu_id, payload.kisisel.kimlik_no, yolcu_tipi, uye_no),
                )
            else:
                yolcu_id = int(mevcut_yolcu[0])
                uye_no = mevcut_yolcu[1]
                if uye_no is None:
                    cur.execute(
                        "SELECT ISNULL(MAX(uye_no), 100000) + 1 FROM dbo.sadakat_uyeleri"
                    )
                    uye_no = int(cur.fetchone()[0])
                    cur.execute(
                        "INSERT INTO dbo.sadakat_uyeleri (uye_no, statu_seviyesi) VALUES (?, 'CLASSIC')",
                        (uye_no,),
                    )
                    cur.execute(
                        "UPDATE dbo.yolcu_bilgileri SET uye_no = ? WHERE yolcu_id = ?",
                        (uye_no, yolcu_id),
                    )

            # 3. Pasaport (isteğe bağlı)
            if payload.pasaport is not None:
                cur.execute(
                    "SELECT 1 FROM dbo.pasaport WHERE pasaport_no = ?",
                    (payload.pasaport.pasaport_no,),
                )
                if cur.fetchone() is None:
                    cur.execute(
                        """
                        INSERT INTO dbo.pasaport
                            (pasaport_no, yolcu_id, belgeyi_veren_ulke, belge_son_gecerlilik_tarihi, pasaport_turu)
                        VALUES (?, ?, ?, ?, ?)
                        """,
                        (
                            payload.pasaport.pasaport_no,
                            yolcu_id,
                            payload.pasaport.belgeyi_veren_ulke.upper(),
                            payload.pasaport.belge_son_gecerlilik_tarihi,
                            payload.pasaport.pasaport_turu,
                        ),
                    )

            # 4. Bagaj (isteğe bağlı)
            if payload.bagaj is not None:
                cur.execute("SELECT ISNULL(MAX(bagaj_etiket_no), 100) + 1 FROM dbo.bagaj")
                bagaj_etiket_no = int(cur.fetchone()[0])
                cur.execute(
                    """
                    INSERT INTO dbo.bagaj (bagaj_etiket_no, yolcu_id, bagaj_agirligi, bagaj_yeri)
                    VALUES (?, ?, ?, ?)
                    """,
                    (
                        bagaj_etiket_no,
                        yolcu_id,
                        Decimal(str(round(payload.bagaj.bagaj_agirligi, 2))),
                        payload.bagaj.bagaj_yeri,
                    ),
                )

            # 5. Kart ve Fiyatlandırma
            cur.execute(
                "SELECT 1 FROM dbo.kart WHERE kart_no = ?", (payload.kart.kart_no,)
            )
            if cur.fetchone() is None:
                cur.execute(
                    "INSERT INTO dbo.kart (kart_no, kart_tipi) VALUES (?, ?)",
                    (payload.kart.kart_no, payload.kart.kart_tipi),
                )

            cur.execute("SELECT ISNULL(MAX(odeme_id), 100) + 1 FROM dbo.fiyatlandirma")
            odeme_id = int(cur.fetchone()[0])
            banka_onay_kodu = _yeni_banka_onay_kodu_uret(cur)
            cur.execute(
                """
                INSERT INTO dbo.fiyatlandirma
                    (odeme_id, kart_no, islem_zamani, toplam_fiyat, banka_onay_kodu)
                VALUES (?, ?, ?, ?, ?)
                """,
                (
                    odeme_id,
                    payload.kart.kart_no,
                    now,
                    Decimal(str(round(payload.toplam_fiyat, 2))),
                    banka_onay_kodu,
                ),
            )

            # 6. Rezervasyon ve Bilet
            pnr = _yeni_pnr_uret(cur)
            cur.execute(
                """
                INSERT INTO dbo.rezervasyon (PNR, rezervasyon_zamani, rezervasyon_durumu)
                VALUES (?, ?, 'ACTIVE')
                """,
                (pnr, now),
            )

            bilet_no = _yeni_bilet_no_uret(cur)
            iade_edilebilir = 1 if payload.kabin_id in (1, 3) else 0
            cur.execute(
                """
                INSERT INTO dbo.bilet_bilgileri (
                    bilet_no, PNR, bilet_status, bilet_kesilme_saati,
                    iade_edilebilir_mi, degistirilebilir_mi,
                    ucus_no, koltuk_no, odeme_id, kabin_id, yolcu_id
                )
                VALUES (?, ?, 'OPEN', ?, ?, 1, ?, ?, ?, ?, ?)
                """,
                (
                    bilet_no,
                    pnr,
                    now,
                    iade_edilebilir,
                    payload.ucus_no,
                    payload.koltuk_no,
                    odeme_id,
                    payload.kabin_id,
                    yolcu_id,
                ),
            )

            # 7. Check-in, Biniş Kartı Verileri ve Özel Servis İstekleri
            cur.execute(
                "INSERT INTO dbo.check_in (bilet_no, check_in_durumu, check_in_zamani) VALUES (?, 0, NULL)",
                (bilet_no,),
            )

            cur.execute(
                "SELECT ISNULL(MAX(binis_sirasi_no), 0) + 1 FROM dbo.binis_karti_verileri"
            )
            binis_sirasi_no = int(cur.fetchone()[0])
            binis_saati = planlanan_kalkis - timedelta(minutes=30)
            binis_grubu = "Grup A" if payload.kabin_id == 1 else "Grup B"
            cur.execute(
                """
                INSERT INTO dbo.binis_karti_verileri
                    (bilet_no, binis_sirasi_no, binis_saati, binis_grubu, yolcu_id)
                VALUES (?, ?, ?, ?, ?)
                """,
                (bilet_no, binis_sirasi_no, binis_saati, binis_grubu, yolcu_id),
            )

            servis_set = set(payload.ozel_servisler)
            cur.execute(
                """
                INSERT INTO dbo.ozel_servis_istekleri (
                    bilet_no, tekerlekli_sandalye, vejetaryen_yemek, helal_yemek,
                    refakatsiz_cocuk_yolcu, kabin_ici_evcilhayvan, kargo_bolumunde_evcilhayvan
                )
                VALUES (?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    bilet_no,
                    1 if "tekerlekli_sandalye" in servis_set else 0,
                    1 if "vejetaryen_yemek" in servis_set else 0,
                    1 if "helal_yemek" in servis_set else 0,
                    1 if "refakatsiz_cocuk_yolcu" in servis_set else 0,
                    1 if "kabin_ici_evcilhayvan" in servis_set else 0,
                    1 if "kargo_bolumunde_evcilhayvan" in servis_set else 0,
                ),
            )

            conn.commit()
            return {
                "durum": "basarili",
                "pnr_kodu": pnr,
                "bilet_no": bilet_no,
                "odeme_id": odeme_id,
                "banka_onay_kodu": banka_onay_kodu,
                "islem_zamani": now.strftime("%Y-%m-%d %H:%M:%S"),
            }
    except HTTPException:
        raise
    except pyodbc.IntegrityError as hata:
        raise HTTPException(
            status_code=409,
            detail=f"Veritabanı kısıt hatası (ör. aynı e-posta/telefon/pasaport başka kayıtla çakışıyor): {hata}",
        )
    except pyodbc.Error as hata:
        raise HTTPException(
            status_code=500, detail=f"Veritabanı kayıt hatası: {hata}"
        )


if __name__ == "__main__":
    import uvicorn

    port = int(os.getenv("PORT", "8000"))
    uvicorn.run("main:app", host="127.0.0.1", port=port, reload=True)
