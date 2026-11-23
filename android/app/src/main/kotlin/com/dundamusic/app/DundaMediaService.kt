package com.dundamusic.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.media.MediaMetadata
import android.media.session.MediaSession
import android.media.session.PlaybackState
import android.os.Build
import android.os.IBinder
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.Executors

/**
 * Foreground MediaPlayback service delivering a Spotify / Apple Music style
 * Android notification shade & lock-screen player with album artwork, seek/live
 * state, Favorite heart action, and transport buttons (Prev, Play/Pause, Next).
 */
class DundaMediaService : Service() {

    companion object {
        const val CHANNEL_ID = "dunda_media_playback_channel"
        const val NOTIFICATION_ID = 7101

        const val ACTION_UPDATE = "com.example.muxic_app.ACTION_UPDATE"
        const val ACTION_CLEAR = "com.example.muxic_app.ACTION_CLEAR"
        const val ACTION_PLAY = "com.example.muxic_app.ACTION_PLAY"
        const val ACTION_PAUSE = "com.example.muxic_app.ACTION_PAUSE"
        const val ACTION_NEXT = "com.example.muxic_app.ACTION_NEXT"
        const val ACTION_PREV = "com.example.muxic_app.ACTION_PREV"
        const val ACTION_STOP = "com.example.muxic_app.ACTION_STOP"
        const val ACTION_FAVORITE = "com.example.muxic_app.ACTION_FAVORITE"

        @Volatile
        var commandDispatcher: ((String, Long?) -> Unit)? = null
    }

    private lateinit var mediaSession: MediaSession
    private val artExecutor = Executors.newSingleThreadExecutor()

    private var currentArtworkUrl: String = ""
    private var currentBitmap: Bitmap? = null

