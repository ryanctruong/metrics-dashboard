from fastapi import APIRouter

import config
import src.utils.db as db
import server.src.utils.cloud_run_health as cloud_run_health

overview_router = APIRouter()

@overview_router.get("/overview/pweb-traffic")
def overview_traffic():
    conn = db.get_connection()
    data = db.get_sql_data(conn, "pweb_traffic.sql")
    conn.close()

    return data

@overview_router.get("/overview/gcp-stats")
def overview_gcp_stats():
    data = db.get_gcp_data("gcp_stats.sql")
    data.update(cloud_run_health.get_cloud_run_health(config.GCP_PROJECT_ID, config.GCP_CLOUD_RUN_REGIONS))
    return data
