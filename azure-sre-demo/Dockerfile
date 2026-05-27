#Stage 1: Build the Jar
FROM maven:3.9.6-eclipse-temurin-17 AS builder
WORKDIR /build
COPY app/pom.xml .
RUN mvn dependency:go-offline -q
COPY app/src ./src
RUN mvn clean package -DskipTests -q

#Stage 2: Runtime - lean JRE-only image
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app

#Non-root user for security
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
USER appuser

COPY --from=builder /build/target/settlements-demo-1.0.0.jar app.jar

EXPOSE 8080

ENV JAVA_OPTS="-XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0 -XX:+ExitOnOutOfMemoryError"
ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar app.jar"]