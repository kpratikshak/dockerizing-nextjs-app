FROM node:18-alpine AS builder

# Install dependencies required for build
RUN apk add --no-cache libc6-compat python3 make g++

# Set working directory
WORKDIR /app

# Copy package.json and package-lock.json (if present)
COPY package*.json ./

# Install all dependencies (including dev for build)
RUN npm install

# Copy source files
COPY . .

# Build the app
RUN npm run build

# -----------------------------
# Stage 2: Production
# -----------------------------
FROM node:18-alpine AS runner

# Install only production dependencies
WORKDIR /app
COPY package*.json ./
RUN npm install --omit=dev

# Copy build artifacts from builder
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public
COPY --from=builder /app/node_modules ./node_modules

# Set NODE_ENV
ENV NODE_ENV=production \
    PAYLOAD_CONFIG_PATH=dist/payload.config.js

# Expose the port Payload/Next.js will run on
EXPOSE 3000

# Start app
CMD ["node", "dist/server.js"]
# Dependencies
node_modules
npm-debug.log
yarn-error.log
.pnpm-debug.log
