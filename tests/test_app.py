import main

def test_home_endpoint():
    r = main.app.test_client().get("/")
    assert r.status_code == 200
    assert r.json["application"] == "DevSecOps Capstone"
    assert r.json["version"] == "1.0.0"

def test_health_endpoint():
    r = main.app.test_client().get("/health")
    assert r.status_code == 200 and r.json["status"] == "healthy"

def test_version_endpoint():
    r = main.app.test_client().get("/version")
    assert r.status_code == 200 and r.json["version"] == "1.0.0"

def test_metrics_endpoint():
    c = main.app.test_client()
    c.get("/")
    r = c.get("/metrics")
    assert r.status_code == 200
    assert b"app_http_requests_total" in r.data
    assert b"app_http_request_duration_seconds" in r.data

def test_unknown_endpoint_returns_404():
    assert main.app.test_client().get("/does-not-exist").status_code == 404

def test_health_can_simulate_failure(monkeypatch):
    monkeypatch.setenv("SIMULATE_UNHEALTHY", "true")
    assert main.app.test_client().get("/health").status_code == 503
