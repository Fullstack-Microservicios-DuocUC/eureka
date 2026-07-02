# ==========================================
# Etapa 1: Construcción (Build)
# ==========================================
FROM eclipse-temurin:21-jdk-alpine AS builder
WORKDIR /app

# Copiar el wrapper de Maven y sus configuraciones
COPY mvnw .
COPY .mvn .mvn

# Dar permisos de ejecución al wrapper
RUN chmod +x ./mvnw

# Copiar el pom.xml y descargar dependencias (esto mejora el uso del caché de Docker)
COPY pom.xml .
RUN ./mvnw dependency:go-offline -B

# Copiar el código fuente
COPY src ./src

# Compilar el proyecto y generar el .jar (saltando las pruebas para mayor velocidad)
RUN ./mvnw clean package -DskipTests

# ==========================================
# Etapa 2: Ejecución (Runtime)
# ==========================================
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

# Copiar únicamente el .jar generado en la etapa anterior
COPY --from=builder /app/target/*.jar app.jar

# Configurar el puerto dinámico de Render (si no existe, usa el 8761 por defecto)
ENV PORT=${PORT:-8761}
EXPOSE ${PORT}

# Comando para iniciar el servidor Eureka
ENTRYPOINT ["java", "-jar", "app.jar"]