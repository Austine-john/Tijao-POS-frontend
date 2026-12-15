# syntax=docker/dockerfile:1
# Tijao POS frontend: static React build served by nginx, which also reverse-proxies
# API/asset/file traffic to the backend container so the browser stays same-origin
# (Frappe's session cookie + CSRF just work).

FROM node:22-alpine AS build
WORKDIR /app
COPY package.json yarn.lock ./
RUN yarn install --frozen-lockfile
COPY . .
ENV BUILD_OUT_DIR=/out
RUN yarn build

FROM nginx:1.27-alpine
# Rendered by the nginx image's entrypoint (envsubst) into /etc/nginx/conf.d/default.conf
COPY nginx/default.conf.template /etc/nginx/templates/default.conf.template
COPY --from=build /out /usr/share/nginx/html/assets/tijao_pos/frontend
ENV BACKEND_URL=http://backend:8000 \
    SOCKETIO_URL=http://websocket:9000 \
    SITE_NAME=tijao.local
EXPOSE 8080
HEALTHCHECK CMD wget -qO /dev/null http://127.0.0.1:8080/healthz || exit 1
