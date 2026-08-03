#!/bin/sh
set -e

# Railway creates fresh volumes owned by root. Flowise's own official image
# runs as the non-root `node` user (confirmed via its Dockerfile and its own
# docker-compose.yml comment: "Ensure the host directory is writable by that
# user"), so a freshly mounted, root-owned /home/node/.flowise crashes on
# first write - the same class of bug found on the pgAdmin template. Fixed
# proactively here instead of waiting to discover it live.
mkdir -p /home/node/.flowise
chown -R node:node /home/node/.flowise

exec su-exec node flowise start
