# Задание 8. Полный цикл с нуля (зачётное)

Покажите полный цикл:
1. Зелёный pipeline на main: lint, test, build, Trivy, push, smoke.
2. Выпустите git tag `v1.0.0`, проверьте теги GHCR и pull-through cache в JCR.
3. Проведите образ 1.0.0 через staging → release.
4. Задеплойте только из release. Проверьте:
   - `curl localhost:8080/health` → `{"status":"ok"}`;
   - `curl localhost:8080` → version 1.0.0;
   - `docker compose -f docker-compose.deploy.yml ps` → Up.
5. Выпустите 1.0.1 через pipeline и покажите обновление приложения без ручной сборки на сервере.

**Чек-лист:** нет broken.yml; .trivyignore обоснован; pipeline зелёный по main и tag; deploy смотрит на release; rollback к 1.0.0 выполняется менее чем за минуту.

**В отчёт:** скриншот по каждому пункту чек-листа.
