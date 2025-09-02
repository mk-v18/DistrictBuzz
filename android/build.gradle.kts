// ✅ For older plugins (not strictly required if only using `plugins {}` block)
buildscript {
    dependencies {
        classpath("com.google.gms:google-services:4.4.2")
    }
}

plugins {
    // ✅ Register Google Services plugin but don’t apply globally
    id("com.google.gms.google-services") version "4.4.2" apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// ✅ Move build folder outside the module for consistency
val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)

    // ✅ Ensure :app is evaluated before subprojects (needed for Flutter)
    project.evaluationDependsOn(":app")
}

// ✅ Register clean task
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
