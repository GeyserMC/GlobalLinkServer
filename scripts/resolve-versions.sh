#!/usr/bin/env bash
#
# Resolves the latest upstream build of each pinned runtime component and rewrites versions.lock.
# MC_VERSION is read fand left untouched. Everything else is bumped to its latest upstream release.
#
# Run from the repository root.
set -euo pipefail

UA="GeyserMC-GlobalLinkServer-version-resolver"
get() { curl -fsS --retry 3 -A "$UA" "$@"; }

MC_VERSION=$(grep -E '^MC_VERSION=' versions.lock | cut -d= -f2)
if [[ -z "${MC_VERSION}" ]]; then
    echo "MC_VERSION missing from versions.lock" >&2
    exit 1
fi

# --- Paper (latest stable build for the pinned Minecraft version) ---
paper=$(get "https://fill.papermc.io/v3/projects/paper/versions/${MC_VERSION}/builds/latest")
PAPER_BUILD=$(jq -r '.id' <<<"$paper")
PAPER_URL=$(jq -r '.downloads["server:default"].url' <<<"$paper")

# --- Geyser / Floodgate (latest build via the GeyserMC download API) ---
resolve_geysermc() {
    local proj=$1 ver build
    ver=$(get "https://download.geysermc.org/v2/projects/${proj}" | jq -r '.versions[-1]')
    build=$(get "https://download.geysermc.org/v2/projects/${proj}/versions/${ver}" | jq -r '.builds[-1]')
    printf '%s %s\n' "$ver" "$build"
}
read -r GEYSER_VER GEYSER_BUILD < <(resolve_geysermc geyser)
read -r FLOODGATE_VER FLOODGATE_BUILD < <(resolve_geysermc floodgate)
GEYSER_URL="https://download.geysermc.org/v2/projects/geyser/versions/${GEYSER_VER}/builds/${GEYSER_BUILD}/downloads/spigot"
FLOODGATE_URL="https://download.geysermc.org/v2/projects/floodgate/versions/${FLOODGATE_VER}/builds/${FLOODGATE_BUILD}/downloads/spigot"

# --- ViaVersion / ViaBackwards (latest release via Hangar) ---
VIAVERSION_VER=$(get "https://hangar.papermc.io/api/v1/projects/ViaVersion/latestrelease")
VIABACKWARDS_VER=$(get "https://hangar.papermc.io/api/v1/projects/ViaBackwards/latestrelease")
VIAVERSION_URL="https://hangar.papermc.io/api/v1/projects/ViaVersion/versions/${VIAVERSION_VER}/PAPER/download"
VIABACKWARDS_URL="https://hangar.papermc.io/api/v1/projects/ViaBackwards/versions/${VIABACKWARDS_VER}/PAPER/download"

# --- FastAsyncWorldEdit (latest paper release via Modrinth) ---
fawe=$(get "https://api.modrinth.com/v2/project/fastasyncworldedit/version?loaders=%5B%22paper%22%5D")
FAWE_VER=$(jq -r 'map(select(.version_type=="release")) | sort_by(.date_published) | reverse | .[0].version_number' <<<"$fawe")
FAWE_URL=$(jq -r '
    (map(select(.version_type=="release")) | sort_by(.date_published) | reverse | .[0]) as $v
    | ($v.files | map(select(.primary)) | .[0] // $v.files[0]).url
' <<<"$fawe")

for v in PAPER_URL GEYSER_URL FLOODGATE_URL VIAVERSION_URL VIABACKWARDS_URL FAWE_URL; do
    if [[ -z "${!v}" || "${!v}" == "null" ]]; then
        echo "Failed to resolve ${v}" >&2
        exit 1
    fi
done

cat > versions.lock <<EOF
# Pinned runtime component versions for the container image.
# Auto-managed by .github/workflows/build.yml.
# Every component except MC_VERSION tracks its latest upstream build automatically.
#
# MC_VERSION is the anchor: it must match the plugin's paperDevBundle in build.gradle.kts.
# Automatically bumping MC_VERSION is much scarier and not needed because we automatically update
# ViaVersion/ViaBackwards for Java and Geyser for Bedrock.
MC_VERSION=${MC_VERSION}

PAPER_VERSION=${MC_VERSION}-${PAPER_BUILD}
PAPER_URL=${PAPER_URL}

GEYSER_VERSION=${GEYSER_VER}-b${GEYSER_BUILD}
GEYSER_URL=${GEYSER_URL}

FLOODGATE_VERSION=${FLOODGATE_VER}-b${FLOODGATE_BUILD}
FLOODGATE_URL=${FLOODGATE_URL}

VIAVERSION_VERSION=${VIAVERSION_VER}
VIAVERSION_URL=${VIAVERSION_URL}

VIABACKWARDS_VERSION=${VIABACKWARDS_VER}
VIABACKWARDS_URL=${VIABACKWARDS_URL}

FAWE_VERSION=${FAWE_VER}
FAWE_URL=${FAWE_URL}
EOF

echo "Resolved versions:"
grep -E '_VERSION=' versions.lock
