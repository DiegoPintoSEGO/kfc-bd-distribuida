import datetime
import decimal
import json
import os
import re
import sys
import pyodbc

# The bridge exchanges JSON with Node.js over stdout. On Windows, Python may
# otherwise use the active console code page (for example cp1252), which cannot
# encode every character returned by SQL Server and can terminate the worker.
if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="backslashreplace")

SERVER = os.environ.get("DB_SERVER", r"localhost\SQLDEV")
DATABASE = os.environ.get("DB_NAME", "KFC_Sierra")
DRIVER = os.environ.get("DB_ODBC_DRIVER", "ODBC Driver 17 for SQL Server")


def get_conn():
    drivers = [DRIVER, "ODBC Driver 18 for SQL Server", "ODBC Driver 17 for SQL Server", "SQL Server"]
    last_err = None
    for drv in drivers:
        try:
            conn_str = (
                f"DRIVER={{{drv}}};SERVER={SERVER};DATABASE={DATABASE};"
                "Trusted_Connection=yes;TrustServerCertificate=yes;"
            )
            conn = pyodbc.connect(conn_str, autocommit=True)
            return conn
        except Exception as e:
            last_err = e
    raise last_err


def serialize_val(v):
    if isinstance(v, (datetime.datetime, datetime.date)):
        return v.isoformat()
    if isinstance(v, decimal.Decimal):
        return float(v)
    if isinstance(v, bytes):
        return v.decode("utf-8", errors="replace")
    return v


def prepare_sql_and_params(query_text: str, params: dict):
    """Replace @paramName placeholders with ? in order of appearance, handling string literals safely."""
    ordered_values = []
    pattern = re.compile(r"'[^']*'|@([A-Za-z_][A-Za-z0-9_]*)")

    def repl(match):
        pname = match.group(1)
        if pname is None:
            return match.group(0)
        if pname in params:
            ordered_values.append(params[pname])
            return "?"
        return match.group(0)

    sql_q = pattern.sub(repl, query_text)
    return sql_q, ordered_values


def fetch_cursor_rows(cursor):
    if cursor.description is None:
        return []
    cols = [c[0] for c in cursor.description]
    rows = []
    for row in cursor.fetchall():
        rows.append({cols[i]: serialize_val(row[i]) for i in range(len(cols))})
    return rows


def main():
    conn = get_conn()
    sys.stdout.write(json.dumps({"ready": True}) + "\n")
    sys.stdout.flush()

    for line in sys.stdin:
        line = line.strip()
        if not line:
            continue
        req = json.loads(line)
        req_id = req.get("id")
        op = req.get("op")
        try:
            if op == "begin":
                conn.autocommit = False
                resp = {"id": req_id, "ok": True}
            elif op == "commit":
                conn.commit()
                conn.autocommit = True
                resp = {"id": req_id, "ok": True}
            elif op == "rollback":
                conn.rollback()
                conn.autocommit = True
                resp = {"id": req_id, "ok": True}
            elif op == "query":
                sql_q, vals = prepare_sql_and_params(req["sql"], req.get("params") or {})
                cur = conn.cursor()
                cur.execute("SET NOCOUNT ON;\n" + sql_q, vals)
                rows = fetch_cursor_rows(cur)
                while cur.nextset():
                    next_rows = fetch_cursor_rows(cur)
                    if next_rows:
                        rows = next_rows
                cur.close()
                resp = {"id": req_id, "ok": True, "recordset": rows}
            elif op == "exec":
                proc = req["proc"]
                params = req.get("params") or {}
                placeholders = ", ".join([f"@{k}=?" for k in params.keys()])
                sql_q = f"SET NOCOUNT ON; EXEC {proc} {placeholders}"
                cur = conn.cursor()
                cur.execute(sql_q, list(params.values()))
                rows = fetch_cursor_rows(cur)
                while cur.nextset():
                    next_rows = fetch_cursor_rows(cur)
                    if next_rows:
                        rows = next_rows
                cur.close()
                resp = {"id": req_id, "ok": True, "recordset": rows}
            else:
                resp = {"id": req_id, "ok": False, "error": f"Unknown op {op}"}
        except Exception as exc:
            resp = {"id": req_id, "ok": False, "error": str(exc)}

        sys.stdout.write(json.dumps(resp, ensure_ascii=False) + "\n")
        sys.stdout.flush()


if __name__ == "__main__":
    main()
