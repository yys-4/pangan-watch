import os
import json
import hashlib
from datetime import datetime, timezone
from pathlib import Path

from azure.storage.blob import BlobServiceClient

CONN_STR = os.environ["AZURE_STORAGE_CONNECTION_STRING"]
client = BlobServiceClient.from_connection_string(CONN_STR)

UPLOAD_MANIFEST = []


def upload_file(local_path: str, container: str, blob_name: str):
    local = Path(local_path)
    if not local.exists():
        print(f"  [SKIP] file lokal tidak ada: {local_path}")
        return

    # Checksum disimpan di manifest untuk jejak integritas artefak.
    md5 = hashlib.md5(local.read_bytes()).hexdigest()
    size_kb = local.stat().st_size / 1024

    blob = client.get_blob_client(container=container, blob=blob_name)
    with open(local_path, "rb") as f:
        blob.upload_blob(f, overwrite=True)

    # Validasi cepat pasca-upload: cek metadata size, tidak perlu pull isi blob.
    props = blob.get_blob_properties()
    assert props.size == local.stat().st_size, "Size blob tidak match dengan file lokal setelah upload"

    print(f"  [OK] upload sukses: {blob_name} -> {container} ({size_kb:.1f} KB)")
    UPLOAD_MANIFEST.append({
        "local_path": local_path,
        "container": container,
        "blob_name": blob_name,
        "size_kb": round(size_kb, 1),
        "md5": md5,
        "uploaded_at": datetime.now(timezone.utc).isoformat(),
        "blob_url": blob.url,
    })


print("=== Upload raw data ===")
upload_file("./data/raw/harga_pangan_kemendag_2022.csv", "raw-data", "kemendag/harga_2022.csv")
upload_file("./data/raw/harga_pangan_kemendag_2023.csv", "raw-data", "kemendag/harga_2023.csv")
upload_file("./data/raw/harga_pangan_kemendag_2024.csv", "raw-data", "kemendag/harga_2024.csv")
upload_file("./data/raw/cuaca_bmkg_kota.csv", "raw-data", "bmkg/cuaca_kota.csv")
upload_file("./data/raw/produksi_padi_bps.csv", "raw-data", "bps/produksi_padi.csv")
upload_file("./data/raw/kalender_musiman.csv", "raw-data", "kalender/musiman.csv")

print("\n=== Upload processed data ===")
upload_file("./data/processed/harga_pangan_master.parquet", "processed-data", "master/harga_master.parquet")
upload_file("./data/processed/harga_pangan_master.csv", "processed-data", "master/harga_master.csv")

print("\n=== Upload EDA reports ===")
for fig_path in Path("./reports/figures/").glob("*.png"):
    upload_file(str(fig_path), "processed-data", f"eda_figures/{fig_path.name}")

# Manifest upload dipakai untuk audit artefak dan traceability pipeline.
with open("./infra/upload_manifest.json", "w") as f:
    json.dump(
        {
            "uploaded_at": datetime.now(timezone.utc).isoformat(),
            "total_files": len(UPLOAD_MANIFEST),
            "files": UPLOAD_MANIFEST,
        },
        f,
        indent=2,
    )
print(f"\nManifest tersimpan: {len(UPLOAD_MANIFEST)} file berhasil diupload")
