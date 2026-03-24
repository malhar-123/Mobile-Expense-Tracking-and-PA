// -------------------------------
// Root-level Gradle configuration
// -------------------------------

plugins {
    id("com.android.application") version "8.9.1" apply false
    id("org.jetbrains.kotlin.android") apply false
    id("dev.flutter.flutter-gradle-plugin") apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// ✅ Keeps Flutter’s custom build directory structure
val newBuildDir: Directory =
        rootProject.layout.buildDirectory
                .dir("../../build")
                .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}




// ✅ Standard clean task
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
