"""Tahap 5: aturan validasi dan pembersihan R1–R9 (Pandas).

Versi ringkas dari bagian Tahap 5 di notebook uas_bigdata_sf311.ipynb.
Input : DataFrame dari tabel sf311.raw_2023_2025
Output: DataFrame bersih untuk dimuat ke tabel sf311.clean
"""
import numpy as np
import pandas as pd

TEKS = ["category", "descriptor", "source", "agency_name", "neighborhood", "status"]
SF_LAT, SF_LON = (37.60, 37.90), (-122.60, -122.30)  # batas wilayah San Francisco


def bersihkan(df: pd.DataFrame) -> pd.DataFrame:
    df = df.copy()

    # R1 (Kelengkapan): kolom wajib tidak kosong
    df = df.dropna(subset=["unique_key", "created_date", "category"])

    # R2 (Keunikan): satu laporan satu baris
    df = df.drop_duplicates("unique_key")

    # R3 (Kelengkapan): hanya laporan yang sudah ditutup
    df = df[df["closed_date"].notna()]

    # R4 (Konsistensi): seragamkan penulisan teks kategorikal
    for c in TEKS:
        df[c] = df[c].astype("string").str.strip().str.upper().replace("", pd.NA)

    # R5 (Konsistensi waktu): durasi dalam hari kalender, karena jam kehilangan AM/PM
    df["tanggal_lapor"] = df["created_date"].dt.date
    df["tanggal_tutup"] = df["closed_date"].dt.date
    df["hari_selesai"] = (pd.to_datetime(df["tanggal_tutup"])
                          - pd.to_datetime(df["tanggal_lapor"])).dt.days

    # R6 (Validitas): tanggal tutup tidak sebelum tanggal lapor
    df = df[df["hari_selesai"] >= 0]

    # R7 (Validitas): distrik 1–11 dan koordinat di dalam San Francisco
    m = df["supervisor_district"].notna() & ~df["supervisor_district"].between(1, 11)
    df.loc[m, "supervisor_district"] = np.nan
    m = (df["latitude"].notna() & ~df["latitude"].between(*SF_LAT)) | \
        (df["longitude"].notna() & ~df["longitude"].between(*SF_LON))
    df.loc[m, ["latitude", "longitude"]] = np.nan

    # R8 (Kewajaran): tandai durasi ekstrem, tidak dihapus
    df["durasi_ekstrem"] = df["hari_selesai"] > 365

    # R9 (Kelengkapan): atribut kategorikal kosong diberi label
    for c in ["source", "neighborhood", "descriptor", "agency_name"]:
        df[c] = df[c].fillna("TIDAK DIKETAHUI")

    return df
