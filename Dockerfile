# Imagen para desplegar el Panel de Buró Empresarial en Koyeb (o cualquier host Docker)
FROM node:24-slim

WORKDIR /app

# Instalar dependencias (incluye devDeps para poder compilar)
COPY package.json ./
COPY patches ./patches
RUN npm install --legacy-peer-deps --no-audit --no-fund

# Copiar el código y compilar cliente + servidor
COPY . .
RUN npm run build

# Configuración de runtime
ENV NODE_ENV=production
ENV PORT=3000
EXPOSE 3000

# Arrancar el servidor ya compilado
CMD ["node", "dist/index.js"]
