# Etapa 1: Construcción de la aplicación Angular
FROM node:22-bookworm AS build

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM nginx:1.27-alpine

COPY ./nginx.conf /etc/nginx/nginx.conf.template

# Salida del build de Angular (application builder → dist/<project>/browser)
COPY --from=build /app/dist/state-stats/browser /usr/share/nginx/html

EXPOSE 8080

CMD ["sh", "-c", "envsubst '${CENSUS_API_KEY}' < /etc/nginx/nginx.conf.template > /run/nginx/nginx.conf && exec nginx -c /run/nginx/nginx.conf -g 'daemon off;'"]
