# Материалы для отчёта

Сохраняй скриншоты и текстовые логи в соответствующие папки. Перед публикацией проверь, что на них нет PAT, паролей, ключа JCR, файлов конфигурации JFrog CLI и других секретов.

## Занятие 1

- [ ] `lesson1/01-github-repository.png` — публичный GitHub repository.
- [ ] `lesson1/02-lint-test-green.png` — успешный lint-test.
- [ ] `lesson1/03-trivy-before-fix.png` — исторический Trivy run с CRITICAL findings.
- [ ] `lesson1/04-trivy-after-fix.png` — успешный Trivy scan после обновления Dockerfile.
- [ ] `lesson1/05-ghcr-tags.png` — SHA, SemVer и latest в GHCR.
- [ ] `lesson1/06-jcr-remote-virtual.png` — remote и virtual repositories в JCR.
- [ ] `lesson1/07-deploy-health.png` — curl /health, curl / и compose ps.

## Задание 1 — Cache

- [ ] `task01/01-uncached-build.png` — запуск до BuildKit cache.
- [ ] `task01/02-cached-build.png` — запуск с BuildKit cache.
- [ ] В отчёте указать времена 12 s и 5 s из зафиксированных Actions logs (ссылки приведены в отчёте).

## Задание 2 — Tags

- [ ] `task02/01-ghcr-tags.png` — теги релиза 1.0.0 и SHA.
- [ ] `task02/02-release-version.png` — ответ приложения после deploy тега.

## Задание 3 — Trivy

- [ ] `task03/01-original-findings.png` — первоначальные 9 CRITICAL findings.
- [ ] `task03/02-clean-scan.png` — итоговый scan с 0 CRITICAL/HIGH findings.
- [ ] Если в будущем появятся подавления, приложить CVE, обоснование и дату пересмотра. Не добавлять выдуманные CVE.

## Задание 4 — Broken pipeline

- [ ] `task04/01-yaml-error.png` — первая ошибка.
- [ ] `task04/02-invalid-image-name.png` — ошибка имени образа.
- [ ] `task04/03-ghcr-auth-error.png` — ошибка отсутствующей авторизации.
- [ ] `task04/04-fixed-pipeline.png` — успешный итоговый pipeline.

Если исторические логи трёх ошибок не сохранились, не создавай скриншоты задним числом. В отчёте оставь разбор шаблона и отметь отсутствие промежуточных прогонов.

## Задание 5 — Smoke

- [ ] `task05/01-smoke-green.png` — успешный smoke-test.
- [ ] `task05/02-smoke-negative.png` — ручной запуск с `simulate_smoke_failure = true`, job должна быть красной.
- [ ] `task05/03-smoke-cleanup.png` — cleanup после ошибки.

## Задания 6–8 — локальный JCR

- [ ] `jcr/01-repositories.png` — docker-ghcr, docker, docker-staging-local, docker-release-local.
- [ ] `jcr/02-promotion-1.0.0.txt` — реальный вывод promotion 1.0.0.
- [ ] `jcr/03-release-1.0.0.png` — образ в release repository.
- [ ] `jcr/04-deploy-1.0.0.txt` — curl и compose ps после deploy 1.0.0.
- [ ] `jcr/05-promotion-1.0.1.txt` — реальный вывод promotion 1.0.1.
- [ ] `jcr/06-deploy-1.0.1.txt` — curl и compose ps после deploy 1.0.1.
- [ ] `jcr/07-rollback-1.0.0.txt` — curl и compose ps после rollback.
- [ ] В отчёте указать фактическое время rollback, измеренное секундомером или по timestamp логов.

Не публикуй `jcr-keys/master.key`, PAT, пароли, `~/.jfrog/` или Docker credentials.
