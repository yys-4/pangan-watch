#!/opt/homebrew/bin/python3.13
from __future__ import annotations

import re
from datetime import date
from pathlib import Path
from typing import Dict, List, Tuple

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd


START_DATE = pd.Timestamp("2022-01-01")
TODAY = pd.Timestamp(date.today())


def infer_date_format(series: pd.Series) -> str:
    sample = series.dropna().astype(str).head(500)
    if sample.empty:
        return "N/A (tanpa data)"
    if sample.str.match(r"^\d{4}-\d{2}-\d{2}$").all():
        return "YYYY-MM-DD"
    if sample.str.match(r"^\d{2}/\d{2}/\d{4}$").all():
        return "DD/MM/YYYY"
    if sample.str.match(r"^\d{2}-\d{2}-\d{4}$").all():
        return "DD-MM-YYYY"
    return "CAMPURAN/LAINNYA"


def clean_price(value: object) -> float:
    if pd.isna(value):
        return np.nan
    text = str(value).strip()
    if not text:
        return np.nan
    cleaned = re.sub(r"[^0-9-]", "", text)
    if cleaned in {"", "-"}:
        return np.nan
    try:
        return float(cleaned)
    except ValueError:
        return np.nan


def standardize_city(name: object) -> str:
    if pd.isna(name):
        return ""
    value = str(name).strip()
    value = re.sub(r"\s+", " ", value)
    value = re.sub(r"(?i)^kab\.\s*", "Kabupaten ", value)
    value = re.sub(r"(?i)^kab\s+", "Kabupaten ", value)
    value = re.sub(r"(?i)^kabupaten\s+adm\.\s*", "Kabupaten Administrasi ", value)
    value = re.sub(r"(?i)^kota adm\.\s*", "Kota Administrasi ", value)
    value = re.sub(r"(?i)\bkep\.\s*", "Kepulauan ", value)
    value = value.title()
    value = value.replace("Dki", "DKI")
    value = value.replace("D.I.", "DI")
    value = re.sub(r"\s+", " ", value).strip()
    return value


def standardize_commodity(name: object) -> str:
    if pd.isna(name):
        return ""
    value = str(name).strip()
    value = re.sub(r"\s+", " ", value)
    value = re.sub(r"\s*\([^\)]*\)", "", value).strip()
    value = value.title()
    value = value.replace("Ir ", "IR ")
    value = value.replace("Dki", "DKI")
    return value


def missing_category(missing_pct: float) -> str:
    if missing_pct == 0:
        return "LENGKAP"
    if missing_pct < 0.05:
        return "MINOR"
    if missing_pct <= 0.20:
        return "MODERATE"
    return "KRITIS"


def coverage_char(ratio: float) -> str:
    if ratio >= 0.95:
        return "#"
    if ratio >= 0.80:
        return "O"
    if ratio >= 0.60:
        return "+"
    if ratio >= 0.30:
        return "-"
    if ratio > 0:
        return "."
    return " "


def format_pct(value: float) -> str:
    if pd.isna(value):
        return "-"
    return f"{value * 100:.1f}%"


def format_rupiah(value: float) -> str:
    if pd.isna(value):
        return "Rp -"
    return f"Rp {value:,.0f}".replace(",", ".")


def markdown_table(df: pd.DataFrame, max_rows: int | None = None) -> str:
    if df.empty:
        return "(Tidak ada data)"
    display_df = df.copy()
    if max_rows is not None:
        display_df = display_df.head(max_rows)
    columns = [str(c) for c in display_df.columns]
    lines = [
        "| " + " | ".join(columns) + " |",
        "| " + " | ".join(["---"] * len(columns)) + " |",
    ]
    for row in display_df.itertuples(index=False):
        values = []
        for value in row:
            text = str(value)
            text = text.replace("\n", " ").replace("|", "\\|")
            values.append(text)
        lines.append("| " + " | ".join(values) + " |")
    return "\n".join(lines)


def longest_true_run(mask: np.ndarray) -> Tuple[int, int, int]:
    max_len = 0
    max_start = -1
    max_end = -1
    cur_len = 0
    cur_start = -1

    for idx, is_true in enumerate(mask):
        if is_true:
            if cur_len == 0:
                cur_start = idx
            cur_len += 1
            if cur_len > max_len:
                max_len = cur_len
                max_start = cur_start
                max_end = idx
        else:
            cur_len = 0

    return max_len, max_start, max_end


def verdict_label(coverage_pct: float, missing_pct: float, outlier_pct: float) -> str:
    if coverage_pct >= 0.90 and missing_pct <= 0.05 and outlier_pct <= 0.01:
        return "PAKAI"
    if coverage_pct >= 0.80 and missing_pct <= 0.20 and outlier_pct <= 0.03:
        return "PAKAI+INTERPOLASI"
    if coverage_pct >= 0.60 and missing_pct <= 0.40 and outlier_pct <= 0.07:
        return "PAKAI+CLEANING_BERAT"
    return "CARI_ALTERNATIF"


