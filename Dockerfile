# --------------------------------------------------------------------------------
# PASO 1: Base FlareSolverr
# El ejecutable de FlareSolverr está en /app/flaresolverr
# --------------------------------------------------------------------------------
FROM ghcr.io/flaresolverr/flaresolverr:latest

# Usuario root para instalaciones
USER root

# --------------------------------------------------------------------------------
# PASO 2: Instalar Node.js 18 y PNPM (Debian)
# --------------------------------------------------------------------------------
RUN apt-get update && apt-get install -y curl gnupg

RUN curl -fsSL https://deb.nodesource.com/setup_18.x | bash - && \
    apt-get install -y nodejs

RUN npm install -g pnpm@9.12.3

# --------------------------------------------------------------------------------
# PASO 3: Configurar TU Proyecto en una carpeta APARTE
# Usamos /backend para no borrar ni mezclar los archivos de FlareSolverr en /app
# --------------------------------------------------------------------------------
WORKDIR /backend

COPY package.json pnpm-lock.yaml ./

RUN pnpm i --frozen-lockfile

COPY . .

RUN pnpm run build

# --------------------------------------------------------------------------------
# PASO 4: Script de Arranque Corregido
# --------------------------------------------------------------------------------
RUN echo '#!/bin/bash' > /start.sh && \
    echo 'echo "🚀 Iniciando FlareSolverr desde /app..."' >> /start.sh && \
    echo 'export LOG_LEVEL=info' >> /start.sh && \
    # FlareSolverr usa puerto 8191, API Node usa 4000
    echo 'export PORT=8191' >> /start.sh && \
    echo 'cd /app && python3 flaresolverr.py &' >> /start.sh && \
    echo 'echo "⏳ Esperando 5 segundos..."' >> /start.sh && \
    echo 'sleep 5' >> /start.sh && \
    echo 'echo "🚀 Iniciando API Node.js desde /backend..."' >> /start.sh && \
    echo 'cd /backend' >> /start.sh && \
    echo 'export PORT=4000' >> /start.sh && \
    echo 'exec pnpm run start' >> /start.sh && \
    chmod +x /start.sh

# Puerto de Railway
ENV PORT=4000

# Ejecutar
CMD ["/start.sh"]