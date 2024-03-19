FROM node:18-alpine AS deps
WORKDIR /app
COPY package*.json .
ARG NODE_ENV
ENV NODE_ENV $NODE_ENV
RUN npm install

# Stage 2: build
FROM node:18-alpine AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY pages ./pages
COPY styles ./styles
COPY public ./public
COPY package.json next.config.mjs jsconfig.json ./
RUN npm run build

# Stage 3: run
FROM Gcr.io/distroless/nodejs:18
WORKDIR /app
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./publi
COPY --from=builder /app/node_modules ./node_modulesc
COPY --from=builder /app/package.json ./
CMD ["npm", "run", "start"]
