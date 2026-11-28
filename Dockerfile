# Image de base Python officielle, variante "slim" (~50 Mo au lieu de 1 Go)
FROM python:3.11-slim

# Reglages Python adaptes aux conteneurs :
# PYTHONDONTWRITEBYTECODE : evite les fichiers .pyc inutiles
# PYTHONUNBUFFERED : affiche les logs immediatement (docker logs)
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    APP_VERSION=1.0.0

# Repertoire de travail dans le conteneur
WORKDIR /app

# 1) Dependances d'abord : couche mise en cache tant que requirements.txt ne change pas
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 2) Code de l'application ensuite
COPY . .

# Utilisateur non root proprietaire de /app (necessaire pour SQLite si utilise)
RUN useradd --create-home appuser && chown -R appuser /app
USER appuser

# Port expose par l'application (documentation ; -p publie le port a l'execution)
EXPOSE 8000

# Demarrage de l'API FastAPI sur toutes les interfaces
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
