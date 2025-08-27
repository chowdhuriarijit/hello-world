# syntax=docker/dockerfile:1
#
# Multi-stage Dockerfile for a Spring Boot microservice
# Build stage
FROM maven:3.9.7-eclipse-temurin-21 AS builder
WORKDIR /workspace
COPY pom.xml .
# Pre-download dependencies (faster incremental builds)
RUN mvn -B -q -DskipTests dependency:go-offline
COPY src ./src
RUN mvn -B -DskipTests package

# Runtime stage (slim JRE)
FROM eclipse-temurin:21-jre-alpine
# Create a non-root user for better security
RUN addgroup -S spring && adduser -S spring -G spring
WORKDIR /app
COPY --from=builder /workspace/target/*.jar app.jar

# Tune JVM for containers
ENV JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=75.0 -XX:+ExitOnOutOfMemoryError"
EXPOSE 8080
USER spring

ENTRYPOINT ["java","-jar","/app/app.jar"]
