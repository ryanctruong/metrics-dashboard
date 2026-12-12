from pathlib import Path

def get_sql_data(conn, query):
    with conn.cursor() as cur:
        query_path = Path(__file__).resolve().parents[2] / "queries"  / query
        with open(query_path) as file:
            cur.execute(file.read())

        columns = [column.name for column in cur.description]
        return dict(zip(columns, cur.fetchone()))