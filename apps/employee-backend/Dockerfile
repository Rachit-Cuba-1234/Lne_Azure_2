FROM node:18.17.0-bullseye-slim
WORKDIR /usr/src/app
COPY package.json ./
RUN npm install --omit=dev && npm cache clean --force
COPY . .
ENV NODE_ENV=production APPLICATION_HOST=0.0.0.0 APPLICATION_PORT=8080 DBDIALECT=postgres DBPORT=5432
EXPOSE 8080
# create the employees table (sequelize migration) then start the API
CMD ["sh", "-c", "npx sequelize-cli db:migrate && node app.js"]
