# 1. Base Stage
FROM node:20-alpine AS base
RUN apk add --no-cache git
WORKDIR /usr/src/app
COPY package.json yarn.lock ./

# 2. Development Stage
FROM base AS development
RUN yarn install --frozen-lockfile
COPY . .
EXPOSE 3000
CMD ["yarn", "start:dev"]

# 3. Build Stage
FROM base AS builder
RUN yarn install --production --frozen-lockfile
COPY . .
RUN yarn build

# 4. Production Stage
FROM node:20-alpine AS production
WORKDIR /usr/src/app
COPY --from=builder /usr/src/app/dist ./dist
COPY --from=builder /usr/src/app/node_modules ./node_modules
COPY --from=builder /usr/src/app/package.json ./
EXPOSE 3000
CMD ["node", "dist/main"]
