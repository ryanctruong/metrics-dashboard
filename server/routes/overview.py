from fastapi import APIRouter

import src.utils.db as db

overview_router = APIRouter()

@overview_router.get("/overview/pweb-traffic")
def overview_traffic():
    conn = db.get_connection()
    data = db.get_sql_data(conn, "pweb_traffic.sql")
    conn.close()

    return data
