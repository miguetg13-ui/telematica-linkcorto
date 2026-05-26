# ─────────────────────────────────────────────────────────────
#  Dockerfile · LinkCorto · Proyecto Final Telemática
#  Imagen base ligera Python 3.12 Alpine
# ─────────────────────────────────────────────────────────────

# ── Etapa 1: construcción de dependencias ──────────────────
FROM python:3.12-alpine AS builder

WORKDIR /install

# Copia solo requirements para aprovechar caché de capas
COPY requirements.txt .

# Instala dependencias en un directorio separado
RUN pip install --prefix=/install/packages --no-cache-dir -r requirements.txt


# ── Etapa 2: imagen final ligera ───────────────────────────
FROM python:3.12-alpine

# Metadatos de la imagen
LABEL maintainer="Estudiante Telemática"
LABEL description="LinkCorto - Acortador de URLs - Proyecto Final"
LABEL version="1.0.0"

# Variables de entorno
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    DB_PATH=/data/urls.db \
    FLASK_ENV=production

# Crea usuario no-root por seguridad
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Crea directorio de datos persistentes
RUN mkdir -p /data && chown appuser:appgroup /data

WORKDIR /app

# Copia las dependencias instaladas en la etapa anterior
COPY --from=builder /install/packages /usr/local

# Copia el código fuente
COPY . .

# Da permisos de ejecución al entrypoint
RUN chmod +x entrypoint.sh && chown -R appuser:appgroup /app

# Cambia al usuario no-root
USER appuser

# Puerto que expone la aplicación
EXPOSE 5000

# Volumen para persistencia de la base de datos SQLite
VOLUME ["/data"]

# Healthcheck integrado — el orquestador sabe si el contenedor está sano
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:5000/health || exit 1

# Comando de inicio
ENTRYPOINT ["./entrypoint.sh"]
