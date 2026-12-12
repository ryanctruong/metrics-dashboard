from fastapi import APIRouter

import src.utils.db as db

overview_router = APIRouter()

@overview_router.get("/overview/metrics")
def overview_metrics():
    conn = db.get_connection()
    data = db.get_sql_data(conn, "metrics.sql")
    conn.close()

    return data

@overview_router.get("/overview/traffic")
def overview_traffic():
    conn = db.get_connection()
    data = db.get_sql_data(conn, "traffic.sql")
    conn.close()

    return data
