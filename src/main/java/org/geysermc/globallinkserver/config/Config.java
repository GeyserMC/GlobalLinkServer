/*
 * Copyright (c) 2021-2026 GeyserMC
 * Licensed under the MIT license
 * @link https://github.com/GeyserMC/GlobalLinkServer
 */
package org.geysermc.globallinkserver.config;

import org.bukkit.Location;

public record Config(
    Database database,
    Location spawn,
    World world
) {
    public record Database(
            String hostname,
            String username,
            String password,
            String database,
            int maxPoolSize
    ) {}

    public record World(
            String schematicPath,
            boolean pasteOnStart
    ) {}
}
