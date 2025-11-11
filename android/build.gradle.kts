allprojects {
    repositories {
        google()
        mavenCentral()
    }
    afterEvaluate {
        if (pluginManager.hasPlugin("com.android.library")) {
            // 'android' symbol isn't available at this root-project scope in Kotlin DSL.
            // Safely find the android extension and set compileSdk on library modules.
            val androidExt = project.extensions.findByName("android")
            if (androidExt is com.android.build.gradle.LibraryExtension) {
                androidExt.compileSdk = 34
            }
        }
    }
}

// Provide a minimal 'flutter' extra for plugin projects that reference
// 'flutter.compileSdkVersion' during Gradle evaluation. Some plugin
// build.gradle files (from pub cache) expect this property to exist.
rootProject.extensions.extraProperties.set("flutter", mapOf("compileSdkVersion" to 35))

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
