plugins {
    alias(libs.plugins.indra)
    alias(libs.plugins.indra.licenser.spotless)
    alias(libs.plugins.paperweight)
    alias(libs.plugins.runpaper)
}

group = "org.geysermc.globallinkserver"

dependencies {
    paperweight.paperDevBundle("1.21.11-R0.1-SNAPSHOT")

    compileOnly(libs.geyser.core)
    compileOnly(libs.floodgate.api)
    // Compiled against the WorldEdit API, provided at runtime by FastAsyncWorldEdit
    compileOnly(libs.worldedit.core) { isTransitive = false }
    compileOnly(libs.worldedit.bukkit) { isTransitive = false }
    implementation(libs.hikaricp)
    implementation(libs.postgresql)
    implementation(libs.bundles.fastutil)

    compileOnly(libs.checker.qual)
}

indra {
    github("GeyserMC", "GlobalLinkServer") {
        ci(true)
        issues(true)
        scm(true)
    }

    mitLicense()

    javaVersions {
        target(21)
    }

    spotless {
        java {
            // Broken until paperweight updates to a newer version of spotless (6.23.3+)
//            palantirJavaFormat()
            formatAnnotations()
        }
        ratchetFrom("origin/master")
    }
}

repositories {
    mavenLocal()

    maven("https://repo.opencollab.dev/main")
    maven("https://repo.papermc.io/repository/maven-public/")
    maven("https://maven.enginehub.org/repo/")

    mavenCentral()

    maven("https://jitpack.io") {
        content { includeGroupByRegex("com\\.github\\..*") }
    }
}

paperweight.reobfArtifactConfiguration = io.papermc.paperweight.userdev.ReobfArtifactConfiguration.MOJANG_PRODUCTION

tasks.jar {
    duplicatesStrategy = DuplicatesStrategy.EXCLUDE
    from(configurations.runtimeClasspath.get().map { if (it.isDirectory) it else zipTree(it) })

    archiveBaseName = "GlobalLinkPlugin"
    archiveVersion = ""
    archiveClassifier = ""
}