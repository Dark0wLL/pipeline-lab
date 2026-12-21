# Задание 2. Версия из git-тега

1. Добавьте в push trigger маску tags `v*`.
2. Используйте `docker/metadata-action@v5` с тегами: sha-<full hash>, semver из git tag (`{{version}}`) и latest только для ветки main.
3. Передавайте в APP_VERSION версию релиза без начальной буквы `v`.
4. Проверьте:
```bash
git tag v0.1.0
git push origin v0.1.0
```
В GHCR должны появиться теги `0.1.0` и `latest` (latest для main); проверьте версию через JCR и `curl localhost:8080`.

**В отчёт:** фрагмент metadata-action, скриншот GHCR tags, вывод curl с версией 0.1.0.
