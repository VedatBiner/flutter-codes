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
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

// ======================================================
// share_plus - Android SDK 37 uyumluluk düzenlemesi
// ======================================================

subprojects {
    if (name == "share_plus") {
        plugins.withId("com.android.library") {
            extensions.configure<
                    com.android.build.api.variant.LibraryAndroidComponentsExtension
                    > {
                finalizeDsl {
                    it.compileSdk = 37

                    println(
                        "[Kelimelik V3] share_plus compileSdk = ${it.compileSdk}"
                    )
                }
            }
        }
    }
}

