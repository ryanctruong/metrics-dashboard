import os
from pathlib import Path

from dotenv import load_dotenv

SERVER_DIR = Path(__file__).resolve().parent
load_dotenv(SERVER_DIR / ".env")

DATABASE_URL = os.environ["DATABASE_URL"]
GCP_PROJECT_ID = os.environ["GCP_PROJECT_ID"]
GCP_BILLING_TABLE = os.environ["GCP_BILLING_TABLE"]
GCP_INFERENCE_LOGS_VIEW = os.getenv("GCP_INFERENCE_LOGS_VIEW")
GCP_CLOUD_RUN_REGIONS = [
    region.strip()
    for region in os.getenv("GCP_CLOUD_RUN_REGIONS", "us-central1").split(",")
    if region.strip()
]
