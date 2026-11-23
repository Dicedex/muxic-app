package com.dundamusic.app

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.example.muxic_app/media_notification"
    private val mainHandler = Handler(Looper.getMainLooper())
    private var mediaChannel: MethodChannel? = null

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        mediaChannel = channel

        DundaMediaService.commandDispatcher = { command, positionMs ->
            mainHandler.post {
                if (positionMs != null) {
                    channel.invokeMethod(command, mapOf("positionMs" to positionMs))
                } else {
                    channel.invokeMethod(command, null)
                }
            }
        }

        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "updateMediaState" -> {
                    ensureNotificationPermissionIfNeeded()
                    val args = call.arguments as? Map<*, *>
                    if (args != null) {
                        val intent = Intent(this, DundaMediaService::class.java).apply {
                            action = DundaMediaService.ACTION_UPDATE
                            putExtra("title", args["title"] as? String ?: "Dunda")
                            putExtra("artist", args["artist"] as? String ?: "")
                            putExtra("album", args["album"] as? String ?: "Dunda")
                            putExtra("artworkUrl", args["artworkUrl"] as? String ?: "")
                            putExtra("isPlaying", args["isPlaying"] as? Boolean ?: false)
                            putExtra("isBuffering", args["isBuffering"] as? Boolean ?: false)
                            putExtra("isLive", args["isLive"] as? Boolean ?: false)
                            putExtra("isFavorite", args["isFavorite"] as? Boolean ?: false)
                            putExtra("durationMs", (args["durationMs"] as? Number)?.toLong() ?: 0L)
                            putExtra("positionMs", (args["positionMs"] as? Number)?.toLong() ?: 0L)
                            putExtra("playbackRate", (args["playbackRate"] as? Number)?.toFloat() ?: 1.0f)
                        }
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                            (args["isPlaying"] as? Boolean == true)
                        ) {
                            startForegroundService(intent)
                        } else {
                            startService(intent)
                        }
                    }
                    result.success(null)
                }
                "clearMediaState" -> {
                    val intent = Intent(this, DundaMediaService::class.java).apply {
                        action = DundaMediaService.ACTION_CLEAR
                    }
                    startService(intent)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun ensureNotificationPermissionIfNeeded() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            if (checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
                PackageManager.PERMISSION_GRANTED
            ) {
                requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 7101)
            }
        }
    }

    override fun onDestroy() {
        DundaMediaService.commandDispatcher = null
        mediaChannel?.setMethodCallHandler(null)
        super.onDestroy()
    }
}
