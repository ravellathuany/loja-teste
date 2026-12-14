FROM node:20-alpine
WORKDIR /app
COPY package.json ./
RUN echo "Simulando falha de build: dependência inexistente" && npm install pacote-que-nao-existe-clonelab-xyz
COPY server.js ./
CMD ["node", "server.js"]
