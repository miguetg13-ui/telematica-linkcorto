#!/bin/sh
# entrypoint.sh — inicializa la base de datos y arranca gunicorn
set -e

echo ">> Inicializando base de datos..."
python -c "from app import init_db; init_db()"

echo ">> Arrancando servidor con Gunicorn..."
exec gunicorn app:app \
  --bind 0.0.0.0:5000 \
  --workers 2 \
  --timeout 60 \
  --access-logfile - \
  --error-logfile -
