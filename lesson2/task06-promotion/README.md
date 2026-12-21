# Задание 6. Promotion: staging → release

В JCR создайте Docker Local repositories docker-staging-local и docker-release-local.

## 1. Получить образ и загрузить его в staging

Убедитесь, что Docker Access Method в JCR настроен на Repository Path, а виртуальный Docker repo называется docker.

    VERSION=1.0.0
    docker login localhost:8081
    docker pull localhost:8081/docker/dark0wll/pipeline-lab:$VERSION
    docker tag localhost:8081/docker/dark0wll/pipeline-lab:$VERSION \
      localhost:8081/docker-staging-local/pipeline-lab:$VERSION
    docker push localhost:8081/docker-staging-local/pipeline-lab:$VERSION

Если GHCR package ещё не содержит SemVer-тега, сначала создайте git tag v1.0.0 и дождитесь GitHub Actions.

## 2. Продвинуть образ в release через JFrog CLI

Проверьте выбранный JFrog CLI server: jf c show. Он должен указывать на JCR по адресу http://localhost:8082.

    jf rt docker-promote --help
    jf rt docker-promote --source-tag "$VERSION" --copy \
      pipeline-lab docker-staging-local docker-release-local

Команда принимает имя образа, исходный репозиторий и целевой репозиторий. Флаг --source-tag ограничивает операцию указанным тегом, а --copy копирует image, не удаляя staging-вариант. Синтаксис подтверждён документацией JFrog CLI: https://docs.jfrog.com/artifactory/docs/docker-advanced-operations

## 3. Проверить release и переключить deploy

В JCR UI найдите образ в docker-release-local. Затем выполните:

    IMAGE_TAG="$VERSION" docker compose -f docker-compose.deploy.yml up -d
    curl -fsS http://localhost:8080/health
    curl -fsS http://localhost:8080
    docker compose -f docker-compose.deploy.yml ps

**Вопрос:** чем promotion отличается от прямого push в release и что мы выигрываем?

Promotion переносит уже проверенный image из staging в release без пересборки. Так в production попадает тот же digest/набор слоёв, который прошёл тестирование, а staging остаётся доступен для аудита.

**В отчёт:** вывод docker-promote, список файлов release repo, обновлённый compose и ответ на вопрос.
