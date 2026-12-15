from datetime import date, datetime
from decimal import Decimal
from pathlib import Path

import pyodbc
from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse

# ================= VERİTABANI AYARLARI =================
import os
from dotenv import load_dotenv

load_dotenv()

SERVER_NAME = os.getenv("DB_SERVER", "localhost,1433")
DATABASE_NAME = os.getenv("DB_NAME", "HavayoluYolcuYonetimDB")
DB_USER = os.getenv("DB_USER", "kullanici")
DB_PASSWORD = os.getenv("DB_PASSWORD", "VTYS_Proje123!")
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
            return (
                f"DRIVER={{{drv}}};"
                f"SERVER={SERVER_NAME};"
                f"DATABASE={DATABASE_NAME};"
                f"UID={DB_USER};"
                f"PWD={DB_PASSWORD};"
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


if __name__ == "__main__":
    import uvicorn

    uvicorn.run("main:app", host="127.0.0.1", port=8000, reload=True)
