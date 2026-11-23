package com.dundamusic.app

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.Base64
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import kotlin.concurrent.thread
import kotlin.math.abs
import kotlin.math.min
import kotlin.math.sqrt

class MainActivity : FlutterActivity() {
    private val channelName = "com.example.muxic_app/media_notification"
    private val audioListenerChannelName = "com.dundamusic.app/audio_listener"
    private val micPermissionRequestCode = 7102
    private val mainHandler = Handler(Looper.getMainLooper())
    private var mediaChannel: MethodChannel? = null
    private var audioListenerChannel: MethodChannel? = null

    @Volatile
    private var isRecordingAudio = false
    private var audioRecord: AudioRecord? = null
    private var recordingThread: Thread? = null
    private var pendingMicResult: MethodChannel.Result? = null
    private var pendingMaxDurationMs: Int = 4000
    private val capturedPcm = ByteArrayOutputStream()
    private var rmsAccumulator = 0.0
    private var rmsSamples = 0
    private var zcrAccumulator = 0.0
    private var zcrFrames = 0
    private var recordStartMs = 0L

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        mediaChannel = channel

        val listenerChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            audioListenerChannelName
        )
        audioListenerChannel = listenerChannel
        listenerChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "startListening" -> {
                    val maxMs = (call.argument<Int>("maxDurationMs") ?: 4000).coerceIn(1000, 10000)
                    if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) !=
                        PackageManager.PERMISSION_GRANTED
                    ) {
                        pendingMicResult = result
                        pendingMaxDurationMs = maxMs
                        requestPermissions(
                            arrayOf(Manifest.permission.RECORD_AUDIO),
                            micPermissionRequestCode
                        )
                    } else {
                        val started = beginNativeAudioCapture(maxMs)
                        if (started) {
                            result.success(true)
                        } else {
                            result.error("MIC_UNAVAILABLE", "Unable to initialize AudioRecord", null)
                        }
                    }
                }
                "stopListening" -> {
                    val summary = stopNativeAudioCapture()
                    result.success(summary)
                }
                "cancelListening" -> {
                    stopNativeAudioCapture()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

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

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == micPermissionRequestCode) {
            val callback = pendingMicResult
            pendingMicResult = null
            if (callback != null) {
                if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                    val started = beginNativeAudioCapture(pendingMaxDurationMs)
                    if (started) {
                        callback.success(true)
                    } else {
                        callback.error("MIC_UNAVAILABLE", "Unable to initialize AudioRecord", null)
                    }
                } else {
                    callback.error("PERMISSION_DENIED", "Microphone permission denied", null)
                }
            }
        }
    }

    private fun beginNativeAudioCapture(maxDurationMs: Int): Boolean {
        stopNativeAudioCapture()
        val sampleRate = 16000
        val minBuf = AudioRecord.getMinBufferSize(
            sampleRate,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT
        )
        if (minBuf <= 0) return false

        return try {
            val recorder = AudioRecord(
                MediaRecorder.AudioSource.MIC,
                sampleRate,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
                minBuf * 2
            )
            if (recorder.state != AudioRecord.STATE_INITIALIZED) {
                recorder.release()
                return false
            }

            synchronized(capturedPcm) {
                capturedPcm.reset()
                rmsAccumulator = 0.0
                rmsSamples = 0
                zcrAccumulator = 0.0
                zcrFrames = 0
            }

            audioRecord = recorder
            isRecordingAudio = true
            recordStartMs = System.currentTimeMillis()
            recorder.startRecording()

            recordingThread = thread(start = true, name = "DundaAudioListener") {
                val shortBuf = ShortArray(1024)
                val maxBytes = sampleRate * 2 * (maxDurationMs / 1000).coerceAtLeast(1)
                while (isRecordingAudio) {
                    val readCount = recorder.read(shortBuf, 0, shortBuf.size)
                    if (readCount <= 0) continue

                    var sumSq = 0.0
                    var zeroCrossings = 0
                    var lowEnergy = 0.0
                    var highEnergy = 0.0
                    for (i in 0 until readCount) {
                        val s = shortBuf[i].toDouble() / 32768.0
                        sumSq += s * s
                        if (i > 0) {
                            val prev = shortBuf[i - 1].toDouble() / 32768.0
                            if ((s >= 0 && prev < 0) || (s < 0 && prev >= 0)) {
                                zeroCrossings++
                            }
                            highEnergy += abs(s - prev)
                            lowEnergy += abs(s + prev) * 0.5
                        }
                    }

                    val rms = sqrt(sumSq / readCount)
                    val zcr = zeroCrossings.toDouble() / readCount
                    val level = (rms * 3.8).coerceIn(0.0, 1.0)
                    val bass = ((lowEnergy / readCount) * 3.4).coerceIn(0.0, 1.0)
                    val treble = ((highEnergy / readCount) * 3.2).coerceIn(0.0, 1.0)
                    val mid = ((level * 0.65) + (zcr * 0.7)).coerceIn(0.0, 1.0)
                    val elapsed = (System.currentTimeMillis() - recordStartMs).toInt()

                    synchronized(capturedPcm) {
                        rmsAccumulator += rms
                        rmsSamples++
                        zcrAccumulator += zcr
                        zcrFrames++
                        if (capturedPcm.size() < maxBytes) {
                            val bytesToWrite = min(readCount * 2, maxBytes - capturedPcm.size())
                            var bi = 0
                            var si = 0
                            while (bi + 1 < bytesToWrite && si < readCount) {
                                val v = shortBuf[si].toInt()
                                capturedPcm.write(v and 0xFF)
                                capturedPcm.write((v shr 8) and 0xFF)
                                bi += 2
                                si++
                            }
                        }
                    }

                    mainHandler.post {
                        audioListenerChannel?.invokeMethod(
                            "onAudioLevel",
                            mapOf(
                                "level" to level,
                                "bass" to bass,
                                "mid" to mid,
                                "treble" to treble,
                                "elapsedMs" to elapsed
                            )
                        )
                    }
                }
            }
            true
        } catch (_: SecurityException) {
            false
        } catch (_: Exception) {
            false
        }
    }

    private fun stopNativeAudioCapture(): Map<String, Any> {
        isRecordingAudio = false
        try {
            audioRecord?.stop()
        } catch (_: Exception) {
        }
        try {
            audioRecord?.release()
        } catch (_: Exception) {
        }
        audioRecord = null
        try {
            recordingThread?.join(250)
        } catch (_: Exception) {
        }
        recordingThread = null

        val avgRms: Double
        val avgZcr: Double
        val encodedSample: String
        synchronized(capturedPcm) {
            avgRms = if (rmsSamples > 0) rmsAccumulator / rmsSamples else 0.0
            avgZcr = if (zcrFrames > 0) zcrAccumulator / zcrFrames else 0.0
            val rawBytes = capturedPcm.toByteArray()
            encodedSample = if (rawBytes.isNotEmpty()) {
                Base64.encodeToString(rawBytes, Base64.NO_WRAP)
            } else {
                ""
            }
            capturedPcm.reset()
        }
        return mapOf(
            "rmsAvg" to avgRms,
            "zeroCrossingRate" to avgZcr,
            "sampleBase64" to encodedSample,
            "durationMs" to (System.currentTimeMillis() - recordStartMs).coerceAtLeast(0L)
        )
    }

    override fun onDestroy() {
        stopNativeAudioCapture()
        DundaMediaService.commandDispatcher = null
        mediaChannel?.setMethodCallHandler(null)
        audioListenerChannel?.setMethodCallHandler(null)
        super.onDestroy()
    }
}
