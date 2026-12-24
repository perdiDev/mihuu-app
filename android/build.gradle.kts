allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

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
    if (name == "camera_android_camerax") {
        // camera-core:1.5.3 declares concurrent-futures as runtime-only in its POM,
        // so Gradle 9 omits it from javac's compile classpath when attaching @NonNull annotations.
        pluginManager.withPlugin("com.android.library") {
            dependencies {
                add("implementation", "androidx.concurrent:concurrent-futures:1.1.0")
            }
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
