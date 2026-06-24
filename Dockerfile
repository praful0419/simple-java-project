# Stage 1: Build the application and fetch jetty-runner
FROM maven:3.9-eclipse-temurin-17 AS build

WORKDIR /app

# Copy pom.xml first to cache dependencies
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Copy source code and build
COPY src ./src
# This runs 'mvn package', which triggers the plugin to copy jetty-runner
RUN mvn clean package -DskipTests

# Stage 2: Runtime image
FROM eclipse-temurin:21-jdk-jammy

ENV JAVA_OPTS=""
ENV PORT=8080

WORKDIR /app

# Copy the generated jetty-runner and WAR from the build stage
COPY --from=build /app/target/dependency/jetty-runner.jar .
COPY --from=build /app/target/*.war .

EXPOSE ${PORT}

ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar jetty-runner.jar --port $PORT *.war"]
