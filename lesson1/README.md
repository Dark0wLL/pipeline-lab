# Занятие 1 — собираем пайплайн вместе с преподавателем

**Что делаем:** проходим всю цепочку от коммита до работающего приложения. Преподаватель показывает шаг на экране — вы повторяете у себя.

Итог: git push → GitHub Actions (lint → test → build → Trivy → GHCR) → JFrog Container Registry (remote-кэш GHCR, staging → release) → docker compose pull/up → smoke-проверка.

## Шаг 0. Подготовка

1. Репозиторий `Dark0wLL/pipeline-lab` создан публичным.
2. JCR — бесплатная версия Artifactory с поддержкой Docker. Старый `artifactory-oss` не поддерживает Docker-репозитории. Перед запуском нового стенда остановите старый compose-проект командой `docker compose down` (без `-v`, чтобы сохранить данные).
3. Создайте локальный env-файл и master key:
   ```bash
   cp .env.example .env
   # Измените JCR_POSTGRES_PASSWORD в .env.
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

Запустите приложение в режиме разработки и проверьте его:
```bash
python -m flask --app app run --port 8000 &
curl localhost:8000
curl localhost:8000/health
kill %1
```

В контейнере используется Gunicorn; встроенный Flask server применяется только для локального dev-запуска.

## Шаг 2. Lint и test в GitHub Actions

Основной workflow находится в `.github/workflows/ci.yml`. Он использует checkout, setup-python, Ruff и pytest. В Actions проверьте, что тесты завершились строкой `5 passed`.

## Шаг 3. Сборка Docker

В workflow отдельная job собирает Docker-образ. SHA-тег однозначно связывает образ с коммитом. Docker-слои кешируются через BuildKit/GitHub Actions cache.

## Шаг 4. Trivy

Trivy проверяет образ на CRITICAL и HIGH уязвимости и блокирует публикацию, если находит неисправленные проблемы выбранных уровней. В сканировании включены `ignore-unfixed: true` и корневой `.trivyignore`.

Исторический Dockerfile из задания использовал устаревший Python 3.8 специально. В итоговом Dockerfile используется поддерживаемый Python 3.12 slim и обновляются системные пакеты.

## Шаг 5. Публикация в GHCR

Workflow использует автоматически выдаваемый `GITHUB_TOKEN` с разрешением `packages: write`. Образ публикуется в `ghcr.io/dark0wll/pipeline-lab` с тегом SHA, SemVer для Git-тегов и `latest` только на main. Сделайте пакет public, чтобы JCR мог кэшировать его без аутентификации.

## Шаг 6. JCR как единая точка входа

В UI JCR примите EULA и задайте Base URL `http://localhost:8081`. Создайте Docker Remote Repository `docker-ghcr` с URL `https://ghcr.io`, затем Docker Virtual Repository `docker`, включив в него `docker-ghcr`.

Проверьте pull через `localhost:8081/docker/dark0wll/pipeline-lab:latest`.

## Шаг 7. Deploy

Используйте `docker-compose.deploy.yml`, который скачивает образ из JCR release-репозитория, а не напрямую из GHCR. Проверьте `curl localhost:8080/health`, `curl localhost:8080` и `docker compose ps`.

## В отчёт

Скриншоты:
- GitHub repo после первого push;
- зелёный lint-test;
- Trivy до и после обновления base image;
- GHCR package с SHA/SemVer/latest tags;
- JCR remote/virtual repositories;
- вывод `curl` и `docker compose ps`;
- запуск контейнера от пользователя `app` (при необходимости — `docker inspect`).
