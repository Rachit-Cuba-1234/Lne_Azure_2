FROM node:18.17.0-bullseye-slim AS build
WORKDIR /app
COPY package.json ./
RUN npm install
COPY . .
# App is served under the ingress path /emp ; CI=false so lint warnings don't fail the build
ENV PUBLIC_URL=/emp CI=false
RUN npm run build

FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build /usr/share/nginx/html/emp
EXPOSE 80
