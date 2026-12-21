#!/usr/bin/env bash
# Помощник для заданий 6–8: promotion, deployment и rollback в JCR.
set -Eeuo pipefail

readonly JCR_UI_URL="${JCR_UI_URL:-http://localhost:8082}"
readonly REGISTRY_HOST="${REGISTRY_HOST:-localhost:8081}"
readonly JFROG_SERVER_ID="${JFROG_SERVER_ID:-pipeline-lab-jcr}"
readonly VIRTUAL_REPO="${VIRTUAL_REPO:-docker}"
readonly STAGING_REPO="${STAGING_REPO:-docker-staging-local}"
readonly RELEASE_REPO="${RELEASE_REPO:-docker-release-local}"
readonly GHCR_NAMESPACE="${GHCR_NAMESPACE:-dark0wll}"
readonly IMAGE_NAME="${IMAGE_NAME:-pipeline-lab}"
readonly COMPOSE_FILE="${COMPOSE_FILE:-docker-compose.deploy.yml}"

usage() {
  cat <<'HELP'
Использование:
  bash scripts/jcr-release-cycle.sh promote ВЕРСИЯ
  bash scripts/jcr-release-cycle.sh deploy ВЕРСИЯ
  bash scripts/jcr-release-cycle.sh rollback ВЕРСИЯ
  bash scripts/jcr-release-cycle.sh full ВЕРСИЯ

Примеры:
  bash scripts/jcr-release-cycle.sh promote 1.0.0
  bash scripts/jcr-release-cycle.sh deploy 1.0.0
  bash scripts/jcr-release-cycle.sh rollback 1.0.0

Перед запуском:
  1. JCR доступен на localhost:8081 и localhost:8082.
  2. Docker авторизован в localhost:8081 (docker login localhost:8081).
  3. JFrog CLI настроен на сервер pipeline-lab-jcr.
HELP
}

fail() {
  printf 'ОШИБКА: %s\n' "$*" >&2
  exit 1
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || fail "Не найдена команда '$1'. Установи её и повтори запуск."
}

check_version() {
  [[ "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "Версия должна иметь формат X.Y.Z, например 1.0.0."
}

wait_for_jcr() {
  printf 'Проверяю готовность JCR: %s\n' "$JCR_UI_URL"
  for attempt in {1..36}; do
    if curl --fail --silent "$JCR_UI_URL/router/api/v1/system/health" >/dev/null; then
      echo "JCR готов."
      return 0
    fi
    sleep 5
  done
  fail "JCR не стал готов за 3 минуты. Проверь: docker compose ps и docker compose logs --tail=100 artifactory."
}

check_jfrog_cli() {
  require_command jf
  jf rt ping --server-id="$JFROG_SERVER_ID" >/dev/null \
    || fail "JFrog CLI не подключён к '$JFROG_SERVER_ID'. Выполни jf config show и jf config use."
  echo "Подключение JFrog CLI подтверждено."
}

check_docker() {
  require_command docker
  docker info >/dev/null 2>&1 || fail "Docker Desktop ещё не готов. Запусти Docker Desktop и дождись готовности."
}

promote_image() {
  local version="$1"
  local source_image="$REGISTRY_HOST/$VIRTUAL_REPO/$GHCR_NAMESPACE/$IMAGE_NAME:$version"
  local staging_image="$REGISTRY_HOST/$STAGING_REPO/$IMAGE_NAME:$version"

  wait_for_jcr
  check_docker
  check_jfrog_cli

  echo "Загружаю образ из GHCR remote-кэша JCR: $source_image"
  docker pull "$source_image"

  echo "Помещаю образ в staging: $staging_image"
  docker tag "$source_image" "$staging_image"
  docker push "$staging_image"

  echo "Копирую проверенный образ из staging в release."
  jf rt docker-promote \
    --server-id="$JFROG_SERVER_ID" \
    --source-tag="$version" \
    --copy \
    "$IMAGE_NAME" "$STAGING_REPO" "$RELEASE_REPO"

  echo "Проверяю, что образ доступен из release."
  docker pull "$REGISTRY_HOST/$RELEASE_REPO/$IMAGE_NAME:$version"
  echo "Promotion версии $version завершён."
}

deploy_image() {
  local version="$1"
  local health body

  wait_for_jcr
  check_docker

  echo "Разворачиваю версию $version только из release."
  IMAGE_TAG="$version" docker compose -f "$COMPOSE_FILE" up -d

  for attempt in {1..20}; do
    if curl --fail --silent http://localhost:8080/health >/dev/null; then
      break
    fi
    sleep 2
  done

  health="$(curl --fail --silent http://localhost:8080/health)" \
    || fail "Health endpoint не отвечает."
  body="$(curl --fail --silent http://localhost:8080/)" \
    || fail "Главная страница приложения не отвечает."

  echo "Ответ /health: $health"
  echo "Ответ /: $body"

  python3 - "$version" "$health" "$body" <<'PY'
import json
import sys

expected = sys.argv[1]
health = json.loads(sys.argv[2])
app = json.loads(sys.argv[3])

if health.get("status") != "ok":
    raise SystemExit("Проверка health завершилась ошибкой.")
if app.get("version") != expected:
    raise SystemExit(
        f"Ожидалась версия {expected}, получена {app.get('version')!r}."
    )
print(f"Проверка успешна: приложение версии {expected} работает.")
PY

  docker compose -f "$COMPOSE_FILE" ps
}

main() {
  [[ $# -eq 2 ]] || { usage; exit 2; }

  local action="$1"
  local version="$2"
  check_version "$version"

  case "$action" in
    promote)
      promote_image "$version"
      ;;
    deploy)
      deploy_image "$version"
      ;;
    rollback)
      echo "Откатываю приложение к ранее опубликованной версии $version."
      deploy_image "$version"
      ;;
    full)
      promote_image "$version"
      deploy_image "$version"
      ;;
    *)
      usage
      fail "Неизвестный режим '$action'."
      ;;
  esac
}

main "$@"
