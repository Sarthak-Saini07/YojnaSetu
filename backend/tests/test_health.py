from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)


def test_root_endpoint():
    response = client.get("/")
    assert response.status_code == 200
    data = response.json()
    assert "message" in data
    assert data["version"] == "1.0.0"


def test_health_endpoint():
    response = client.get("/health")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "ok"
    assert "uptime" in data and isinstance(data["uptime"], (int, float))
    assert data["uptime"] >= 0
    assert data["service"] == "Government Scheme Recommendation System API"
    assert "database" in data
    assert data["database"]["database_name"] in ("government_scheme_db", "government_schemes", "govt_scheme_db")


def test_api_health_endpoint():
    response = client.get("/api/health")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "ok"