def main() -> None:
    project_root = Path(__file__).resolve().parents[1]
    raw_dir = project_root / "data" / "raw"
    interim_dir = project_root / "data" / "interim"
    reports_dir = project_root / "reports"
    figures_dir = reports_dir / "figures"

    interim_dir.mkdir(parents=True, exist_ok=True)
    reports_dir.mkdir(parents=True, exist_ok=True)
    figures_dir.mkdir(parents=True, exist_ok=True)

    files = {
        "2022": raw_dir / "harga_pangan_kemendag_2022.csv",
        "2023": raw_dir / "harga_pangan_kemendag_2023.csv",
        "2024": raw_dir / "harga_pangan_kemendag_2024.csv",
    }

    expected_cols = [
        "tanggal",
        "kode_kab_kota",
        "nama_kab_kota",
        "komoditas",
        "variant_id",
        "harga_rp_per_satuan",
        "sumber",
        "catatan",
    ]

    schema_rows: List[Dict[str, object]] = []
    all_frames: List[pd.DataFrame] = []

    for year, path in files.items():
        df = pd.read_csv(path, dtype=str, low_memory=False)
        df = df.replace({"": np.nan})

        for col in expected_cols:
            if col not in df.columns:
                df[col] = np.nan

        date_format = infer_date_format(df["tanggal"]) if "tanggal" in df.columns else "N/A"

        schema_rows.append(
            {
                "file": path.name,
                "jumlah_baris": int(len(df)),
                "kolom_tanggal": "tanggal" if "tanggal" in df.columns else "TIDAK_ADA",
                "format_tanggal": date_format,
                "kolom_harga": "harga_rp_per_satuan" if "harga_rp_per_satuan" in df.columns else "TIDAK_ADA",
                "satuan_harga": "Rupiah per satuan komoditas (kg/liter tidak eksplisit)",
                "kolom_kota": "nama_kab_kota" if "nama_kab_kota" in df.columns else "TIDAK_ADA",
                "kolom_komoditas": "komoditas" if "komoditas" in df.columns else "TIDAK_ADA",
                "model_komoditas": "Long format: 1 baris = 1 kota x 1 komoditas x 1 tanggal",
                "signature": "|".join(df.columns.astype(str).tolist()),
            }
        )

        trimmed = df[expected_cols].copy()
        trimmed["source_year"] = year
        all_frames.append(trimmed)

    schema_df = pd.DataFrame(schema_rows)
    schema_consistent = schema_df["signature"].nunique() == 1

    price_df = pd.concat(all_frames, ignore_index=True)

    price_df["tanggal_dt"] = pd.to_datetime(price_df["tanggal"], errors="coerce", format="%Y-%m-%d")
    missing_date_mask = price_df["tanggal_dt"].isna() & price_df["tanggal"].notna()
    if missing_date_mask.any():
        price_df.loc[missing_date_mask, "tanggal_dt"] = pd.to_datetime(
            price_df.loc[missing_date_mask, "tanggal"], errors="coerce", dayfirst=True
        )

    price_df["harga_num"] = price_df["harga_rp_per_satuan"].map(clean_price)
    price_df["kota_std"] = price_df["nama_kab_kota"].map(standardize_city)
    price_df["komoditas_std"] = price_df["komoditas"].map(standardize_commodity)

    cities_by_year = {
        year: sorted(
            price_df.loc[price_df["source_year"] == year, "nama_kab_kota"].dropna().astype(str).unique().tolist()
        )
        for year in files
    }
    commodities_by_year = {
        year: sorted(
            price_df.loc[price_df["source_year"] == year, "komoditas"].dropna().astype(str).unique().tolist()
        )
        for year in files
    }

    city_mapping = pd.DataFrame(
        {"nama_asli": sorted(price_df["nama_kab_kota"].dropna().astype(str).unique().tolist())}
    )
    if not city_mapping.empty:
        city_mapping["nama_standar"] = city_mapping["nama_asli"].map(standardize_city)
    else:
        city_mapping["nama_standar"] = []

    commodity_mapping = pd.DataFrame(
        {"nama_asli": sorted(price_df["komoditas"].dropna().astype(str).unique().tolist())}
    )
    if not commodity_mapping.empty:
        commodity_mapping["nama_standar"] = commodity_mapping["nama_asli"].map(standardize_commodity)
    else:
        commodity_mapping["nama_standar"] = []

    city_mapping.to_csv(interim_dir / "city_name_mapping.csv", index=False)
    commodity_mapping.to_csv(interim_dir / "commodity_name_mapping.csv", index=False)

    unique_cities_rows: List[Dict[str, str]] = []
    for year, city_list in cities_by_year.items():
        for city_name in city_list:
            unique_cities_rows.append({"tahun_file": year, "nama_kota": city_name})
    unique_cities_df = pd.DataFrame(unique_cities_rows)
    unique_cities_df.to_csv(interim_dir / "unique_cities_by_year.csv", index=False)

    unique_commodities_rows: List[Dict[str, str]] = []
    for year, commodity_list in commodities_by_year.items():
        for commodity_name in commodity_list:
            unique_commodities_rows.append({"tahun_file": year, "nama_komoditas": commodity_name})
    unique_commodities_df = pd.DataFrame(unique_commodities_rows)
    unique_commodities_df.to_csv(interim_dir / "unique_commodities_by_year.csv", index=False)

    city_name_diff_across_year = 0
    city_year_data = (
        price_df.dropna(subset=["kode_kab_kota", "nama_kab_kota"])
        .drop_duplicates(["kode_kab_kota", "source_year", "nama_kab_kota"])
        .copy()
    )
    for _, group in city_year_data.groupby("kode_kab_kota"):
        if group["source_year"].nunique() < 2:
            continue
        if group["nama_kab_kota"].nunique() > 1:
            city_name_diff_across_year += 1

    commodity_name_diff_across_year = 0
    commodity_year_data = (
        price_df.dropna(subset=["variant_id", "komoditas"])
        .drop_duplicates(["variant_id", "source_year", "komoditas"])
        .copy()
    )
    for _, group in commodity_year_data.groupby("variant_id"):
        if group["source_year"].nunique() < 2:
            continue
        if group["komoditas"].nunique() > 1:
            commodity_name_diff_across_year += 1

    temporal_df = price_df.dropna(subset=["tanggal_dt", "kota_std", "komoditas_std"]).copy()
    temporal_df = temporal_df[temporal_df["kota_std"] != ""]
    temporal_df = temporal_df[temporal_df["komoditas_std"] != ""]

    observed_unique = temporal_df.drop_duplicates(["komoditas_std", "kota_std", "tanggal_dt"]).copy()
    combos = observed_unique[["komoditas_std", "kota_std"]].drop_duplicates().copy()

    full_dates = pd.date_range(START_DATE, TODAY, freq="D")
    total_days = int(len(full_dates))

    if combos.empty:
        combo_stats = pd.DataFrame(
            columns=[
                "komoditas_std",
                "kota_std",
                "present_days",
                "missing_days",
                "missing_pct",
                "status_missing",
            ]
        )
    else:
        present_counts = (
            observed_unique.groupby(["komoditas_std", "kota_std"]) ["tanggal_dt"]
            .nunique()
            .rename("present_days")
            .reset_index()
        )
        combo_stats = combos.merge(present_counts, on=["komoditas_std", "kota_std"], how="left")
        combo_stats["present_days"] = combo_stats["present_days"].fillna(0).astype(int)
        combo_stats["missing_days"] = total_days - combo_stats["present_days"]
        combo_stats["missing_pct"] = combo_stats["missing_days"] / total_days
        combo_stats["status_missing"] = combo_stats["missing_pct"].map(missing_category)

    combo_stats = combo_stats.sort_values(["komoditas_std", "kota_std"]).reset_index(drop=True)
    combo_stats.to_csv(interim_dir / "missing_by_combo.csv", index=False)

    years = list(range(START_DATE.year, TODAY.year + 1))
    months = pd.period_range(START_DATE.to_period("M"), TODAY.to_period("M"), freq="M")
    month_set = set(months.tolist())

    expected_days_by_year: Dict[int, int] = {}
    for year in years:
        year_start = pd.Timestamp(f"{year}-01-01")
        year_end = pd.Timestamp(f"{year}-12-31")
        bounded_start = max(START_DATE, year_start)
        bounded_end = min(TODAY, year_end)
        if bounded_end >= bounded_start:
            expected_days_by_year[year] = int((bounded_end - bounded_start).days + 1)
        else:
            expected_days_by_year[year] = 0

    expected_days_by_month: Dict[pd.Period, int] = {}
    for month in months:
        month_start = pd.Timestamp(month.start_time.date())
        month_end = pd.Timestamp(month.end_time.date())
        bounded_start = max(START_DATE, month_start)
        bounded_end = min(TODAY, month_end)
        expected_days_by_month[month] = int((bounded_end - bounded_start).days + 1)

    observed_unique["year"] = observed_unique["tanggal_dt"].dt.year
    observed_unique["year_month"] = observed_unique["tanggal_dt"].dt.to_period("M")

    monthly_present = (
        observed_unique.groupby(["komoditas_std", "kota_std", "year_month"]) ["tanggal_dt"]
        .nunique()
        .rename("present_days")
        .reset_index()
    )
    monthly_lookup = {
        (row.komoditas_std, row.kota_std, row.year_month): int(row.present_days)
        for row in monthly_present.itertuples(index=False)
    }

    yearly_present = (
        observed_unique.groupby(["komoditas_std", "kota_std", "year"]) ["tanggal_dt"]
        .nunique()
        .rename("present_days")
        .reset_index()
    )
    yearly_lookup = {
        (row.komoditas_std, row.kota_std, int(row.year)): int(row.present_days)
        for row in yearly_present.itertuples(index=False)
    }

    ascii_base = combo_stats.copy()
    if not ascii_base.empty:
        ascii_base["prefer_jakarta"] = ascii_base["kota_std"].str.contains("Jakarta", case=False, na=False).astype(int)
    ascii_candidates = (
        ascii_base.sort_values(
            ["komoditas_std", "missing_pct", "prefer_jakarta", "kota_std"],
            ascending=[True, True, False, True],
        )
        .groupby("komoditas_std")
        .head(1)
        if not ascii_base.empty
        else ascii_base
    )

    ascii_blocks: List[str] = []
    for row in ascii_candidates.itertuples(index=False):
        lines = [f"{row.komoditas_std} -- {row.kota_std}:"]
        for year in years:
            chars: List[str] = []
            for month_num in range(1, 13):
                period = pd.Period(f"{year}-{month_num:02d}", freq="M")
                if period not in month_set:
                    chars.append(" ")
                    continue
                expected_days = expected_days_by_month[period]
                present_days = monthly_lookup.get((row.komoditas_std, row.kota_std, period), 0)
                ratio = present_days / expected_days if expected_days else 0
                chars.append(coverage_char(ratio))
            present_year = yearly_lookup.get((row.komoditas_std, row.kota_std, year), 0)
            expected_year = expected_days_by_year.get(year, 0)
            missing_year = expected_year - present_year
            coverage_year = (present_year / expected_year) if expected_year else 0
            lines.append(
                f"{year}: {''.join(chars)} ({coverage_year * 100:.1f}% hadir, {missing_year} hari missing)"
            )
        ascii_blocks.append("\n".join(lines))

    events_path = raw_dir / "kalender_musiman.csv"
    if events_path.exists():
        events_df = pd.read_csv(events_path, dtype=str)
        events_df["tanggal_mulai"] = pd.to_datetime(events_df["tanggal_mulai"], errors="coerce")
        events_df["tanggal_selesai"] = pd.to_datetime(events_df["tanggal_selesai"], errors="coerce")
        events_df = events_df.dropna(subset=["tanggal_mulai", "tanggal_selesai"])
    else:
        events_df = pd.DataFrame(columns=["tanggal_mulai", "tanggal_selesai", "nama_event"])

    full_index = pd.Index(full_dates)
    weekdays = full_dates.dayofweek.to_numpy()
    expected_weekday_counts = np.bincount(weekdays, minlength=7)

    gap_rows: List[Dict[str, object]] = []
    combo_dates = {
        key: group["tanggal_dt"].drop_duplicates().sort_values()
        for key, group in observed_unique.groupby(["komoditas_std", "kota_std"])
    }

    for row in combo_stats.itertuples(index=False):
        key = (row.komoditas_std, row.kota_std)
        present_dates = combo_dates.get(key, pd.Series(dtype="datetime64[ns]"))
        present_index = full_index.get_indexer(pd.DatetimeIndex(present_dates))
        present_index = present_index[present_index >= 0]

        presence_mask = np.zeros(total_days, dtype=bool)
        if present_index.size > 0:
            presence_mask[present_index] = True
        missing_mask = ~presence_mask

        longest_gap_len, longest_gap_start, longest_gap_end = longest_true_run(missing_mask)

        if present_index.size > 0:
            active_start = int(present_index.min())
            active_end = int(present_index.max())
            internal_missing_mask = missing_mask[active_start : active_end + 1]
            internal_len, internal_start, internal_end = longest_true_run(internal_missing_mask)
            if internal_len > 0:
                internal_start += active_start
                internal_end += active_start
        else:
            internal_len = longest_gap_len
            internal_start = longest_gap_start
            internal_end = longest_gap_end

        if longest_gap_len > 0:
            gap_start_date = pd.Timestamp(full_dates[longest_gap_start])
            gap_end_date = pd.Timestamp(full_dates[longest_gap_end])
        else:
            gap_start_date = pd.NaT
            gap_end_date = pd.NaT

        if internal_len > 0 and internal_start >= 0:
            internal_start_date = pd.Timestamp(full_dates[internal_start])
            internal_end_date = pd.Timestamp(full_dates[internal_end])
        else:
            internal_start_date = pd.NaT
            internal_end_date = pd.NaT

        missing_weekday = np.bincount(weekdays[missing_mask], minlength=7)
        missing_rates = missing_weekday / expected_weekday_counts
        weekday_base = float(missing_rates[0:5].mean())
        pattern_flags: List[str] = []
        if missing_rates[6] >= weekday_base + 0.20:
            pattern_flags.append("MINGGU")
        if missing_rates[5] >= weekday_base + 0.20:
            pattern_flags.append("SABTU")
        pattern = ",".join(pattern_flags) if pattern_flags else "TIDAK_DOMINAN"

        overlap_event = "-"
        if not pd.isna(gap_start_date) and not events_df.empty:
            overlap = events_df[
                (events_df["tanggal_mulai"] <= gap_end_date)
                & (events_df["tanggal_selesai"] >= gap_start_date)
            ]
            if not overlap.empty:
                overlap_names = overlap["nama_event"].astype(str).tolist()
                if len(overlap_names) <= 3:
                    overlap_event = "; ".join(overlap_names)
                else:
                    overlap_event = "; ".join(overlap_names[:3]) + f"; ... (+{len(overlap_names) - 3} event)"

        gap_rows.append(
            {
                "komoditas": row.komoditas_std,
                "kota": row.kota_std,
                "longest_gap_hari": int(longest_gap_len),
                "longest_gap_mulai": "-" if pd.isna(gap_start_date) else gap_start_date.date().isoformat(),
                "longest_gap_selesai": "-" if pd.isna(gap_end_date) else gap_end_date.date().isoformat(),
                "longest_internal_gap_hari": int(internal_len),
                "longest_internal_gap_mulai": "-"
                if pd.isna(internal_start_date)
                else internal_start_date.date().isoformat(),
                "longest_internal_gap_selesai": "-"
                if pd.isna(internal_end_date)
                else internal_end_date.date().isoformat(),
                "pola_missing_hari": pattern,
                "event_overlap_gap_terpanjang": overlap_event,
            }
        )

    gap_df = pd.DataFrame(gap_rows)
    gap_df.to_csv(interim_dir / "gap_analysis_by_combo.csv", index=False)

    numeric_df = temporal_df.dropna(subset=["harga_num"]).copy()
    zero_count = int((numeric_df["harga_num"] == 0).sum())
    negative_count = int((numeric_df["harga_num"] < 0).sum())

    positive_df = numeric_df[numeric_df["harga_num"] > 0].copy()

    if positive_df.empty:
        commodity_stats = pd.DataFrame(
            columns=["komoditas", "mean", "median", "std", "min", "max", "p5", "p25", "p75", "p95"]
        )
        outliers = pd.DataFrame(
            columns=[
                "tanggal_dt",
                "kota_std",
                "komoditas_std",
                "harga_num",
                "median",
                "rasio_vs_median",
                "flag",
            ]
        )
    else:
        grouped = positive_df.groupby("komoditas_std")["harga_num"]
        commodity_stats = pd.DataFrame(
            {
                "komoditas": grouped.mean().index,
                "mean": grouped.mean().values,
                "median": grouped.median().values,
                "std": grouped.std(ddof=1).values,
                "min": grouped.min().values,
                "max": grouped.max().values,
                "p5": grouped.quantile(0.05).values,
                "p25": grouped.quantile(0.25).values,
                "p75": grouped.quantile(0.75).values,
                "p95": grouped.quantile(0.95).values,
            }
        ).sort_values("komoditas")

        combo_price_stats = (
            positive_df.groupby(["komoditas_std", "kota_std"]) ["harga_num"]
            .agg(
                q1=lambda s: s.quantile(0.25),
                q3=lambda s: s.quantile(0.75),
                median="median",
                n="size",
            )
            .reset_index()
        )
        combo_price_stats["iqr"] = combo_price_stats["q3"] - combo_price_stats["q1"]
        combo_price_stats["lower"] = combo_price_stats["q1"] - 3 * combo_price_stats["iqr"]
        combo_price_stats["upper"] = combo_price_stats["q3"] + 3 * combo_price_stats["iqr"]

        scored = positive_df.merge(combo_price_stats, on=["komoditas_std", "kota_std"], how="left")
        outliers = scored[(scored["harga_num"] < scored["lower"]) | (scored["harga_num"] > scored["upper"])].copy()

        if outliers.empty:
            outliers = pd.DataFrame(
                columns=[
                    "tanggal_dt",
                    "kota_std",
                    "komoditas_std",
                    "harga_num",
                    "median",
                    "rasio_vs_median",
                    "flag",
                    "direction",
                    "wide_spike",
                ]
            )
        else:
            outliers["direction"] = np.where(outliers["harga_num"] > outliers["upper"], "HIGH", "LOW")
            high_outliers = outliers[outliers["direction"] == "HIGH"]
            high_counts = (
                high_outliers.groupby(["komoditas_std", "tanggal_dt"]) ["kota_std"]
                .nunique()
                .rename("outlier_city_count")
            )
            active_city_counts = (
                positive_df.groupby(["komoditas_std", "tanggal_dt"]) ["kota_std"]
                .nunique()
                .rename("active_city_count")
            )
            spread = pd.concat([high_counts, active_city_counts], axis=1).fillna(0)
            spread["wide_spike"] = (spread["outlier_city_count"] >= 5) | (
                spread["outlier_city_count"] / spread["active_city_count"].replace(0, np.nan) >= 0.05
            )

            outliers = outliers.merge(
                spread[["wide_spike"]],
                left_on=["komoditas_std", "tanggal_dt"],
                right_index=True,
                how="left",
            )
            outliers["wide_spike"] = outliers["wide_spike"].fillna(False)
            outliers["flag"] = np.where(
                (outliers["direction"] == "HIGH") & (outliers["wide_spike"]),
                "POSSIBLY_VALID_SPIKE",
                "LIKELY_ERROR",
            )
            outliers["rasio_vs_median"] = outliers["harga_num"] / outliers["median"].replace(0, np.nan)

    if not outliers.empty:
        outliers_export = outliers.copy()
        outliers_export["tanggal"] = pd.to_datetime(outliers_export["tanggal_dt"]).dt.date.astype(str)
        outliers_export = outliers_export[
            [
                "tanggal",
                "kota_std",
                "komoditas_std",
                "harga_num",
                "median",
                "rasio_vs_median",
                "direction",
                "flag",
            ]
        ].sort_values(["komoditas_std", "tanggal", "kota_std"])
    else:
        outliers_export = pd.DataFrame(
            columns=[
                "tanggal",
                "kota_std",
                "komoditas_std",
                "harga_num",
                "median",
                "rasio_vs_median",
                "direction",
                "flag",
            ]
        )

    outliers_export.to_csv(interim_dir / "outlier_detail.csv", index=False)

    total_cities = int(price_df["kota_std"].replace("", np.nan).dropna().nunique())
    commodity_city_coverage = combo_stats.groupby("komoditas_std")["kota_std"].nunique().rename("city_coverage")
    commodity_present_days = combo_stats.groupby("komoditas_std")["present_days"].sum().rename("present_days")

    commodity_records = positive_df.groupby("komoditas_std").size().rename("record_count")
    likely_error_counts = (
        outliers_export[outliers_export["flag"] == "LIKELY_ERROR"]
        .groupby("komoditas_std")
        .size()
        .rename("outlier_error_count")
    )

    decision_df = pd.concat(
        [commodity_city_coverage, commodity_present_days, commodity_records, likely_error_counts],
        axis=1,
    ).fillna(0)

    if decision_df.empty:
        decision_export = pd.DataFrame(
            columns=["komoditas", "kota_coverage", "missing_pct", "outlier_pct", "verdict"]
        )
    else:
        decision_df["city_coverage"] = decision_df["city_coverage"].astype(int)
        decision_df["present_days"] = decision_df["present_days"].astype(int)
        decision_df["record_count"] = decision_df["record_count"].astype(int)
        decision_df["outlier_error_count"] = decision_df["outlier_error_count"].astype(int)

        decision_df["expected_days"] = decision_df["city_coverage"] * total_days
        decision_df["missing_pct"] = 1 - (
            decision_df["present_days"] / decision_df["expected_days"].replace(0, np.nan)
        )
        decision_df["missing_pct"] = decision_df["missing_pct"].fillna(1.0)
        decision_df["outlier_pct"] = (
            decision_df["outlier_error_count"] / decision_df["record_count"].replace(0, np.nan)
        ).fillna(0.0)
        decision_df["coverage_pct"] = (
            decision_df["city_coverage"] / total_cities if total_cities > 0 else 0.0
        )
        decision_df["verdict"] = decision_df.apply(
            lambda row: verdict_label(
                float(row["coverage_pct"]),
                float(row["missing_pct"]),
                float(row["outlier_pct"]),
            ),
            axis=1,
        )

        decision_export = (
            decision_df.reset_index()
            .rename(columns={"komoditas_std": "komoditas"})
            [["komoditas", "city_coverage", "missing_pct", "outlier_pct", "verdict"]]
            .sort_values("komoditas")
        )

    if not decision_export.empty:
        decision_csv = decision_export.copy()
        decision_csv["kota_coverage"] = decision_csv["city_coverage"].astype(int).astype(str) + f"/{total_cities} kota"
        decision_csv = decision_csv[["komoditas", "kota_coverage", "missing_pct", "outlier_pct", "verdict"]]
    else:
        decision_csv = pd.DataFrame(
            columns=["komoditas", "kota_coverage", "missing_pct", "outlier_pct", "verdict"]
        )

    decision_csv.to_csv(interim_dir / "audit_summary.csv", index=False)

    heatmap_path = figures_dir / "missing_heatmap.png"
    commodity_list = sorted(decision_export["komoditas"].tolist())
    if commodity_list:
        monthly_commodity_actual = (
            observed_unique.groupby(["komoditas_std", "year_month"])
            .size()
            .rename("actual_city_day")
            .reset_index()
        )
        monthly_actual_lookup = {
            (row.komoditas_std, row.year_month): int(row.actual_city_day)
            for row in monthly_commodity_actual.itertuples(index=False)
        }

        city_cov_map = {
            row.komoditas: int(row.city_coverage)
            for row in decision_export[["komoditas", "city_coverage"]].itertuples(index=False)
        }

        heat = np.full((len(commodity_list), len(months)), np.nan)
        for i, commodity in enumerate(commodity_list):
            city_cov = city_cov_map.get(commodity, 0)
            for j, month in enumerate(months):
                expected = city_cov * expected_days_by_month[month]
                actual = monthly_actual_lookup.get((commodity, month), 0)
                heat[i, j] = (actual / expected) if expected > 0 else np.nan

        fig_width = max(14, len(months) * 0.24)
        fig_height = max(5, len(commodity_list) * 0.5)
        fig, ax = plt.subplots(figsize=(fig_width, fig_height))
        image = ax.imshow(heat, cmap="RdYlGn", vmin=0, vmax=1, aspect="auto")
        ax.set_yticks(np.arange(len(commodity_list)))
        ax.set_yticklabels(commodity_list, fontsize=8)

        xticks = [idx for idx, period in enumerate(months) if period.month == 1]
        if 0 not in xticks:
            xticks = [0] + xticks
        if (len(months) - 1) not in xticks:
            xticks.append(len(months) - 1)
        xticks = sorted(set(xticks))
        ax.set_xticks(xticks)
        ax.set_xticklabels([str(months[i]) for i in xticks], rotation=45, ha="right", fontsize=8)

        ax.set_title("Kelengkapan Data Bulanan per Komoditas (2022-sekarang)")
        ax.set_xlabel("Bulan")
        ax.set_ylabel("Komoditas")
        cbar = fig.colorbar(image, ax=ax)
        cbar.set_label("Rasio data hadir")
        fig.tight_layout()
        fig.savefig(heatmap_path, dpi=200)
        plt.close(fig)
    else:
        fig, ax = plt.subplots(figsize=(8, 3))
        ax.text(0.5, 0.5, "Tidak ada data harga untuk divisualisasikan", ha="center", va="center")
        ax.axis("off")
        fig.tight_layout()
        fig.savefig(heatmap_path, dpi=200)
        plt.close(fig)

    missing_category_summary = (
        combo_stats.groupby("status_missing").size().rename("jumlah_kombinasi").reset_index()
        if not combo_stats.empty
        else pd.DataFrame(columns=["status_missing", "jumlah_kombinasi"])
    )

    city_count_table = pd.DataFrame(
        {
            "tahun_file": list(files.keys()),
            "jumlah_kota_unik": [len(cities_by_year[year]) for year in files],
            "jumlah_komoditas_unik": [len(commodities_by_year[year]) for year in files],
        }
    )

    top_completeness = (
        combo_stats.sort_values(["missing_pct", "komoditas_std", "kota_std"]).head(20).copy()
        if not combo_stats.empty
        else pd.DataFrame(
            columns=["komoditas_std", "kota_std", "present_days", "missing_days", "missing_pct", "status_missing"]
        )
    )
    if not top_completeness.empty:
        top_completeness["missing_pct"] = top_completeness["missing_pct"].map(format_pct)
        top_completeness = top_completeness.rename(
            columns={
                "komoditas_std": "komoditas",
                "kota_std": "kota",
                "present_days": "hari_hadir",
                "missing_days": "hari_missing",
                "status_missing": "kategori",
            }
        )

    if not gap_df.empty:
        gap_enriched = gap_df.copy()
        gap_enriched["prefer_jakarta"] = gap_enriched["kota"].str.contains("Jakarta", case=False, na=False).astype(int)
        gap_top = (
            gap_enriched.sort_values(
                ["komoditas", "longest_gap_hari", "longest_internal_gap_hari", "prefer_jakarta"],
                ascending=[True, False, False, False],
            )
            .groupby("komoditas")
            .head(2)
            .sort_values(["longest_gap_hari", "komoditas"], ascending=[False, True])
            .head(20)
            .drop(columns=["prefer_jakarta"])
        )
    else:
        gap_top = pd.DataFrame(
            columns=[
                "komoditas",
                "kota",
                "longest_gap_hari",
                "longest_gap_mulai",
                "longest_gap_selesai",
                "longest_internal_gap_hari",
                "pola_missing_hari",
                "event_overlap_gap_terpanjang",
            ]
        )

    if not commodity_stats.empty:
        stat_display = commodity_stats.copy()
        for col in ["mean", "median", "std", "min", "max", "p5", "p25", "p75", "p95"]:
            stat_display[col] = stat_display[col].map(lambda x: f"{x:,.2f}".replace(",", "_" ).replace(".", ",").replace("_", "."))
        stat_display = stat_display.rename(columns={"komoditas": "komoditas_std"})
    else:
        stat_display = commodity_stats

    outlier_summary = (
        outliers_export.groupby(["komoditas_std", "flag"]).size().rename("jumlah").reset_index()
        if not outliers_export.empty
        else pd.DataFrame(columns=["komoditas_std", "flag", "jumlah"])
    )

    max_report_outliers = 500
    outlier_lines: List[str] = []
    if not outliers_export.empty:
        sorted_outliers = outliers_export.sort_values("rasio_vs_median", ascending=False)
        limited = sorted_outliers.head(max_report_outliers)
        for row in limited.itertuples(index=False):
            ratio = "-" if pd.isna(row.rasio_vs_median) else f"{row.rasio_vs_median:.1f}x"
            outlier_lines.append(
                "Tanggal: "
                + str(row.tanggal)
                + " | Kota: "
                + str(row.kota_std)
                + " | Komoditas: "
                + str(row.komoditas_std)
                + " | Harga: "
                + format_rupiah(float(row.harga_num))
                + " | Median normal: "
                + format_rupiah(float(row.median))
                + " | Rasio: "
                + ratio
                + " -> FLAG: "
                + str(row.flag)
            )

    decision_display = decision_csv.copy()
    if not decision_display.empty:
        decision_display["missing_pct"] = decision_display["missing_pct"].map(format_pct)
        decision_display["outlier_pct"] = decision_display["outlier_pct"].map(format_pct)

    city_missing_summary = (
        combo_stats.groupby("kota_std")
        .agg(jumlah_komoditas=("komoditas_std", "nunique"), total_hari_hadir=("present_days", "sum"))
        .reset_index()
        if not combo_stats.empty
        else pd.DataFrame(columns=["kota_std", "jumlah_komoditas", "total_hari_hadir"])
    )
    if not city_missing_summary.empty:
        city_missing_summary["expected_hari"] = city_missing_summary["jumlah_komoditas"] * total_days
        city_missing_summary["missing_pct"] = 1 - (
            city_missing_summary["total_hari_hadir"] / city_missing_summary["expected_hari"].replace(0, np.nan)
        )
        critical_cities = city_missing_summary[city_missing_summary["missing_pct"] > 0.20].copy()
        critical_cities = critical_cities.sort_values("missing_pct", ascending=False)
    else:
        critical_cities = pd.DataFrame(columns=["kota_std", "missing_pct"])

    report_lines: List[str] = []
    report_lines.append("# 02 Data Audit - Temporal Data Quality")
    report_lines.append("")
    report_lines.append(f"Tanggal audit: {TODAY.date().isoformat()}")
    report_lines.append("")
    report_lines.append("## Ringkasan Eksekutif")
    report_lines.append("")
    report_lines.append(
        "- File 2022 dan 2023 tidak memiliki baris data (hanya header), sehingga coverage rentang 2022-sekarang menjadi sangat rendah."
    )
    report_lines.append(
        "- File 2024 berisi data harian skala nasional dan menjadi satu-satunya sumber numerik untuk audit ini."
    )
    report_lines.append(
        "- Karena rentang audit diwajibkan 2022-01-01 hingga hari ini, mayoritas kombinasi (komoditas, kota) masuk kategori KRITIS untuk missing date."
    )
    report_lines.append("")

    report_lines.append("## A. Struktur dan Skema")
    report_lines.append("")
    report_lines.append("### A1. Skema Kolom Per File")
    report_lines.append("")
    schema_table = schema_df[
        [
            "file",
            "jumlah_baris",
            "kolom_tanggal",
            "format_tanggal",
            "kolom_harga",
            "satuan_harga",
            "kolom_kota",
            "kolom_komoditas",
            "model_komoditas",
        ]
    ]
    report_lines.append(markdown_table(schema_table))
    report_lines.append("")
    report_lines.append(
        "Konsistensi skema antar 2022-2024: "
        + ("KONSISTEN" if schema_consistent else "TIDAK KONSISTEN")
    )
    if not schema_consistent:
        report_lines.append("Perbedaan signature kolom terdeteksi antar file.")
    report_lines.append("")

    report_lines.append("### A2. Konsistensi Nama Kota")
    report_lines.append("")
    report_lines.append(markdown_table(city_count_table))
    report_lines.append("")
    report_lines.append(
        f"Jumlah kode kota dengan nama berbeda antar tahun (hanya kode yang muncul >=2 tahun): {city_name_diff_across_year}"
    )
    report_lines.append(
        "Catatan: tidak ada basis pembanding 2022-2023 karena kedua file kosong, sehingga cross-year city naming check praktis terbatas ke data 2024."
    )
    report_lines.append("")
    report_lines.append("Contoh mapping nama_asli -> nama_standar (20 baris pertama):")
    report_lines.append("")
    report_lines.append(markdown_table(city_mapping, max_rows=20))
    report_lines.append("")
    report_lines.append("Mapping lengkap tersimpan di data/interim/city_name_mapping.csv")
    report_lines.append("List lengkap kota unik per tahun tersimpan di data/interim/unique_cities_by_year.csv")
    report_lines.append("")

    report_lines.append("### A3. Konsistensi Nama Komoditas")
    report_lines.append("")
    report_lines.append(
        f"Jumlah variant_id dengan nama komoditas berbeda antar tahun (hanya yang muncul >=2 tahun): {commodity_name_diff_across_year}"
    )
    report_lines.append("")
    report_lines.append("Mapping nama_asli -> nama_standar:")
    report_lines.append("")
    report_lines.append(markdown_table(commodity_mapping))
    report_lines.append("")
    report_lines.append("Mapping lengkap tersimpan di data/interim/commodity_name_mapping.csv")
    report_lines.append("List lengkap komoditas unik per tahun tersimpan di data/interim/unique_commodities_by_year.csv")
    report_lines.append("")

    report_lines.append("## B. Kelengkapan Temporal")
    report_lines.append("")
    report_lines.append("### B1. Missing Dates per (Komoditas, Kota)")
    report_lines.append("")
    report_lines.append(f"Rentang evaluasi: {START_DATE.date().isoformat()} s.d. {TODAY.date().isoformat()} ({total_days} hari)")
    report_lines.append("")
    report_lines.append("Distribusi kategori missing:")
    report_lines.append("")
    report_lines.append(markdown_table(missing_category_summary))
    report_lines.append("")
    report_lines.append("20 kombinasi dengan missing terendah:")
    report_lines.append("")
    report_lines.append(markdown_table(top_completeness))
    report_lines.append("")
    report_lines.append("Heatmap teks (ASCII) per bulan per tahun, 1 kota terbaik per komoditas:")
    report_lines.append("")
    report_lines.append("Legenda karakter: #>=95%, O>=80%, +=60-79%, -=30-59%, .=1-29%, spasi=0%")
    report_lines.append("")
    report_lines.append("```text")
    if ascii_blocks:
        report_lines.append("\n\n".join(ascii_blocks))
    else:
        report_lines.append("Tidak ada kombinasi tersedia untuk ditampilkan.")
    report_lines.append("```")
    report_lines.append("")
    report_lines.append("Hasil lengkap missing per kombinasi tersimpan di data/interim/missing_by_combo.csv")
    report_lines.append("")

    report_lines.append("### B2. Gap Analysis Temporal")
    report_lines.append("")
    report_lines.append(
        "Tabel berikut menampilkan 20 kombinasi dengan gap terpanjang (overall) serta longest internal gap pada periode aktif data."
    )
    report_lines.append("")
    report_lines.append(markdown_table(gap_top))
    report_lines.append("")

    if not gap_df.empty:
        sunday_pattern_count = int(gap_df["pola_missing_hari"].str.contains("MINGGU", na=False).sum())
        saturday_pattern_count = int(gap_df["pola_missing_hari"].str.contains("SABTU", na=False).sum())
        event_overlap_count = int((gap_df["event_overlap_gap_terpanjang"] != "-").sum())
        report_lines.append(f"Kombinasi dengan pola missing dominan Minggu: {sunday_pattern_count}")
        report_lines.append(f"Kombinasi dengan pola missing dominan Sabtu: {saturday_pattern_count}")
        report_lines.append(
            f"Kombinasi dengan gap terpanjang (overall) yang overlap event kalender musiman: {event_overlap_count}"
        )
        report_lines.append(
            "Catatan: gap terpanjang overall didominasi periode di luar cakupan data sumber 2024 (sebelum 2024 dan sesudah 2024),"
            " sehingga untuk gangguan operasional harian lebih relevan membaca kolom longest_internal_gap_hari."
        )
    else:
        report_lines.append("Tidak ada data untuk analisis gap.")
    report_lines.append("")

    report_lines.append("## C. Kualitas Nilai Harga")
    report_lines.append("")
    report_lines.append("### C1. Statistik Deskriptif per Komoditas (harga > 0)")
    report_lines.append("")
    report_lines.append(markdown_table(stat_display))
    report_lines.append("")

    report_lines.append("### C2. Deteksi Outlier (IQR 3x)")
    report_lines.append("")
    report_lines.append(markdown_table(outlier_summary))
    report_lines.append("")
    report_lines.append(f"Total outlier terdeteksi: {len(outliers_export)}")
    report_lines.append("Detail lengkap tersimpan di data/interim/outlier_detail.csv")
    report_lines.append("")

    report_lines.append("Contoh detail outlier (urut rasio tertinggi):")
    report_lines.append("")
    if outlier_lines:
        for line in outlier_lines:
            report_lines.append(f"- {line}")
        if len(outliers_export) > max_report_outliers:
            report_lines.append(
                f"- Ditampilkan {max_report_outliers} baris teratas dari total {len(outliers_export)} outlier. Lihat CSV detail untuk seluruh baris."
            )
    else:
        report_lines.append("- Tidak ada outlier berdasarkan aturan IQR 3x.")
    report_lines.append("")

    report_lines.append("### C3. Nilai Nol dan Negatif")
    report_lines.append("")
    report_lines.append(f"- Jumlah harga = 0: {zero_count}")
    report_lines.append(f"- Jumlah harga < 0: {negative_count}")
    report_lines.append("- Semua nilai 0 dan negatif harus di-flag sebagai kemungkinan besar input error.")
    report_lines.append("")

    report_lines.append("## D. Keputusan Go/No-Go")
    report_lines.append("")
    report_lines.append("### D1. Matriks Keputusan")
    report_lines.append("")
    report_lines.append(markdown_table(decision_display))
    report_lines.append("")
    report_lines.append("Matriks CSV tersimpan di data/interim/audit_summary.csv")
    report_lines.append("")

    report_lines.append("### D2. Rekomendasi Strategi Handling")
    report_lines.append("")
    report_lines.append("- Missing dates: interpolasi linear untuk gap < 3 hari.")
    report_lines.append("- Missing dates: forward-fill untuk gap 3-7 hari.")
    report_lines.append("- Missing dates: set NO_DATA untuk gap > 7 hari.")
    report_lines.append("- Outlier error: ganti dengan rolling median 7 hari di sekitar titik outlier.")
    report_lines.append("- Kota dengan missing > 20%: exclude dari analisis utama, tetap dicatat di appendix.")
    report_lines.append("")

    report_lines.append("### D3. Appendix Kota Kritis")
    report_lines.append("")
    report_lines.append(
        f"Jumlah kota dengan missing > 20% (akumulasi lintas komoditas): {len(critical_cities)} dari {total_cities} kota."
    )
    report_lines.append("Contoh 20 kota paling kritis:")
    report_lines.append("")
    if not critical_cities.empty:
        critical_preview = critical_cities[["kota_std", "missing_pct"]].head(20).copy()
        critical_preview["missing_pct"] = critical_preview["missing_pct"].map(format_pct)
        report_lines.append(markdown_table(critical_preview.rename(columns={"kota_std": "kota"})))
    else:
        report_lines.append("(Tidak ada kota kritis)")
    report_lines.append("")

    report_path = reports_dir / "02_data_audit.md"
    report_path.write_text("\n".join(report_lines), encoding="utf-8")

    print("Audit temporal selesai. Output utama:")
    print(f"- Report markdown: {report_path}")
    print(f"- Decision matrix CSV: {interim_dir / 'audit_summary.csv'}")
    print(f"- Missing heatmap PNG: {heatmap_path}")


if __name__ == "__main__":
    main()