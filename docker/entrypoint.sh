#!/usr/bin/env bash
#
# Validates configuration from the environment and launches Paper.
set -euo pipefail

# All plugin configuration is required and has no defaults; the plugin fails fast if any is missing.
: "${DB_HOST:?DB_HOST is required}"
: "${DB_USER:?DB_USER is required}"
: "${DB_PASSWORD:?DB_PASSWORD is required}"
: "${DB_NAME:?DB_NAME is required}"
: "${DB_MAX_POOL_SIZE:?DB_MAX_POOL_SIZE is required}"

: "${SPAWN_WORLD:?SPAWN_WORLD is required}"
: "${SPAWN_X:?SPAWN_X is required}"
: "${SPAWN_Y:?SPAWN_Y is required}"
: "${SPAWN_Z:?SPAWN_Z is required}"
: "${SPAWN_YAW:?SPAWN_YAW is required}"
: "${SPAWN_PITCH:?SPAWN_PITCH is required}"

: "${LOBBY_SCHEMATIC_PATH:?LOBBY_SCHEMATIC_PATH is required}"
: "${PASTE_ON_START:?PASTE_ON_START is required}"

# Heap. Paper wants Xms == Xmx. Override MEMORY / JVM_FLAGS from the deployment as needed.
: "${MEMORY:=1G}"
: "${JVM_FLAGS:=-XX:+UseG1GC -XX:+ParallelRefProcEnabled -XX:MaxGCPauseMillis=200 -XX:+UnlockExperimentalVMOptions -XX:+DisableExplicitGC -XX:+AlwaysPreTouch -XX:G1HeapRegionSize=8M}"

# The plugin reads these from the environment, so export them for the JVM to inherit.
export DB_HOST DB_USER DB_PASSWORD DB_NAME DB_MAX_POOL_SIZE \
    SPAWN_WORLD SPAWN_X SPAWN_Y SPAWN_Z SPAWN_YAW SPAWN_PITCH \
    LOBBY_SCHEMATIC_PATH PASTE_ON_START

if [[ ! -f "${LOBBY_SCHEMATIC_PATH}" ]]; then
    echo "WARNING: lobby schematic not found at ${LOBBY_SCHEMATIC_PATH}; the plugin will fail to start." >&2
fi

# shellcheck disable=SC2086
exec java -Xms"${MEMORY}" -Xmx"${MEMORY}" ${JVM_FLAGS} -jar paper.jar --nogui
