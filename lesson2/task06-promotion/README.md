# Задание 6. Promotion: staging → release

В JCR создайте Docker Local repositories `docker-staging-local` и `docker-release-local`.

1. Получите образ через virtual repo `docker`.
2. Перетегируйте его на `localhost:8081/docker-staging-local/pipeline-lab:<version>` и push в staging.
3. Выполните promotion через JFrog CLI: изучите `jf rt docker-promote --help`; используйте `--copy`, чтобы сохранить staging-образ.
4. Убедитесь, что образ находится в release.
5. Переключите deploy compose на release и проверьте приложение.

**Вопрос:** чем promotion отличается от прямого push в release и что выигрываем?

**В отчёт:** вывод docker-promote, список файлов release repo, обновлённый compose и ответ на вопрос.
