import os

from flask import Flask, jsonify

APP_VERSION = os.environ.get("APP_VERSION", "dev")
RELEASE_NOTE = "Добавлена информация о выпуске приложения"

app = Flask(__name__)


@app.get("/")
def index():
    return jsonify(
        service="demo-app",
        version=APP_VERSION,
        release_note=RELEASE_NOTE,
    )


@app.get("/health")
def health():
    return jsonify(status="ok")
