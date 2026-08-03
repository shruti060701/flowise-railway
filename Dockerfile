FROM flowiseai/flowise:3.1.4

# See docker-entrypoint-wrapper.sh for why this image needs a root-then-drop
# wrapper instead of running the base image's own entrypoint directly.
USER root
RUN apk add --no-cache su-exec

COPY docker-entrypoint-wrapper.sh /docker-entrypoint-wrapper.sh
RUN chmod +x /docker-entrypoint-wrapper.sh

ENTRYPOINT ["/docker-entrypoint-wrapper.sh"]
