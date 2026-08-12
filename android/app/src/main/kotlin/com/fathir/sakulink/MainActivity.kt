package com.fathir.sakulink

import android.app.Activity
import android.content.Intent
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import android.net.Uri
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.BufferedReader
import java.io.InputStreamReader
import kotlin.concurrent.thread
import kotlin.math.PI
import kotlin.math.exp
import kotlin.math.sin

class MainActivity : FlutterActivity() {
    private val channelName = "com.fathir.sakulink/platform"
    private val reqCreateBackup = 4101
    private val reqOpenBackup = 4102

    private var pendingBackupContent: String? = null
    private var pendingResult: MethodChannel.Result? = null
    private var sharedText: String? = null
    private var methodChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleIncomingIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleIncomingIntent(intent)
        if (!sharedText.isNullOrBlank()) {
            methodChannel?.invokeMethod("sharedTextAvailable", null)
        }
    }

    private fun handleIncomingIntent(intent: Intent?) {
        if (intent?.action == Intent.ACTION_SEND && intent.type?.startsWith("text/") == true) {
            sharedText = intent.getStringExtra(Intent.EXTRA_TEXT)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        methodChannel = channel
        channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "openUrl" -> {
                        val url = call.argument<String>("url")
                        if (url.isNullOrBlank()) {
                            result.success(false)
                        } else {
                            try {
                                val viewIntent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
                                viewIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                startActivity(viewIntent)
                                result.success(true)
                            } catch (e: Exception) {
                                result.success(false)
                            }
                        }
                    }
                    "consumeSharedText" -> {
                        val value = sharedText
                        sharedText = null
                        result.success(value)
                    }
                    "createBackupFile" -> {
                        val content = call.argument<String>("content") ?: ""
                        val fileName = call.argument<String>("fileName") ?: "sakulink-cadangan.json"
                        if (pendingResult != null) {
                            result.error("BUSY", "Permintaan file sedang berjalan", null)
                            return@setMethodCallHandler
                        }
                        pendingBackupContent = content
                        pendingResult = result
                        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "application/json"
                            putExtra(Intent.EXTRA_TITLE, fileName)
                        }
                        startActivityForResult(intent, reqCreateBackup)
                    }
                    "openBackupFile" -> {
                        if (pendingResult != null) {
                            result.error("BUSY", "Permintaan file sedang berjalan", null)
                            return@setMethodCallHandler
                        }
                        pendingResult = result
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "application/json"
                            putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("application/json", "text/plain", "*/*"))
                        }
                        startActivityForResult(intent, reqOpenBackup)
                    }
                    "playCompanionTone" -> {
                        val kind = call.argument<String>("kind") ?: "tap"
                        playTone(kind)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == reqCreateBackup) {
            val res = pendingResult
            val content = pendingBackupContent
            pendingResult = null
            pendingBackupContent = null
            if (resultCode == Activity.RESULT_OK && data?.data != null && content != null) {
                try {
                    contentResolver.openOutputStream(data.data!!)?.use { out ->
                        out.write(content.toByteArray(Charsets.UTF_8))
                    }
                    res?.success(true)
                } catch (e: Exception) {
                    res?.error("WRITE_ERR", e.message, null)
                }
            } else {
                res?.success(false)
            }
        } else if (requestCode == reqOpenBackup) {
            val res = pendingResult
            pendingResult = null
            if (resultCode == Activity.RESULT_OK && data?.data != null) {
                try {
                    val text = contentResolver.openInputStream(data.data!!)?.use { stream ->
                        BufferedReader(InputStreamReader(stream, Charsets.UTF_8)).readText()
                    }
                    res?.success(text)
                } catch (e: Exception) {
                    res?.error("READ_ERR", e.message, null)
                }
            } else {
                res?.success(null)
            }
        }
    }

    private fun playTone(kind: String) {
        thread(start = true) {
            try {
                val sampleRate = 22050
                val durationMs = if (kind == "save") 160 else 100
                val count = sampleRate * durationMs / 1000
                val samples = ShortArray(count)
                val baseFreq = when (kind) {
                    "save" -> 587.33
                    "pet" -> 659.25
                    else -> 523.25
                }
                for (i in 0 until count) {
                    val t = i.toDouble() / sampleRate
                    val freq = if (kind == "save" && i > count / 2) 783.99 else baseFreq
                    val env = exp(-t * 16.0)
                    val valSample = sin(2.0 * PI * freq * t) * env * 0.25
                    samples[i] = (valSample * Short.MAX_VALUE).toInt().toShort()
                }
                val track = AudioTrack.Builder()
                    .setAudioAttributes(
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                            .build()
                    )
                    .setAudioFormat(
                        AudioFormat.Builder()
                            .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                            .setSampleRate(sampleRate)
                            .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                            .build()
                    )
                    .setBufferSizeInBytes(samples.size * 2)
                    .setTransferMode(AudioTrack.MODE_STATIC)
                    .build()
                track.write(samples, 0, samples.size)
                track.play()
                Thread.sleep((durationMs + 40).toLong())
                track.release()
            } catch (_: Exception) {
            }
        }
    }
}
