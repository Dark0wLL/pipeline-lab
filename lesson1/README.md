# Занятие 1 — собираем пайплайн вместе с преподавателем

**Что делаем:** проходим всю цепочку от коммита до работающего приложения. Преподаватель показывает шаг на экране — вы повторяете у себя.

Итог: git push → GitHub Actions (lint → test → build → Trivy → GHCR) → JFrog Container Registry (remote-кэш GHCR, staging → release) → docker compose pull/up → smoke-проверка.

## Шаг 0. Подготовка

1. Репозиторий `Dark0wLL/pipeline-lab` создан публичным и пустым.
2. JCR — бесплатная версия Artifactory с поддержкой Docker. Старый `artifactory-oss` не поддерживает Docker-репозитории. Перед запуском нового стенда остановите старый compose-проект командой `docker compose down` (без `-v`, чтобы сохранить данные).
3. Создайте локальный мастер-ключ и не коммитьте его:
   ```bash
   mkdir -p jcr-keys
   openssl rand -hex 32 > jcr-keys/master.key
   chmod 600 jcr-keys/master.key
   ```
4. Создайте PAT classic с `read:packages` и `write:packages` для настройки remote GHCR в Artifactory. Никогда не добавляйте токен в репозиторий.
5. Проверьте JFrog CLI: `jf c show`.

## Шаг 1. Локальный прогон

```bash
cd app
python3 -m venv .venv
. .venv/bin/activate
pip install -r requirements-dev.txt
ruff check .
pytest tests -v
```

Запустите приложение и проверьте его:
```bash
python -m flask --app app run --port 8000 &
curl localhost:8000
curl localhost:8000/health
```

## Шаг 2. Lint и test в GitHub Actions

Основной workflow находится в `.github/workflows/ci.yml`. Он использует checkout, setup-python, Ruff и pytest. В Actions проверьте, что тесты завершились строкой `3 passed`.

## Шаг 3. Сборка Docker

В workflow отдельная job собирает Docker-образ. Тег образа содержит полный SHA коммита, чтобы каждой версии исходного кода соответствовал неизменяемый тег.

## Шаг 4. Trivy

Trivy проверяет образ на CRITICAL-уязвимости и блокирует публикацию, если находит неисправленные критические проблемы. Исторический Dockerfile из задания использовал устаревший Python 3.8 специально; обновите его до поддерживаемого Python 3.12 slim и сравните отчёты Trivy.

## Шаг 5. Публикация в GHCR

Workflow использует автоматически выдаваемый `GITHUB_TOKEN` с разрешением `packages: write`. Образ публикуется в `ghcr.io/dark0wll/pipeline-lab` с тегом SHA и `latest` на main. Сделайте пакет public, чтобы JCR мог кэшировать его без аутентификации.

## Шаг 6. JCR как единая точка входа

В UI JCR примите EULA и задайте Base URL `http://localhost:8081`. Создайте Docker Remote Repository `docker-ghcr` с URL `https://ghcr.io`, затем Docker Virtual Repository `docker`, включив в него `docker-ghcr`. Проверьте pull через `localhost:8081/docker/dark0wll/pipeline-lab:latest`.

## Шаг 7. Deploy

Используйте `docker-compose.deploy.yml`, который скачивает образ через JCR, а не напрямую из GHCR. Проверьте `curl localhost:8080/health`, `curl localhost:8080` и `docker compose ps`.

## В отчёт

Скриншоты: пустой/созданный GitHub repo, зелёный lint-test, Trivy до/после обновления базового образа, GHCR package с тегами, JCR remote/virtual repositories, `curl` и `docker compose ps`.
