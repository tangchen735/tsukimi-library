package com.moonlit.hikari

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.nio.charset.Charset

/**
 * The only platform bridge in the app.
 *
 * Android's JVM already ships the GB18030/UTF-16 decoders, so we reuse them for
 * Chinese TXT files that are not UTF-8. Everything stays on-device.
 */
class MainActivity : FlutterActivity() {
    private val channelName = "com.moonlit.hikari/text_codec"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            channelName,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "decode" -> {
                    val bytes = call.argument<ByteArray>("bytes")
                    val charsetName = call.argument<String>("charset") ?: "GB18030"
                    if (bytes == null) {
                        result.error("bad_args", "bytes is required", null)
                        return@setMethodCallHandler
                    }
                    try {
                        result.success(String(bytes, Charset.forName(charsetName)))
                    } catch (error: Exception) {
                        result.error(
                            "decode_failed",
                            "Unable to decode with $charsetName",
                            error.message,
                        )
                    }
                }

                else -> result.notImplemented()
            }
        }
    }
}
