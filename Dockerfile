# ---------- Etapa 1: compilar el proyecto con Maven ----------
FROM eclipse-temurin:21-jdk AS build
WORKDIR /app
COPY .mvn .mvn
COPY mvnw pom.xml ./
RUN sed -i 's/\r$//' mvnw && chmod +x mvnw
# Descarga dependencias en una capa aparte (acelera los siguientes builds)
RUN ./mvnw -B -q dependency:go-offline || true
COPY src src
RUN ./mvnw -B -q clean package -DskipTests

# ---------- Etapa 2: imagen final liviana (solo JRE) ----------
FROM eclipse-temurin:21-jre
WORKDIR /app
# Usuario sin privilegios (seguridad)
RUN groupadd --system app && useradd --system --gid app app
COPY --from=build /app/target/*.jar app.jar
USER app
EXPOSE 8081
ENTRYPOINT ["java", "-Xmx256m", "-jar", "app.jar"]
