
package com.example.studymate

import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "studymate/browser"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->

            if (call.method == "openInBrowser") {
                val url = call.argument<String>("url")
                val packageName = call.argument<String>("package")

                if (url.isNullOrBlank() || packageName.isNullOrBlank()) {
                    result.error("INVALID_DATA", "Missing URL or browser", null)
                    return@setMethodCallHandler
                }

                try {
                    val intent = Intent(
                        Intent.ACTION_VIEW,
                        Uri.parse(url)
                    )

                    intent.setPackage(packageName)
                    startActivity(intent)
                    result.success(true)

                } catch (e: Exception) {
                    result.error(
                        "OPEN_ERROR",
                        "Unable to open the selected browser",
                        e.message
                    )
                }

            } else {
                result.notImplemented()
            }
        }
    }
}
