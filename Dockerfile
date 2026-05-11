# Randev Smart Booking Platform - Multi-stage Java Dockerfile
# All services share this Dockerfile, distinguished by SERVICE_NAME build arg
ARG JAVA_VERSION=21
ARG GRADLE_VERSION=8.5

# ============================================================================
# Stage 1: Build (Gradle)
# ============================================================================
FROM gradle:${GRADLE_VERSION}-jdk${JAVA_VERSION}-alpine AS builder

WORKDIR /workspace

# Copy gradle wrapper and configuration first for layer caching
COPY gradle/ gradle/
COPY gradlew gradlew.bat build.gradle.kts settings.gradle.kts ./
COPY gradle.properties ./

# Download dependencies as a separate layer (cached unless build files change)
RUN ./gradlew dependencies --no-daemon || true

# Copy source code
COPY . .

# Build service specified by SERVICE_NAME build arg (default: gateway-service)
ARG SERVICE_NAME=gateway-service
ARG VERSION=0.0.1-SNAPSHOT
RUN ./gradlew :${SERVICE_NAME}:bootJar \
    --no-daemon \
    -x test \
    -x integrationTest \
    -Pversion=${VERSION} \
    && mkdir -p /workspace/build \
    && cp /workspace/${SERVICE_NAME}/build/libs/*.jar /workspace/build/app.jar

# ============================================================================
# Stage 2: Runtime (JRE with security hardening)
# ============================================================================
FROM eclipse-temurin:${JAVA_VERSION}-jre-alpine AS runtime

# Security: Create non-root user
RUN addgroup -S randev -g 1000 && \
    adduser -S randev -G randev -u 1000

# Install required packages for health checks
RUN apk add --no-cache curl ca-certificates tzdata

# Set timezone
ENV TZ=UTC \
    JAVA_OPTS="-XX:+UseG1GC -XX:MaxRAMPercentage=75.0 -XX:InitialRAMPercentage=50.0" \
    SPRING_PROFILES_ACTIVE="docker" \
    SERVER_PORT=8080

# Create app directory with proper ownership
WORKDIR /app
RUN chown -R randev:randev /app

# Security: Copy application with restricted permissions
COPY --from=builder --chown=randev:randev /workspace/build/app.jar app.jar

# Security: Read-only root filesystem support
RUN chmod 444 /app/app.jar && \
    mkdir -p /tmp && chmod 1777 /tmp

# Security: Switch to non-root user
USER randev:randev

# Health check endpoint
HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=3 \
    CMD curl -f http://localhost:${SERVER_PORT}/actuator/health || exit 1

# Expose application port
EXPOSE ${SERVER_PORT}

# Run application
ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar /app/app.jar"]
