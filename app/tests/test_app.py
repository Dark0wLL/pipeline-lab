import pytest

import app as app_module


@pytest.fixture()
def client():
    app_module.app.config.update(TESTING=True)
    with app_module.app.test_client() as test_client:
        yield test_client


def test_index_returns_200(client):
    response = client.get("/")
    assert response.status_code == 200


def test_index_contains_service_and_version(client):
    payload = client.get("/").get_json()
    assert payload["service"] == "demo-app"
    assert payload["version"] == app_module.APP_VERSION


def test_health_returns_ok(client):
    response = client.get("/health")
    assert response.status_code == 200
    assert response.get_json() == {"status": "ok"}


def test_index_contains_release_note(client):
    payload = client.get("/").get_json()
    assert payload["release_note"] == "Добавлена информация о выпуске приложения"


def test_version_can_be_overridden(client, monkeypatch):
    monkeypatch.setattr(app_module, "APP_VERSION", "test-version")
    payload = client.get("/").get_json()
    assert payload["version"] == "test-version"
