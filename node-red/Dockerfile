FROM nodered/node-red:4.1

# Extra nodes/modules used by the flows (see package.json)
COPY --chown=node-red:root package.json /data/package.json
RUN cd /data && npm install --omit=dev --no-update-notifier --no-fund

COPY --chown=node-red:root settings.js /data/settings.js
COPY --chown=node-red:root flows.json /data/flows.json
