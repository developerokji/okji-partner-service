package com.partner.okji

import android.app.ActivityManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.util.Log

class LeadAlertReceiver : BroadcastReceiver() {

    companion object {
        private const val TAG = "LeadAlertReceiver"
        private const val ALERT_DURATION_MS = 30_000L

        private var mediaPlayer: MediaPlayer? = null
        private var wakeLock: PowerManager.WakeLock? = null
        private val mainHandler = Handler(Looper.getMainLooper())
        private var stopRunnable: Runnable? = null
        private var lastBookingDedupeKey: String = ""
        private var lastAlertTimeMs: Long = 0L

        @Synchronized
        fun stopAlert() {
            stopRunnable?.let { mainHandler.removeCallbacks(it) }
            stopRunnable = null
            try {
                mediaPlayer?.let { player ->
                    if (player.isPlaying) {
                        player.stop()
                    }
                    player.reset()
                    player.release()
                }
            } catch (_: Throwable) {
            } finally {
                mediaPlayer = null
            }
            try {
                wakeLock?.let { wl ->
                    if (wl.isHeld) {
                        wl.release()
                    }
                }
            } catch (_: Throwable) {
            } finally {
                wakeLock = null
            }
        }

        private fun isAppInForeground(context: Context): Boolean {
            return try {
                val activityManager =
                    context.getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
                        ?: return false
                val appProcesses = activityManager.runningAppProcesses ?: return false
                val pkgName = context.packageName
                appProcesses.any { proc ->
                    proc.importance == ActivityManager.RunningAppProcessInfo.IMPORTANCE_FOREGROUND &&
                        proc.processName == pkgName
                }
            } catch (_: Throwable) {
                false
            }
        }

        private fun isBroadcastLeadIntent(intent: Intent): Boolean {
            val extras = intent.extras ?: return false
            val rawType = (
                extras.getString("type")
                    ?: extras.getString("notification_type")
                    ?: extras.getString("event")
                    ?: ""
                ).trim().lowercase()

            if (rawType.isNotEmpty()) {
                return rawType == "partner_new_lead" ||
                    rawType == "new_lead" ||
                    rawType.contains("new_lead") ||
                    rawType.contains("broadcast")
            }

            val title = (
                extras.getString("gcm.notification.title")
                    ?: extras.getString("title")
                    ?: ""
                ).lowercase()
            val body = (
                extras.getString("gcm.notification.body")
                    ?: extras.getString("body")
                    ?: extras.getString("message")
                    ?: ""
                ).lowercase()

            if (title.contains("cancel") || title.contains("complete") || body.contains("cancelled")) {
                return false
            }

            return title.contains("new paid lead") ||
                title.contains("new lead") ||
                title.contains("new booking") ||
                body.contains("available in pincode") ||
                body.contains("tap to accept")
        }

        @Synchronized
        fun playBackgroundAlert(context: Context, isBroadcastLead: Boolean) {
            try {
                stopAlert()

                val appContext = context.applicationContext
                val pm = appContext.getSystemService(Context.POWER_SERVICE) as? PowerManager
                wakeLock = pm?.newWakeLock(
                    PowerManager.PARTIAL_WAKE_LOCK,
                    "okji_partner:LeadAlertWakeLock"
                )?.apply {
                    setReferenceCounted(false)
                    acquire(if (isBroadcastLead) ALERT_DURATION_MS + 2000L else 6000L)
                }

                val attrs = AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_NOTIFICATION_RINGTONE)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()

                val soundUri = if (isBroadcastLead) {
                    Uri.parse("android.resource://${appContext.packageName}/${R.raw.beep}")
                } else {
                    RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                }

                if (soundUri == null) return

                val player = MediaPlayer().apply {
                    setAudioAttributes(attrs)
                    setDataSource(appContext, soundUri)
                    isLooping = isBroadcastLead
                    setVolume(1.0f, 1.0f)
                    setOnCompletionListener {
                        if (!isBroadcastLead) {
                            stopAlert()
                        }
                    }
                    setOnErrorListener { _, _, _ ->
                        stopAlert()
                        true
                    }
                    prepare()
                    start()
                }
                mediaPlayer = player

                val durationMs = if (isBroadcastLead) ALERT_DURATION_MS else 5000L
                val runnable = Runnable { stopAlert() }
                stopRunnable = runnable
                mainHandler.postDelayed(runnable, durationMs)

                Log.i(
                    TAG,
                    "Started background alert sound (isBroadcastLead=$isBroadcastLead, durationMs=$durationMs)"
                )
            } catch (e: Throwable) {
                Log.e(TAG, "Error playing background alert: ${e.message}", e)
                stopAlert()
            }
        }
    }

    override fun onReceive(context: Context, intent: Intent?) {
        if (intent == null) return
        val extras = intent.extras ?: return

        // Only handle actual FCM push messages (ignore token refresh / internal intents)
        val hasMessagePayload = extras.containsKey("google.message_id") ||
            extras.containsKey("message_id") ||
            extras.containsKey("gcm.notification.title") ||
            extras.containsKey("type")
        if (!hasMessagePayload) return

        // Foreground is already handled by Dart NotificationService._listenForeground()
        if (isAppInForeground(context)) {
            return
        }

        val now = System.currentTimeMillis()
        val typeStr = extras.getString("type") ?: ""
        val bookingIdStr = extras.getString("bookingId") ?: extras.getString("referenceId") ?: ""
        val titleStr = extras.getString("gcm.notification.title") ?: extras.getString("title") ?: ""
        val dedupeKey = "$typeStr|$bookingIdStr|$titleStr"
        if (dedupeKey.replace("|", "").isNotEmpty() &&
            dedupeKey == lastBookingDedupeKey &&
            now - lastAlertTimeMs < 15_000L
        ) {
            Log.d(TAG, "Skipping duplicate background FCM sound for $dedupeKey")
            return
        }
        lastBookingDedupeKey = dedupeKey
        lastAlertTimeMs = now

        val isBroadcastLead = isBroadcastLeadIntent(intent)
        mainHandler.post {
            playBackgroundAlert(context, isBroadcastLead)
        }
    }
}
