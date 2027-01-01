FROM node:22-alpine

ENV NODE_ENV=production
WORKDIR /app

COPY package*.json ./
RUN npm ci --omit=dev && mkdir -p /var/lib/ojek-private && chown -R node:node /app /var/lib/ojek-private

COPY --chown=node:node src ./src
USER node

EXPOSE 3000
CMD ["node", "src/server.js"]
