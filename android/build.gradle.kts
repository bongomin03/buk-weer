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

    afterEvaluate {
        if (project.name == "google_sign_in_android") {
            project.dependencies.add("implementation", "com.google.android.gms:play-services-auth:21.2.0")
            project.dependencies.add("implementation", "com.google.android.gms:play-services-base:18.5.0")
            project.dependencies.add("implementation", "com.google.android.gms:play-services-tasks:18.2.0")
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
