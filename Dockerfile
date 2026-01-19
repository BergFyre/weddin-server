# syntax=docker/dockerfile:1

#########
# BUILD #
#########

FROM node:16-bullseye-slim AS build
WORKDIR /opt/app

# Build deps (sharp/native modules)
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 make g++ git \
  && rm -rf /var/lib/apt/lists/*

COPY package*.json ./
RUN npm install

COPY . .
ENV NODE_ENV=production
RUN npm run build

###########
# RUNTIME #
###########

FROM node:16-bullseye-slim AS runtime
WORKDIR /opt/app
ENV NODE_ENV=production
ENV HOST=0.0.0.0
ENV PORT=1337

COPY --from=build /opt/app ./

# Seed-Daten (init & demo)
COPY res/init/db/data.db /opt/app/seed/init/data.db
COPY res/demo/db/data.db /opt/app/seed/demo/data.db
COPY res/demo/uploads/ /opt/app/seed/demo/uploads/

COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

EXPOSE 1337
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["npm", "run", "start"]
