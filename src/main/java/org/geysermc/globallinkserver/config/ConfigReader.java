/*
 * Copyright (c) 2021-2026 GeyserMC
 * Licensed under the MIT license
 * @link https://github.com/GeyserMC/GlobalLinkServer
 */
package org.geysermc.globallinkserver.config;

import org.bukkit.Bukkit;
import org.bukkit.Location;
import org.bukkit.World;
import org.jspecify.annotations.NullMarked;

@NullMarked
public class ConfigReader {
    public static Config readConfig() {
        var database = new Config.Database(
                requireEnv("DB_HOST"),
                requireEnv("DB_USER"),
                requireEnv("DB_PASSWORD"),
                requireEnv("DB_NAME"),
                requireInt("DB_MAX_POOL_SIZE"));

        var worldName = requireEnv("SPAWN_WORLD");
        World world = Bukkit.getWorld(worldName);
        if (world == null) {
            throw new IllegalArgumentException("World '%s' is not loaded".formatted(worldName));
        }

        var spawn = new Location(
                world,
                requireDouble("SPAWN_X"),
                requireDouble("SPAWN_Y"),
                requireDouble("SPAWN_Z"),
                requireFloat("SPAWN_YAW"),
                requireFloat("SPAWN_PITCH"));

        var worldConfig = new Config.World(requireEnv("LOBBY_SCHEMATIC_PATH"), requireBoolean("PASTE_ON_START"));

        return new Config(database, spawn, worldConfig);
    }

    private static String requireEnv(String name) {
        var value = System.getenv(name);
        if (value == null || value.isBlank()) {
            throw new IllegalStateException("Required environment variable %s is not set".formatted(name));
        }
        return value;
    }

    private static int requireInt(String name) {
        var value = requireEnv(name);
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            throw new IllegalStateException("Environment variable %s must be an integer, got '%s'".formatted(name, value), e);
        }
    }

    private static double requireDouble(String name) {
        var value = requireEnv(name);
        try {
            return Double.parseDouble(value);
        } catch (NumberFormatException e) {
            throw new IllegalStateException("Environment variable %s must be a number, got '%s'".formatted(name, value), e);
        }
    }

    private static float requireFloat(String name) {
        var value = requireEnv(name);
        try {
            return Float.parseFloat(value);
        } catch (NumberFormatException e) {
            throw new IllegalStateException("Environment variable %s must be a number, got '%s'".formatted(name, value), e);
        }
    }

    private static boolean requireBoolean(String name) {
        var value = requireEnv(name);
        try {
            return Boolean.parseBoolean(value);
        } catch (NumberFormatException e) {
            throw new IllegalStateException("Environment variable %s must be a number, got '%s'".formatted(name, value), e);
        }
    }
}