    private var lastTitle: String = "Dunda"
    private var lastArtist: String = ""
    private var lastAlbum: String = "Dunda"
    private var lastIsPlaying: Boolean = false
    private var lastIsBuffering: Boolean = false
    private var lastIsLive: Boolean = false
    private var lastIsFavorite: Boolean = false
    private var lastDurationMs: Long = 0L
    private var lastPositionMs: Long = 0L
    private var lastRate: Float = 1.0f

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
        mediaSession = MediaSession(this, "DundaMediaSession").apply {
            setCallback(object : MediaSession.Callback() {
                override fun onPlay() {
                    commandDispatcher?.invoke("play", null)
                }

                override fun onPause() {
                    commandDispatcher?.invoke("pause", null)
                }

                override fun onSkipToNext() {
                    commandDispatcher?.invoke("next", null)
                }

                override fun onSkipToPrevious() {
                    commandDispatcher?.invoke("previous", null)
                }

                override fun onStop() {
                    commandDispatcher?.invoke("stop", null)
                    stopPlaybackNotification()
                }

                override fun onSeekTo(pos: Long) {
                    if (!lastIsLive) {
                        commandDispatcher?.invoke("seekTo", pos)
                    }
                }

                override fun onCustomAction(action: String, extras: android.os.Bundle?) {
                    if (action == ACTION_FAVORITE) {
                        commandDispatcher?.invoke("toggleFavorite", null)
                    }
                }
            })
            isActive = true
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_PLAY -> commandDispatcher?.invoke("play", null)
            ACTION_PAUSE -> commandDispatcher?.invoke("pause", null)
            ACTION_NEXT -> commandDispatcher?.invoke("next", null)
            ACTION_PREV -> commandDispatcher?.invoke("previous", null)
            ACTION_FAVORITE -> commandDispatcher?.invoke("toggleFavorite", null)
            ACTION_STOP, ACTION_CLEAR -> {
                if (intent.action == ACTION_STOP) {
                    commandDispatcher?.invoke("stop", null)
                }
                stopPlaybackNotification()
            }
            ACTION_UPDATE -> {
                lastTitle = intent.getStringExtra("title") ?: "Dunda"
                lastArtist = intent.getStringExtra("artist") ?: ""
                lastAlbum = intent.getStringExtra("album") ?: "Dunda"
                lastIsPlaying = intent.getBooleanExtra("isPlaying", false)
                lastIsBuffering = intent.getBooleanExtra("isBuffering", false)
                lastIsLive = intent.getBooleanExtra("isLive", false)
                lastIsFavorite = intent.getBooleanExtra("isFavorite", false)
                lastDurationMs = intent.getLongExtra("durationMs", 0L)
                lastPositionMs = intent.getLongExtra("positionMs", 0L)
                lastRate = intent.getFloatExtra("playbackRate", 1.0f)

                val artworkUrl = intent.getStringExtra("artworkUrl") ?: ""
                if (artworkUrl != currentArtworkUrl) {
                    currentArtworkUrl = artworkUrl
                    currentBitmap = null
                    fetchArtworkAsync(artworkUrl)
                }
                publishSessionAndNotification()
            }
        }
        return START_NOT_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        mediaSession.isActive = false
        mediaSession.release()
        artExecutor.shutdownNow()
        super.onDestroy()
    }

    private fun stopPlaybackNotification() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        nm.cancel(NOTIFICATION_ID)
        stopSelf()
    }

    private fun fetchArtworkAsync(urlOrAsset: String) {
        if (urlOrAsset.isBlank()) return
        artExecutor.execute {
            val loaded = try {
                if (urlOrAsset.startsWith("http://") || urlOrAsset.startsWith("https://")) {
                    val conn = (URL(urlOrAsset).openConnection() as HttpURLConnection).apply {
                        connectTimeout = 5000
                        readTimeout = 5000
                        instanceFollowRedirects = true
                    }
                    conn.inputStream.use { BitmapFactory.decodeStream(it) }
                } else {
                    val cleanAsset = urlOrAsset.removePrefix("/")
                    assets.open("flutter_assets/$cleanAsset").use {
                        BitmapFactory.decodeStream(it)
                    }
                }
            } catch (_: Exception) {
                null
            }
            if (loaded != null && urlOrAsset == currentArtworkUrl) {
                currentBitmap = loaded
                publishSessionAndNotification()
            }
        }
    }

    private fun publishSessionAndNotification() {
        val metaBuilder = MediaMetadata.Builder()
            .putString(MediaMetadata.METADATA_KEY_TITLE, lastTitle)
            .putString(MediaMetadata.METADATA_KEY_ARTIST, lastArtist)
            .putString(MediaMetadata.METADATA_KEY_ALBUM, lastAlbum)
            .putLong(
                MediaMetadata.METADATA_KEY_DURATION,
                if (lastIsLive || lastDurationMs <= 0L) -1L else lastDurationMs
            )

        currentBitmap?.let { bmp ->
            metaBuilder.putBitmap(MediaMetadata.METADATA_KEY_ALBUM_ART, bmp)
            metaBuilder.putBitmap(MediaMetadata.METADATA_KEY_ART, bmp)
        }
        mediaSession.setMetadata(metaBuilder.build())

        val stateCode = when {
            lastIsBuffering -> PlaybackState.STATE_BUFFERING
            lastIsPlaying -> PlaybackState.STATE_PLAYING
            else -> PlaybackState.STATE_PAUSED
        }

        var actions = PlaybackState.ACTION_PLAY or
            PlaybackState.ACTION_PAUSE or
            PlaybackState.ACTION_PLAY_PAUSE or
            PlaybackState.ACTION_SKIP_TO_PREVIOUS or
            PlaybackState.ACTION_SKIP_TO_NEXT or
            PlaybackState.ACTION_STOP
        if (!lastIsLive && lastDurationMs > 0L) {
            actions = actions or PlaybackState.ACTION_SEEK_TO
        }

        val favIconRes = if (lastIsFavorite) {
            android.R.drawable.btn_star_big_on
        } else {
            android.R.drawable.btn_star_big_off
        }

        val stateBuilder = PlaybackState.Builder()
            .setActions(actions)
            .setState(
                stateCode,
                if (lastIsLive) PlaybackState.PLAYBACK_POSITION_UNKNOWN else lastPositionMs,
                if (lastIsPlaying) lastRate else 0f
            )
            .addCustomAction(
                PlaybackState.CustomAction.Builder(
                    ACTION_FAVORITE,
                    if (lastIsFavorite) "Saved" else "Save",
                    favIconRes
                ).build()
            )
        mediaSession.setPlaybackState(stateBuilder.build())

        val launchIntent = packageManager.getLaunchIntentForPackage(packageName)?.apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val contentPendingIntent = PendingIntent.getActivity(
            this,
            0,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        fun serviceActionIntent(action: String, requestCode: Int): PendingIntent {
            val i = Intent(this, DundaMediaService::class.java).apply { this.action = action }
            return PendingIntent.getService(
                this,
                requestCode,
                i,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }

        val playPauseAction = if (lastIsPlaying) {
            Notification.Action.Builder(
                android.R.drawable.ic_media_pause,
                "Pause",
                serviceActionIntent(ACTION_PAUSE, 2)
            ).build()
        } else {
            Notification.Action.Builder(
                android.R.drawable.ic_media_play,
                "Play",
                serviceActionIntent(ACTION_PLAY, 1)
            ).build()
        }

        val prevAction = Notification.Action.Builder(
            android.R.drawable.ic_media_previous,
            "Previous",
            serviceActionIntent(ACTION_PREV, 3)
        ).build()

        val nextAction = Notification.Action.Builder(
            android.R.drawable.ic_media_next,
            "Next",
            serviceActionIntent(ACTION_NEXT, 4)
        ).build()

        val favoriteAction = Notification.Action.Builder(
            favIconRes,
            if (lastIsFavorite) "Saved" else "Save",
            serviceActionIntent(ACTION_FAVORITE, 5)
        ).build()

        val stopAction = Notification.Action.Builder(
            android.R.drawable.ic_menu_close_clear_cancel,
            "Dismiss",
            serviceActionIntent(ACTION_STOP, 6)
        ).build()

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }

        builder
            .setSmallIcon(R.drawable.ic_dunda_notification)
            .setContentTitle(lastTitle)
            .setContentText(if (lastIsLive) "$lastArtist â€¢ LIVE" else lastArtist)
            .setSubText(lastAlbum)
            .setContentIntent(contentPendingIntent)
            .setDeleteIntent(serviceActionIntent(ACTION_STOP, 7))
            .setOngoing(lastIsPlaying)
            .setOnlyAlertOnce(true)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .addAction(prevAction)
            .addAction(playPauseAction)
            .addAction(nextAction)
            .addAction(favoriteAction)
            .addAction(stopAction)
            .setStyle(
                Notification.MediaStyle()
                    .setMediaSession(mediaSession.sessionToken)
                    .setShowActionsInCompactView(0, 1, 2)
            )

        currentBitmap?.let { builder.setLargeIcon(it) }

        val notification = builder.build()
        if (lastIsPlaying) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(
                    NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK
                )
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
        } else {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.notify(NOTIFICATION_ID, notification)
        }
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Dunda Playback Controls",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Spotify & Apple Music style lock-screen and shade media controls"
                setShowBadge(false)
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            }
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.createNotificationChannel(channel)
        }
    }
}

