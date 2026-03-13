# Интеграция проверки безопасности Docker-образов в CI/CD

Java-приложение с интеграцией инструментов проверки безопасности контейнеров в конвейеры **GitLab** и **GitHub**.

## Требования задания

- ✅ Внедрён инструмент проверки безопасности Docker-образов (Trivy)
- ✅ Добавлена задача создания Docker-образа и размещения во встроенном реестре
- ✅ Проверка выполняется **до** публикации образа
- ✅ При обнаружении уязвимостей публикация **не проводится**

## Структура проекта

```
├── src/main/java/com/example/App.java   # Java-приложение
├── pom.xml                              # Maven
├── Dockerfile                           # Сборка образа
├── .gitlab-ci.yml                       # GitLab CI/CD
├── .github/workflows/                   # GitHub Actions
│   └── docker-build-and-scan.yml
└── README.md
```

## Инструмент проверки: Trivy

Используется [Trivy](https://trivy.dev/) — сканер уязвимостей для контейнеров:

- Проверка на уязвимости уровня **CRITICAL** и **HIGH**
- Игнорирование неустранённых уязвимостей (`--ignore-unfixed`)
- При обнаружении уязвимостей pipeline завершается с ошибкой (`--exit-code 1`)

## GitLab CI/CD

Файл: `.gitlab-ci.yml`

**Последовательность:**

1. Сборка Docker-образа
2. Сканирование Trivy (при уязвимостях — остановка)
3. Публикация в GitLab Container Registry (только при успешной проверке)

**Настройка:**

- Включить Container Registry в GitLab: Settings → General → Visibility
- Для приватных проектов нужен доступ к реестру

## GitHub Actions

Файл: `.github/workflows/docker-build-and-scan.yml`

**Последовательность:**

1. Сборка Docker-образа
2. Сканирование Trivy (при уязвимостях — остановка)
3. Публикация в GitHub Container Registry (только при успешной проверке)

**Настройка:**

- `GITHUB_TOKEN` уже доступен в Actions
- Образы публикуются в `ghcr.io/<owner>/<repo>`

## Локальная сборка и проверка

```bash
# Сборка Java
mvn clean package

# Подготовка JAR для Docker (Linux/Mac: cp, Windows: copy)
cp target/docker-security-demo-1.0.0.jar app.jar

# Сборка Docker-образа
docker build -t docker-security-demo:local .

# Проверка безопасности (Trivy)
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  aquasec/trivy image --severity CRITICAL,HIGH docker-security-demo:local
```

## Запуск приложения

```bash
java -jar target/docker-security-demo-1.0.0.jar
# или
docker run docker-security-demo:local
```
