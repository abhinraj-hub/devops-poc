import os
import psycopg2
from flask import Flask, jsonify
from prometheus_client import Counter, generate_latest

app = Flask(__name__)
hits = Counter("app_requests_total", "Total visit requests")

def db():
    return psycopg2.connect(host=os.environ["DB_HOST"], dbname="appdb",
        user="appuser", password=os.environ["DB_PASSWORD"], connect_timeout=2)

@app.get("/api/health")
def health():
    return "ok"

@app.get("/api/ready")
def ready():
    db().close()
    return "ready"

@app.get("/api/visits")
def visits():
    hits.inc()
    conn = db()
    with conn, conn.cursor() as cur:
        cur.execute("CREATE TABLE IF NOT EXISTS visits (id SERIAL)")
        cur.execute("INSERT INTO visits DEFAULT VALUES")
        cur.execute("SELECT COUNT(*) FROM visits")
        count = cur.fetchone()[0]
    conn.close()
    app.logger.warning("visit %s", count)
    return jsonify(visits=count)

@app.get("/metrics")
def metrics():
    return generate_latest(), 200, {"Content-Type": "text/plain"}
