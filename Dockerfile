# Image légère : Node.js 24 LTS (SQLite intégré via node:sqlite), aucune dépendance npm.
# Version et empreinte épinglées : Dependabot propose les mises à jour (voir .github/dependabot.yml).
FROM node:24.23.0-alpine3.24@sha256:da569d43a16b0fb87cfd57abdbf55e8bf7175a19683ebca4328bbddb68061a4c

ENV NODE_ENV=production \
    NODE_OPTIONS=--disable-warning=ExperimentalWarning \
    PORT=3000 \
    DATA_DIR=/data

WORKDIR /app
COPY package.json ./
COPY server ./server
COPY public ./public

# npm, npx, corepack et yarn sont inutiles à l'exécution (aucune dépendance npm) : on les retire pour réduire
# la surface d'attaque (leurs dépendances embarquées sont la seule source de CVE remontées par Trivy).
RUN rm -rf /usr/local/lib/node_modules /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack \
           /opt/yarn-* /usr/local/bin/yarn /usr/local/bin/yarnpkg \
 && mkdir -p /data && chown node:node /data
USER node
VOLUME ["/data"]
EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -qO- http://127.0.0.1:3000/api/health || exit 1

CMD ["node", "server/index.js"]
