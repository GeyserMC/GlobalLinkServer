# syntax=docker/dockerfile:1
#
# Runtime image for the GlobalLinkServer Paper plugin.
#
# The GlobalLinkPlugin.jar is built by the GH workflow and copied in from the build context.
# Paper and the pinned plugins are downloaded from the URLs in versions.lock, which is kept current automatically
# by the GH workflow. The lobby world is delivered at runtime.

FROM eclipse-temurin:21-jre-alpine

ENV SERVER_DIR=/opt/globallink
WORKDIR ${SERVER_DIR}

# Pinned component download URLs, supplied from versions.lock by the build workflow.
ARG MC_VERSION
ARG PAPER_URL
ARG GEYSER_URL
ARG FLOODGATE_URL
ARG VIAVERSION_URL
ARG VIABACKWARDS_URL
ARG FAWE_URL

RUN apk add --no-cache bash curl tini \
    && mkdir -p plugins \
    && curl -fSL --retry 3 "${PAPER_URL}"        -o paper.jar \
    && curl -fSL --retry 3 "${GEYSER_URL}"       -o plugins/Geyser-Spigot.jar \
    && curl -fSL --retry 3 "${FLOODGATE_URL}"    -o plugins/floodgate-spigot.jar \
    && curl -fSL --retry 3 "${VIAVERSION_URL}"   -o plugins/ViaVersion.jar \
    && curl -fSL --retry 3 "${VIABACKWARDS_URL}" -o plugins/ViaBackwards.jar \
    && curl -fSL --retry 3 "${FAWE_URL}"         -o plugins/FastAsyncWorldEdit.jar \
    # The server writes to its own directory, see USER
    && chmod -R g=u .

# The plugin jar, built by the workflow before `docker build`.
COPY build/libs/GlobalLinkPlugin.jar plugins/GlobalLinkPlugin.jar

# Baked server configuration. These live in the image at SERVER_DIR; runtime volumes mount elsewhere
# (e.g. /schematics) so they are never shadowed.
# Group-writable, because Paper rewrites its configuration on startup.
COPY --chmod=664 docker/server.properties docker/bukkit.yml docker/eula.txt ./
COPY --chmod=755 docker/entrypoint.sh /entrypoint.sh

# Record what was baked, for image labels / debugging.
LABEL org.opencontainers.image.title="GlobalLinkServer" \
      org.opencontainers.image.source="https://github.com/GeyserMC/GlobalLinkServer" \
      org.geysermc.globallink.mc-version="${MC_VERSION}"

EXPOSE 25565/tcp
# Bedrock uses both: TCP to set up the connection, UDP to play
EXPOSE 19132/tcp
EXPOSE 19132/udp

# No need to run as root. Any other user works as well, as long as it is in the root group.
USER 1000:0

ENTRYPOINT ["/sbin/tini", "--", "/entrypoint.sh"]
