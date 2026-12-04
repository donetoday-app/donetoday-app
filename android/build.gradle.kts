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
    if (project.name != "app") {
        project.afterEvaluate {
            project.extensions.findByType(com.android.build.api.dsl.LibraryExtension::class.java)?.let { libExt ->
                val appCompileSdk = rootProject.project(":app")
                    .extensions
                    .findByType(com.android.build.api.dsl.ApplicationExtension::class.java)
                    ?.compileSdk ?: 36
                val targetCompileSdk = maxOf(appCompileSdk, 36)
                if ((libExt.compileSdk ?: 0) < targetCompileSdk) {
                    libExt.compileSdk = targetCompileSdk
                }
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
