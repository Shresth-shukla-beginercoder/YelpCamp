# Base image: Official Node.js LTS
FROM node:20-slim

# Install build tools needed for native addons like bcrypt
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 \
    make \
    g++ \
    && rm -rf /var/lib/apt/lists/*

# Set working directory inside container
WORKDIR /app

# Copy package manifests first for optimal Docker layer caching
COPY package*.json ./

# Install production dependencies
RUN npm install --omit=dev

# Copy application source code
COPY . .

# Expose app port
EXPOSE 3000

# Default environment settings
ENV NODE_ENV=production
ENV PORT=3000

# Start server
CMD ["node", "src/app.js"]
