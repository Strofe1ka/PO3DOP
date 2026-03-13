# Минимальный образ без лишних пакетов (меньше уязвимостей для Trivy)
FROM gcr.io/distroless/java17-debian12
COPY app.jar /app.jar
ENTRYPOINT ["java", "-jar", "/app.jar"]
