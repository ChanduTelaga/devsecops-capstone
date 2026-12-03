import os
import time

from flask import Flask, Response, jsonify, request, g
from prometheus_client import Counter, Histogram, generate_latest
from prometheus_client import CONTENT_TYPE_LATEST

app = Flask(__name__)
APP_VERSION = os.getenv("APP_VERSION", "1.0.0")

REQUEST_COUNT = Counter("app_http_requests_total", "Total HTTP requests",
                        ["method", "endpoint", "status"])
REQUEST_DURATION = Histogram("app_http_request_duration_seconds",
                             "HTTP request duration in seconds", ["endpoint"])

@app.before_request
def start_timer():
    g.start_time = time.perf_counter()

@app.after_request
def record_metrics(response):
    if request.path != "/metrics":
        endpoint = request.url_rule.rule if request.url_rule else "unmatched"
        REQUEST_COUNT.labels(request.method, endpoint, str(response.status_code)).inc()
        REQUEST_DURATION.labels(endpoint).observe(time.perf_counter() - g.start_time)
    return response

@app.get("/")
def home():
    return jsonify(application="DevSecOps Capstone", version=APP_VERSION,
                   message="Application is running")

@app.get("/health")
def health():
    # Test-only fault switch: the "bad" image sets this to true so we can practise rollback.
    if os.getenv("SIMULATE_UNHEALTHY", "false").lower() == "true":
        return jsonify(status="unhealthy"), 503
    return jsonify(status="healthy"), 200

@app.get("/version")
def version():
    return jsonify(version=APP_VERSION), 200

@app.get("/metrics")
def metrics():
    return Response(generate_latest(), mimetype=CONTENT_TYPE_LATEST)

if __name__ == "__main__":
    app.run(host="127.0.0.1", port=8000, debug=False)
