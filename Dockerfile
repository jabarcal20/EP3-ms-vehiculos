# Etapa 1: Construcción con Maven
FROM maven:3.9.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn dependency:go-offline -B
COPY src ./src
RUN mvn clean package -DskipTests -B

# Etapa 2: Ejecución ligera en producción
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

# Instalar curl para verificaciones de salud
RUN apk add --no-cache curl

# Usuario sin privilegios (cumplimiento de seguridad Snyk)
RUN addgroup -S spring && adduser -S spring -G spring
USER spring:spring

COPY --from=build /app/target/*.jar app.jar

EXPOSE 9004
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75", "-jar", "app.jar"]