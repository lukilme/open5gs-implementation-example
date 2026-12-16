# WebUI oficial do Open5GS (opcional: docker compose --profile webui up -d)
FROM node:20-bookworm-slim
ARG OPEN5GS_REF=v2.7.2
RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
RUN git clone --depth 1 --branch ${OPEN5GS_REF} https://github.com/open5gs/open5gs.git .
WORKDIR /src/webui
RUN npm ci --no-audit --no-fund && npm run build
ENV NODE_ENV=production HOSTNAME=0.0.0.0 PORT=9999
EXPOSE 9999
CMD ["npm", "run", "start"]
