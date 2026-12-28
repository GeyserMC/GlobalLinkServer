# GlobalLinkServer Plugin

> [!IMPORTANT]
> This repo contains the code for the Geyser Global Linking Server plugin.
> If you want to just link your account, join link.geysermc.org on Minecraft Java or Bedrock.
> For more information visit https://link.geysermc.org/

## Configuration

The plugin is configured entirely through environment variables. Every environment variable listed below is required.

### Database

| Variable | Type | Description |
| --- | --- | --- |
| `DB_HOST` | string | PostgreSQL host. Append `:port` (e.g. `db:5432`) to override the default port. |
| `DB_USER` | string | Database username. |
| `DB_PASSWORD` | string | Database password. |
| `DB_NAME` | string | Database name. |
| `DB_MAX_POOL_SIZE` | integer | Maximum number of connections in the HikariCP pool. |

### Spawn

| Variable | Type | Description |
| --- | --- | --- |
| `SPAWN_WORLD` | string | Name of the spawn world (the Paper `level-name`, normally `world`). |
| `SPAWN_X` | number | Spawn X coordinate. |
| `SPAWN_Y` | number | Spawn Y coordinate. |
| `SPAWN_Z` | number | Spawn Z coordinate. |
| `SPAWN_YAW` | number | Spawn yaw (horizontal rotation, degrees). |
| `SPAWN_PITCH` | number | Spawn pitch (vertical rotation, degrees). |

### Lobby

| Variable | Type | Description |
| --- | --- | --- |
| `LOBBY_SCHEMATIC_PATH` | string | Path to the Sponge `.schem` lobby, pasted into the empty spawn world on startup.|
| `PASTE_ON_START` | boolean | `true` to paste the lobby schematic on every startup; `false` to skip it (e.g. local testing against a pre-built world). |

The container image additionally accepts two optional launcher overrides:
- `MEMORY` (used for both `-Xms` and `-Xmx`; default `1G`)
- `JVM_FLAGS` (defaults to a set of Aikar's G1GC flags)

### Geyser

Bedrock players need port 19132 over both TCP and UDP. These options are needed when running in e.g. Kubernetes:

| Variable | Description |
| --- | --- |
| `GEYSER_BEDROCK_SIGNALING_ADVERTISE_ADDRESSES` | The public IP that Bedrock players connect to, when the server doesn't have that IP itself. |
| `GEYSER_ADVANCED_BEDROCK_HAPROXY_PROTOCOL_WHITELISTED_IPS` | The IP of the proxy that handles HTTPS, which has to use the PROXY protocol. The TCP side of Geyser is plain HTTP. |

Server-level configuration (`server.properties`, `bukkit.yml`, ...) is baked into the container image.

