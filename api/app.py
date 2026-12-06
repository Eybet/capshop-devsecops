import json
import logging
import os
import sys
import time

import psycopg2
import redis
from flask import Flask, Response, jsonify, request
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Histogram, generate_latest

app = Flask(__name__)


class JsonFormatter(logging.Formatter):
    """Logs structurés (une ligne JSON par événement) : faciles à centraliser."""

    def format(self, record):
        return json.dumps({
            "ts": self.formatTime(record, "%Y-%m-%dT%H:%M:%S"),
            "level": record.levelname,
            "msg": record.getMessage(),
        })


_handler = logging.StreamHandler(sys.stdout)
_handler.setFormatter(JsonFormatter())
app.logger.handlers = [_handler]
app.logger.setLevel(logging.INFO)

REQUESTS = Counter("capshop_requests_total", "Requêtes HTTP", ["route", "status"])
LATENCY = Histogram("capshop_request_seconds", "Latence des requêtes", ["route"])


def read_secret(name):
    """Lit NAME_FILE (secret monté en fichier) ou, à défaut, la variable NAME."""
    path = os.environ.get(name + "_FILE")
    if path:
        with open(path, encoding="utf-8") as f:
            return f.read().strip()
    return os.environ[name]


def db():
    return psycopg2.connect(
        host=os.environ["DB_HOST"],
        dbname=os.environ["POSTGRES_DB"],
        user=os.environ["POSTGRES_USER"],
        password=read_secret("POSTGRES_PASSWORD"),
        connect_timeout=3,
    )


def cache():
    return redis.Redis(host=os.environ["REDIS_HOST"], port=6379, socket_timeout=2)


@app.before_request
def _start_timer():
    request._t0 = time.time()


@app.after_request
def _record(resp):
    route = request.url_rule.rule if request.url_rule else "inconnue"
    REQUESTS.labels(route, resp.status_code).inc()
    LATENCY.labels(route).observe(time.time() - request._t0)
    return resp


@app.route("/health")
def health():
    """Liveness : le processus répond (ne teste pas les dépendances)."""
    return jsonify(status="ok")


@app.route("/ready")
def ready():
    """Readiness : l'application peut servir (base et cache joignables)."""
    problems = []
    try:
        with db() as conn, conn.cursor() as cur:
            cur.execute("SELECT 1")
    except Exception as exc:  # noqa: BLE001
        problems.append("db: %s" % exc.__class__.__name__)
    try:
        cache().ping()
    except Exception as exc:  # noqa: BLE001
        problems.append("cache: %s" % exc.__class__.__name__)
    if problems:
        app.logger.error("not ready: %s", ", ".join(problems))
        return jsonify(status="degraded", problems=problems), 503
    return jsonify(status="ready")


@app.route("/produits")
def produits():
    with db() as conn, conn.cursor() as cur:
        cur.execute("SELECT id, nom, prix FROM produits ORDER BY id")
        rows = [{"id": r[0], "nom": r[1], "prix": float(r[2])} for r in cur.fetchall()]
    app.logger.info("produits servis: %d", len(rows))
    return jsonify(rows)


@app.route("/visites")
def visites():
    return jsonify(visites=cache().incr("visites"))


@app.route("/metrics")
def metrics():
    return Response(generate_latest(), mimetype=CONTENT_TYPE_LATEST)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)


# just for Q6 :)