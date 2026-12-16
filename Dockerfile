# --- Build Stage ---
# Uses a lightweight Node.js 22 image and names this stage "builder"
FROM node:22-alpine AS builder

# Sets the working directory inside the container to /app
WORKDIR /app

# Copies package.json and package-lock.json first to cache npm dependencies
COPY package*.json ./

# Installs exact dependency versions cleanly from package-lock.json
RUN npm ci

# Copies the rest of your frontend source code into /app
COPY . .

ARG VITE_API_URL=/api
ENV VITE_API_URL=$VITE_API_URL

# Compiles and bundles the app into static production files (/app/dist)
RUN npm run build


# --- Production Stage ---
# Starts a fresh, minimal Nginx web server image (discards Node.js and source code)
FROM nginx:alpine

RUN apk update && apk upgrade --no-cache

# Replaces Nginx's default config with your custom SPA routing and caching rules
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copies only the compiled static files from the builder stage into Nginx's web root
COPY --from=builder /app/dist /usr/share/nginx/html

# Copies your runtime configuration script into the container
COPY docker-entrypoint.sh /docker-entrypoint.sh

# Makes the startup script executable
RUN chmod +x /docker-entrypoint.sh

# Documents that the container listens on port 80 for HTTP traffic
EXPOSE 80

# Runs your script at container startup to generate runtime-config.js and launch Nginx
ENTRYPOINT ["/docker-entrypoint.sh"]
