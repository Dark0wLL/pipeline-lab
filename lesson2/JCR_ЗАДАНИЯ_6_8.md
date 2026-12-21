# Памятка: задания 6–8 — JCR, promotion, deploy и rollback

Эта инструкция дополняет README заданий. Она не подменяет реальные проверки: в отчёт нужно вставить фактический вывод команд и скриншоты локального JCR.

## 1. Дождаться готовности JCR

После `docker compose up -d` статус `health: starting` нормален на этапе запуска. Проверяй готовность так:

```bash
cd ~/pipeline-lab
until curl -fsS http://localhost:8082/router/api/v1/system/health >/dev/null; do
  echo "JCR ещё запускается..."
  sleep 5
done
docker compose ps
```

Если JCR не готов несколько минут, посмотри журнал:

```bash
docker compose logs --tail=100 artifactory
docker compose logs --tail=60 postgres
```

## 2. Первый вход и настройки JCR

Открой в браузере http://localhost:8082.

Для первого входа JCR использует `admin / password`. При первом входе мастер попросит изменить пароль. Не используй пароль от старого Artifactory: у нового JCR отдельный том с данными.

В мастере:
1. Измени пароль администратора.
2. Прими EULA.
3. Укажи Base URL: `http://localhost:8081`.
4. На шаге типов репозиториев выбери Docker и заверши настройку.

В настройках Artifactory проверь Docker Access Method: **Repository Path**. Для этого стенда Docker-образы будут иметь адреса вида `localhost:8081/ИМЯ_РЕПОЗИТОРИЯ/ИМЯ_ОБРАЗА:ТЕГ`.

## 3. Создать репозитории в JCR

В Administration → Repositories создай следующие Docker-репозитории.

| Тип | Имя | Настройка |
|---|---|---|
| Remote | `docker-ghcr` | URL: `https://ghcr.io`; для приватного GHCR-пакета добавь GitHub username и PAT с `read:packages` |
| Virtual | `docker` | Включи `docker-ghcr` в список Included |
| Local | `docker-staging-local` | Оставь стандартные настройки Docker |
| Local | `docker-release-local` | Оставь стандартные настройки Docker |

Пакет GHCR должен быть публичным либо remote-репозиторий должен иметь PAT с правом чтения пакетов. PAT и пароль не добавляй в Git.

## 4. Подключить JFrog CLI и Docker

Сначала добавь отдельное подключение JFrog CLI к новому JCR. Команда откроет интерактивные вопросы и не требует вставлять пароль в командную строку:

```bash
jf config add pipeline-lab-jcr
```

Введи URL `http://localhost:8082`, выбери подходящий метод авторизации и введи актуальные учётные данные JCR. Затем:

```bash
jf config use pipeline-lab-jcr
jf config show pipeline-lab-jcr
jf rt ping
docker login localhost:8081
```

Для Docker введи имя пользователя и пароль JCR. Это отдельный вход в Docker Registry.

## 5. Выпустить 1.0.0 и выполнить задание 6

Обнови локальную копию репозитория:

```bash
cd ~/pipeline-lab
git pull --ff-only origin main
git status
```

Проверь, что тега ещё нет:

```bash
git tag --list 'v1.0.0'
```

Если команда ничего не вывела, создай релизный тег и отправь его в GitHub:

```bash
git tag -a v1.0.0 -m "Релиз версии 1.0.0"
git push origin v1.0.0
```

Открой GitHub → Actions и дождись успешного запуска для тега `v1.0.0`. Убедись, что в GHCR опубликован тег `1.0.0`.

Затем из каталога `~/pipeline-lab` выполни:

```bash
bash scripts/jcr-release-cycle.sh promote 1.0.0
bash scripts/jcr-release-cycle.sh deploy 1.0.0
```

Скрипт скачивает образ через виртуальный репозиторий `docker`, отправляет его в staging, запускает `jf rt docker-promote --copy`, проверяет наличие образа в release и разворачивает его только из `docker-release-local`.

## 6. Выпустить 1.0.1 и выполнить задания 7–8

После успешного запуска 1.0.0 создай следующий релизный тег:

```bash
git tag -a v1.0.1 -m "Релиз версии 1.0.1"
git push origin v1.0.1
```

Дождись успешного GitHub Actions для тега `v1.0.1`, затем выполни:

```bash
bash scripts/jcr-release-cycle.sh promote 1.0.1
bash scripts/jcr-release-cycle.sh deploy 1.0.1
curl -fsS http://localhost:8080/health
curl -fsS http://localhost:8080
docker compose -f docker-compose.deploy.yml ps
```

В ответе приложения должна отображаться версия `1.0.1`.

Теперь выполни rollback без пересборки и без изменения кода:

```bash
bash scripts/jcr-release-cycle.sh rollback 1.0.0
curl -fsS http://localhost:8080/health
curl -fsS http://localhost:8080
docker compose -f docker-compose.deploy.yml ps
```

Главная страница должна снова показать `1.0.0`, а контейнер — состояние Up.

## 7. Что сохранить для отчёта

Сохрани скриншоты:
- JCR: Docker Remote `docker-ghcr`, Virtual `docker`, Local `docker-staging-local` и `docker-release-local`;
- GitHub Actions: успешные запуски по тегам `v1.0.0` и `v1.0.1`;
- вывод promotion и содержимое release-репозитория;
- вывод `curl` и `docker compose ps` для версии 1.0.1;
- вывод `curl` и `docker compose ps` после возврата на 1.0.0.

Вопросы для отчёта:
- Promotion не пересобирает образ: в release попадает та же проверенная версия из staging, а staging остаётся для проверки и аудита.
- Откат быстрее нового релиза, потому что существующий образ уже хранится в release и его не нужно собирать и сканировать заново.
- `latest` не подходит для отката, потому что это подвижный тег; SemVer и SHA однозначно указывают на конкретную версию образа.

**Важно:** не публикуй `jcr-keys/master.key`, пароли, PAT и файлы конфигурации JFrog CLI. Они не должны попадать в коммиты.
