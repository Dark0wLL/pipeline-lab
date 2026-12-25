# Лабораторная: сквозной CI/CD-пайплайн — от коммита до деплоя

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
- `app/` — demo Flask-приложение, Dockerfile, зависимости и тесты.
- `templates/` — шаблон deploy compose, пример `.trivyignore` и намеренно сломанный workflow для task04.
- `.github/workflows/ci.yml` — основной GitHub Actions pipeline.
- `scripts/jcr-release-cycle.sh` — помощник для promotion, deployment и rollback в JCR.
- `evidence/README.md` — список доказательств, которые нужно приложить к отчёту.

## Pipeline

- На push в `main` и по Git-тегам `v*` запускаются lint, tests, Docker build, Trivy, GHCR push и smoke-test.
- На Pull Request в `main` запускаются только lint и tests. Образы из PR не публикуются.
- Права GitHub Actions ограничены на уровне jobs: публикация GHCR доступна только job `docker`, чтение образов — `smoke`.
- Для сборки используются pip cache и BuildKit/GitHub Actions layer cache.
- Trivy проверяет `CRITICAL,HIGH`, учитывает `ignore-unfixed` и корневой `.trivyignore`.
- Docker-контейнер запускает приложение через Gunicorn от непривилегированного пользователя.

### Подготовка локального JCR

Скопируйте пример переменных, задайте свой локальный пароль PostgreSQL и создайте master key:

```bash
cp .env.example .env
# Отредактируйте .env и задайте уникальный JCR_POSTGRES_PASSWORD.
mkdir -p jcr-keys
openssl rand -hex 32 > jcr-keys/master.key
chmod 600 jcr-keys/master.key
docker compose up -d
docker compose ps
```

Файлы `.env` и `jcr-keys/` исключены из Git. Не загружайте пароли, PAT, JCR master key или конфигурацию JFrog CLI в публичный репозиторий.

**Если JCR уже запускался со старым volume PostgreSQL:** переменная `POSTGRES_PASSWORD` применяется Postgres только при первичной инициализации пустого volume. Новый пароль из `.env` должен совпадать с паролем существующей роли. Либо оставьте прежнее значение в `.env`, либо измените пароль роли интерактивно:

```bash
docker compose exec postgres psql -U artifactory -d artifactory
```

В консоли `psql` выполните `\\password artifactory` и введите тот же новый пароль, который указан в `.env`. Затем выйдите командой `\\q` и перезапустите JCR: `docker compose up -d`. Не удаляйте volumes только ради смены пароля — там находятся данные JCR.

### Проверка отрицательного smoke-сценария

Чтобы убедиться, что smoke-test действительно блокирует приложение с HTTP 500:

1. Открой GitHub → Actions → `ci` → Run workflow.
2. Выбери ветку `main`.
3. Установи `simulate_smoke_failure = true`.
4. Запусти workflow. Job `smoke-test` должна завершиться ошибкой на проверке `/health`, а cleanup всё равно удалит контейнер.
5. Для обычного зелёного прогона запусти workflow повторно с параметром `false`.

Это специальный ручной тест. На обычных push и релизных тегах он выключен.

## Подготовка

Требуются Git, Docker Desktop или Colima, Python 3.12+, GitHub-аккаунт и JFrog CLI.

**Важно про JCR:** эта лабораторная использует JFrog Container Registry (JCR), поскольку предыдущий образ `artifactory-oss` не поддерживает Docker-репозитории. Два стенда используют порты 8081/8082 одновременно, поэтому остановите старый compose-проект командой `docker compose down` (без `-v`) перед запуском этого стенда. Это сохраняет его volumes и данные.

## Оценка

Занятие 2: task01–task02 — 2 балла; task03 — 4; task04 — 5; task05 — 6; task06 — 7; task07 — 8; task08 — 9. Занятия 1 и 2 полностью — 10 баллов.

## Что сдаём

Один отчёт: по занятию 1 — скриншоты каждого этапа; по занятию 2 — артефакты каждого задания (перечислены в конце соответствующих README).

Подробные инструкции находятся в `lesson1/` и `lesson2/`.
