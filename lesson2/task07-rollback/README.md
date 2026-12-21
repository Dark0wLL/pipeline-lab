# Задание 7. Rollback

1. Выпустите новую версию (например, 1.0.1), дождитесь pipeline и повторите promotion staging → release.
2. Задеплойте новую версию и проверьте curl localhost:8080.
3. Смоделируйте инцидент. Верните предыдущую версию из release, не пересобирая образ:

    IMAGE_TAG=1.0.0 docker compose -f docker-compose.deploy.yml up -d
    curl -fsS http://localhost:8080/health
    curl -fsS http://localhost:8080
    docker compose -f docker-compose.deploy.yml ps

4. Зафиксируйте, что endpoint / снова показывает старую версию.

**В отчёт:**
- команды отката и вывод curl до/после;
- сколько времени занял rollback по сравнению с выпуском новой версии;
- что было бы, если бы образы не хранились в registry, а собирались заново при deploy;
- почему тег latest не подходит для отката, а SemVer или commit SHA подходит.
