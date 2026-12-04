from fastapi.testclient import TestClient

from backend.app.main import app


client = TestClient(app)


def test_health_checks_database():
    response = client.get("/health")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_metrics_endpoint_requires_bearer_token(monkeypatch):
    monkeypatch.setenv("PROMETHEUS_TOKEN", "test-token")

    unauthorized = client.get("/metrics")
    authorized = client.get(
        "/metrics",
        headers={"Authorization": "Bearer test-token"},
    )

    assert unauthorized.status_code == 401
    assert authorized.status_code == 200
    assert "http_requests_total" in authorized.text