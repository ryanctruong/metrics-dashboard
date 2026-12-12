from fastapi import APIRouter

import src.utils.db as db
import src.services.pweb_services as pweb_services

pweb_router = APIRouter()

@pweb_router.get("/pweb/traffic")
def pweb_traffic():
    conn = db.get_connection()
    data = pweb_services.get_sql_data(conn, "traffic.sql")
    conn.close()

    return data

@pweb_router.get("/pweb/metrics")
def pweb_metrics():
    conn = db.get_connection()
    data = pweb_services.get_sql_data(conn, "metrics.sql")
    conn.close()

    return data
