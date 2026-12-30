package com.dominoshak.domino_shak

import android.content.ContentValues
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.provider.MediaStore
import android.widget.Toast
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class MainActivity : FlutterActivity() {
    private val channelName = "com.dominoshak.domino_shak/native"
    private val deepLinkChannelName = "com.dominoshak.domino_shak/deeplink"
    private val deepLinkEventsName = "com.dominoshak.domino_shak/deeplink_events"

    private var pendingLink: String? = null
    private var eventSink: EventChannel.EventSink? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Capture before super.onCreate: Flutter configures the engine (and the
        // Dart side calls getInitialLink) inside that call.
        rememberLink(intent)
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        rememberLink(intent)
    }

    private fun saveBackup(data: String): String? {
        val stamp = SimpleDateFormat("yyyyMMdd-HHmmss", Locale.US).format(Date())
        val name = "domino-shak-backup-" + stamp + ".json"
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val values = ContentValues().apply {
                    put(MediaStore.MediaColumns.DISPLAY_NAME, name)
                    put(MediaStore.MediaColumns.MIME_TYPE, "application/json")
                    put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
                    put(MediaStore.MediaColumns.IS_PENDING, 1)
                }
                val resolver = contentResolver
                val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                    ?: return null
                val out = resolver.openOutputStream(uri)
                if (out == null) {
                    resolver.delete(uri, null, null)
                    return null
                }
                out.use { it.write(data.toByteArray(Charsets.UTF_8)) }
                val done = ContentValues().apply {
                    put(MediaStore.MediaColumns.IS_PENDING, 0)
                }
                resolver.update(uri, done, null, null)
                "Downloads/$name"
            } else {
                val dir = getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS) ?: filesDir
                if (!dir.exists()) dir.mkdirs()
                val file = File(dir, name)
                FileOutputStream(file).use { it.write(data.toByteArray(Charsets.UTF_8)) }
                file.absolutePath
            }
        } catch (e: Exception) {
            null
        }
    }

    private fun rememberLink(intent: Intent) {
        val link = intent.data?.toString()?.takeIf { it.isNotBlank() } ?: return
        val sink = eventSink
        if (sink == null) {
            pendingLink = link
        } else {
            sink.success(link)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            channelName,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "toast" -> {
                    val text = call.arguments as? String
                    if (text.isNullOrBlank()) {
                        result.error("bad_args", "Toast text is empty", null)
                    } else {
                        Toast.makeText(applicationContext, text, Toast.LENGTH_SHORT).show()
                        result.success(true)
                    }
                }
                "saveBackup" -> {
                    val data = call.arguments as? String
                    if (data.isNullOrBlank() || data.length > 100000) {
                        result.error("bad_args", "Backup data is invalid", null)
                    } else {
                        val saved = saveBackup(data)
                        if (saved == null) {
                            result.error("io_error", "Could not save backup", null)
                        } else {
                            result.success(saved)
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            deepLinkChannelName,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getInitialLink" -> {
                    result.success(pendingLink)
                    pendingLink = null
                }
                else -> result.notImplemented()
            }
        }

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            deepLinkEventsName,
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                // Do not flush pendingLink here: it belongs to getInitialLink().
                // Emitting before Dart subscribes to the stream would lose it.
                eventSink = events
            }

            override fun onCancel(arguments: Any?) {
                eventSink = null
            }
        })
    }
}
