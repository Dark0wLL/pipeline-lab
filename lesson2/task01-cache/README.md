# Задание 1. Кэшируем зависимости и слои

**Часть A — pip cache.** Добавьте в `actions/setup-python@v5` параметры `cache: pip` и `cache-dependency-path: app/requirements-dev.txt`.

**Часть B — Docker cache.** Используйте `docker/setup-buildx-action@v3` и `docker/build-push-action@v6` с:
```yaml
cache-from: type=gha
cache-to: type=gha,mode=max
```

Запустите pipeline, затем сделайте ещё один небольшой commit и сравните длительность docker job.

**В отчёт:** фрагмент ci.yml с обоими кэшами, длительность первого и второго запусков, объяснение, почему второй прогон быстрее.
