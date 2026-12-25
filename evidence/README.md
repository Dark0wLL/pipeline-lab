# Материалы для отчёта

Актуальный перечень доказательств, сверенный с файлами в репозитории. Перед публикацией проверяй, что на скриншотах и в логах нет PAT, паролей, ключа JCR, файлов конфигурации JFrog CLI и других секретов.

## Занятие 1

- [x] `lesson1/01-github-repository.png` — публичный GitHub repository.
- [x] `lesson1/02-lint-test-green.png` — успешный lint-test.
- [x] `lesson1/03-trivy-before-fix.png` — исторический Trivy run с CRITICAL findings.
- [x] `lesson1/04-trivy-after-fix.png` — успешный Trivy scan после обновления Dockerfile.
- [x] `lesson1/05-ghcr-tags.png` — SHA, SemVer и latest в GHCR.
- [x] `lesson1/06-jcr-remote-virtual.png` — remote и virtual repositories в JCR.
- [x] `lesson1/07-deploy-health.png` — curl /health, curl / и compose ps.

## Задание 1 — Cache

- [x] `lesson2/task01-cache/task01-uncached-build.png` — сборка без BuildKit layer cache.
- [x] `lesson2/task01-cache/task01-cached-build.png` — сборка с BuildKit layer cache.
- [x] В отчёте указаны фактические времена 12 s и 5 s из Actions logs.

## Задание 2 — Tags

- [x] `lesson2/task02-tag-version/02-ghcr-tags.png` — теги релиза 1.0.0 и SHA.
- [x] `lesson2/task02-tag-version/03-release-version-response.png` — ответ приложения после deploy версии.
- [x] Дополнительно: `lesson2/task02-tag-version/task02-docker-images.png`.

## Задание 3 — Trivy

- [x] `lesson2/task03-trivyignore/01-original-findings.png` — первоначальные 9 CRITICAL findings.
- [x] `lesson2/task03-trivyignore/05-trivy-after-fix.png` — итоговый scan без CRITICAL/HIGH findings.
- В текущем `.trivyignore` нет добавленных CVE-подавлений. Не добавлять выдуманные CVE.

## Задание 4 — Broken pipeline

- [ ] Исторические скриншоты трёх промежуточных ошибок (YAML, invalid image name, GHCR auth) не сохранились.
- [x] `lesson2/task04-broken-pipeline/04-fixed-pipeline.png` — успешный итоговый pipeline.

Промежуточные ошибки не создавались задним числом. В отчёте есть разбор ошибок учебного шаблона и пояснение об отсутствии исторических прогонов.

## Задание 5 — Smoke

- [x] `lesson2/task05-smoke-test/06-smoke-test-success.png` — успешный smoke-test.
- [x] `lesson2/task05-smoke-test/07-smoke-test-negative.png` — ручной запуск с `simulate_smoke_failure = true`.
- [x] `lesson2/task05-smoke-test/08-smoke-test-cleanup.png` — cleanup после ошибки.

## Задания 6–8 — локальный JCR, promotion, deploy и rollback

Скриншоты:
- [x] `lesson2/task06-promotion/09-jcr-repositories.png` — docker-ghcr, docker, docker-staging-local и docker-release-local.
- [x] `lesson2/task06-promotion/10-jcr-release-1.0.0.png` — образ в release repository.
- [x] `lesson2/task06-promotion/11-jcr-virtual-image.png` — образ доступен через virtual repository.

Реальные локальные логи:
- [x] `evidence-jcr-promotion-1.0.0.txt` — promotion версии 1.0.0.
- [x] `evidence-jcr-deploy-1.0.0.txt` — health, версия приложения и compose ps после deploy 1.0.0.
- [x] `evidence-jcr-promotion-1.0.1.txt` — promotion версии 1.0.1.
- [x] `evidence-jcr-deploy-1.0.1.txt` — health, версия приложения и compose ps после deploy 1.0.1.
- [x] `evidence-jcr-rollback-1.0.0.txt` — rollback с 1.0.1 на 1.0.0 и проверки после отката.
- [x] Фактическое время rollback: 3 секунды.

Полный CI цикл подтверждён успешным GitHub Actions run [51757682674](https://github.com/Dark0wLL/pipeline-lab/actions/runs/51757682674): lint-test, build-scan-push и smoke-test завершились успешно. Локальный JCR цикл подтверждён указанными выше логами.

Не публикуй `jcr-keys/master.key`, PAT, пароли, `~/.jfrog/` или Docker credentials.
