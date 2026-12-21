from app import app


def test_index_returns_200():
    app.config["TESTING"] = True
    response = app.test_client().get("/")
    assert response.status_code == 200


def test_index_contains_service_and_version():
    app.config["TESTING"] = True
    payload = app.test_client().get("/").get_json()
    assert payload["service"] == "demo-app"
    assert "version" in payload


def test_health_returns_ok():
    app.config["TESTING"] = True
    payload = app.test_client().get("/health").get_json()
    assert payload == {"status": "ok"}


def test_index_contains_release_note():
    app.config["TESTING"] = True

    payload = app.test_client().get("/").get_json()

    assert payload["release_note"] == "Добавлена информация о выпуске приложения"
