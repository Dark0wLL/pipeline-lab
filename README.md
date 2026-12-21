# Лабораторная: сквозной пайплайн — от коммита до деплоя

**Что делаем:** связываем Git, Docker, CI/CD, GitHub Container Registry (GHCR), JFrog Container Registry (JCR) и сканирование уязвимостей в одну рабочую цепочку:

```
git push → GitHub Actions: lint → test → build → Trivy → push в GHCR
                                                        ↓
                            Artifactory/JCR (remote-кэш GHCR, staging → release)
                                                        ↓
                            docker compose pull → up → smoke-проверка
```

Без Kubernetes: деплоим локально через Docker Compose.

## Структура

- `lesson1/README.md` — настройка полной цепочки вместе с преподавателем.
- `lesson2/task01-cache` … `lesson2/task08-full-cycle` — восемь самостоятельных заданий.
- `app/` — demo Flask-приложение, Dockerfile и тесты.
- `templates/` — шаблон deploy compose, пример `.trivyignore` и намеренно сломанный workflow для task04.
- `.github/workflows/ci.yml` — основной GitHub Actions pipeline.

## Подготовка

Требуются Git, Docker Desktop или Colima, Python 3.10+, GitHub-аккаунт и JFrog CLI.

**Важно про JCR:** эта лабораторная использует JFrog Container Registry (JCR), поскольку предыдущий образ `artifactory-oss` не поддерживает Docker-репозитории. Два стенда используют порты 8081/8082 одновременно, поэтому остановите старый compose-проект командой `docker compose down` (без `-v`) перед запуском этого стенда. Это сохраняет его volumes и данные.

Для локального стенда создайте ключ, который нельзя коммитить в публичный GitHub-репозиторий:

```bash
mkdir -p jcr-keys
openssl rand -hex 32 > jcr-keys/master.key
chmod 600 jcr-keys/master.key
```

Затем запускайте JCR:

```bash
docker compose up -d
docker compose ps
```

Примите EULA в UI `http://localhost:8082` и установите Base URL `http://localhost:8081`.

## Оценка

Занятие 2: task01–task02 — 2 балла; task03 — 4; task04 — 5; task05 — 6; task06 — 7; task07 — 8; task08 — 9. Занятия 1 и 2 полностью — 10 баллов.

## Что сдаём

Один отчёт: по занятию 1 — скриншоты каждого этапа; по занятию 2 — артефакты каждого задания (перечислены в конце соответствующих README).

Подробные инструкции находятся в `lesson1/` и `lesson2/`.
