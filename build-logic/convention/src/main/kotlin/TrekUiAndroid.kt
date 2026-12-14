import com.android.build.api.dsl.CommonExtension
import java.util.Properties
import org.gradle.api.JavaVersion
import org.gradle.api.Project

/** SDK levels and JVM target shared by every TrekUI module. */
internal object TrekUiSdk {
    const val COMPILE = 37
    const val MIN = 24
    const val TARGET = 37
    val JAVA = JavaVersion.VERSION_17
}

/**
 * What the library and the four apps share: SDK levels, Java/Kotlin target 17 (AGP's built-in Kotlin takes
 * its jvmTarget from targetCompatibility), the instrumentation runner, JVM unit tests that get default values
 * from android.jar stubs, and lint that reports (XML + HTML) instead of failing the build.
 */
internal fun CommonExtension.configureTrekUiAndroid() {
    compileSdk = TrekUiSdk.COMPILE
    defaultConfig.minSdk = TrekUiSdk.MIN
    defaultConfig.testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
    compileOptions.sourceCompatibility = TrekUiSdk.JAVA
    compileOptions.targetCompatibility = TrekUiSdk.JAVA
    testOptions.unitTests.isReturnDefaultValues = true
    // Robolectric fetches its Android runtime jars itself, from Maven Central unless told otherwise; Central
    // answers CI's bursts with 429 Too Many Requests, so it uses Google's mirror (as settings.gradle.kts does).
    testOptions.unitTests.all {
        it.systemProperty("robolectric.dependency.repo.url", MAVEN_CENTRAL_MIRROR)
        it.systemProperty("robolectric.dependency.repo.id", "maven-central-google-mirror")
    }
    lint.abortOnError = false
    lint.checkReleaseBuilds = true
}

/** Google's mirror of Maven Central (see settings.gradle.kts). */
internal const val MAVEN_CENTRAL_MIRROR = "https://maven-central.storage-download.googleapis.com/maven2/"

/** Reads a properties file under the root project; empty when the file is missing (e.g. no signing/ locally). */
internal fun Project.rootProperties(path: String): Properties {
    val text = providers.fileContents(rootProject.layout.projectDirectory.file(path)).asText.orNull
    return Properties().apply { if (text != null) load(text.reader()) }
}
