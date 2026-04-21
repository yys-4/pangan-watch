import azure.functions as func
import json
import os
import sys

from datetime import datetime, timezone


def _slug(value: str) -> str:
    return value.strip().lower().replace(" ", "_")


def _ensure_local_site_packages():
    repo_local = os.path.normpath(
        os.path.join(os.path.dirname(__file__), "..", ".python_packages", "lib", "site-packages")
    )
    runtime_local = "/home/site/wwwroot/.python_packages/lib/site-packages"

    for candidate in [repo_local, runtime_local]:
        if os.path.isdir(candidate) and candidate not in sys.path:
            sys.path.insert(0, candidate)


def _get_blob_client():
    _ensure_local_site_packages()
    from azure.storage.blob import BlobServiceClient

    conn_str = os.environ.get("STORAGE_CONNECTION_STRING", "").strip()
    if conn_str:
        return BlobServiceClient.from_connection_string(conn_str)

    # Fallback ke Key Vault untuk setup yang pakai managed identity (tanpa conn string di env).
    from azure.identity import DefaultAzureCredential
    from azure.keyvault.secrets import SecretClient

    kv_url = os.environ.get("KEY_VAULT_URL", "").strip()
    if not kv_url:
        raise RuntimeError("STORAGE_CONNECTION_STRING dan KEY_VAULT_URL tidak tersedia")

    credential = DefaultAzureCredential()
    kv_client = SecretClient(vault_url=kv_url, credential=credential)
    conn_str = kv_client.get_secret("STORAGE-CONNECTION-STRING").value
    return BlobServiceClient.from_connection_string(conn_str)


def _load_latest_prediction(komoditas: str, kota: str, horizon: int):
    blob_client = _get_blob_client()
    container = os.environ.get("PREDICTIONS_CONTAINER", "predictions")
    prefix = f"{_slug(komoditas)}/{_slug(kota)}/"

    blobs = sorted(blob_client.get_container_client(container).list_blobs(name_starts_with=prefix), key=lambda b: b.name)
    if not blobs:
        raise FileNotFoundError(f"Belum ada prediksi untuk prefix {prefix}")

    latest_blob_name = blobs[-1].name
    blob = blob_client.get_blob_client(container=container, blob=latest_blob_name)
    data = json.loads(blob.download_blob().readall())

    if isinstance(data, dict) and isinstance(data.get("predictions"), list):
        data["predictions"] = data["predictions"][:horizon]
        data["source_blob"] = latest_blob_name
        data["served_at"] = datetime.now(timezone.utc).isoformat()

    return data


def main(req: func.HttpRequest) -> func.HttpResponse:
    # CORS dibuka via env supaya domain frontend bisa diganti tanpa redeploy.
    headers = {
        "Access-Control-Allow-Origin": os.environ.get("ALLOWED_ORIGIN", "*"),
        "Content-Type": "application/json",
    }

    try:
        # Default query param dipakai untuk smoke test endpoint saat param tidak dikirim.
        komoditas = req.params.get("komoditas", "Beras Medium")
        kota = req.params.get("kota", "Nasional")
        horizon = int(req.params.get("horizon", "7"))  # horizon prediksi (hari)

        if horizon not in [7, 14, 30]:
            return func.HttpResponse(
                json.dumps({"error": "horizon harus 7, 14, atau 30"}),
                status_code=400,
                headers=headers,
            )

        try:
            data = _load_latest_prediction(komoditas, kota, horizon)
        except FileNotFoundError as not_found:
            return func.HttpResponse(
                json.dumps({"error": str(not_found)}),
                status_code=404,
                headers=headers,
            )
        except Exception as storage_error:
            return func.HttpResponse(
                json.dumps({"error": f"Gagal membaca prediksi: {storage_error}"}),
                status_code=500,
                headers=headers,
            )

        return func.HttpResponse(
            json.dumps(data, ensure_ascii=False), status_code=200, headers=headers
        )

    except Exception as e:
        return func.HttpResponse(
            json.dumps({"error": str(e)}), status_code=500, headers=headers
        )
