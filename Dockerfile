FROM eclipse-temurin:25-jdk AS builder
ARG SERVICE_MODULE=ledger-api
WORKDIR /workspace

COPY gradlew build.gradle settings.gradle ./
COPY gradle ./gradle
COPY ${SERVICE_MODULE}/build.gradle ./${SERVICE_MODULE}/build.gradle
RUN chmod +x gradlew && ./gradlew :${SERVICE_MODULE}:dependencies --no-daemon

COPY ${SERVICE_MODULE}/src ./${SERVICE_MODULE}/src
RUN ./gradlew :${SERVICE_MODULE}:bootJar -x test --no-daemon

FROM eclipse-temurin:25-jre AS runtime
ARG SERVICE_MODULE=ledger-api
RUN addgroup --system clearflow && adduser --system --ingroup clearflow clearflow
WORKDIR /app

COPY --from=builder /workspace/${SERVICE_MODULE}/build/libs/*.jar app.jar
USER clearflow

EXPOSE 8080
ENV SPRING_PROFILES_ACTIVE=prod
ENV JAVA_TOOL_OPTIONS="-XX:+UseZGC -XX:+ZGenerational -XX:MaxRAMPercentage=75.0 -XX:+ExitOnOutOfMemoryError"

ENTRYPOINT ["java", "-jar", "/app/app.jar"]