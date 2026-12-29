FROM node:22-alpine
WORKDIR /app

COPY package*.json ./
RUN npm ci --omit=dev

COPY server ./server
COPY public ./public

RUN mkdir -p /app/data /app/uploads && chown -R node:node /app
USER node

EXPOSE 4200
ENV NODE_ENV=production
CMD ["node", "server/index.js"]
