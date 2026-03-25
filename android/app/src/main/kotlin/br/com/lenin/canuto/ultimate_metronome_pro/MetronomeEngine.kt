package br.com.lenincanuto.ultimate_metronome_pro

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import android.os.Build
import android.os.Handler
import android.os.HandlerThread
import android.os.Process
import android.os.SystemClock
import io.flutter.plugin.common.EventChannel

class MetronomeEngine(private val context: Context) {

    // ─── Áudio ───────────────────────────────────────────────────────────────

    private var tick1Track: AudioTrack? = null
    private var tick2Track: AudioTrack? = null

    // ─── Timing ──────────────────────────────────────────────────────────────

    private val handlerThread = HandlerThread(
        "MetronomeTimer",
        Process.THREAD_PRIORITY_URGENT_AUDIO
    ).also { it.start() }

    private val handler = Handler(handlerThread.looper)

    private var intervalMs = 500L
    private var numerator = 4
    private var currentBeat = 1
    private var isRunning = false
    private var isPaused = false

    // Padrão de mute por posição dentro de um beat (true = soa, false = silêncio).
    // Verificado em scheduling time no handler thread — zero latência extra.
    private var mutePattern: BooleanArray = booleanArrayOf(true)

    private var nextBeatTime = 0L

    // ─── EventChannel ────────────────────────────────────────────────────────

    var eventSink: EventChannel.EventSink? = null

    // ─── WAV Parser ──────────────────────────────────────────────────────────

    private data class WavData(
        val sampleRate: Int,
        val channels: Int,
        val bitsPerSample: Int,
        val pcmData: ByteArray
    )

    private fun parseWav(bytes: ByteArray): WavData? {
        return try {
            var offset = 12 // skip RIFF/WAVE header
            var sampleRate = 44100
            var channels = 1
            var bitsPerSample = 16
            var dataStart = -1
            var dataSize = 0

            while (offset < bytes.size - 8) {
                val chunkId = String(bytes, offset, 4, Charsets.US_ASCII)
                val chunkSize =
                    (bytes[offset + 4].toInt() and 0xFF) or
                    ((bytes[offset + 5].toInt() and 0xFF) shl 8) or
                    ((bytes[offset + 6].toInt() and 0xFF) shl 16) or
                    ((bytes[offset + 7].toInt() and 0xFF) shl 24)

                when (chunkId) {
                    "fmt " -> {
                        channels = (bytes[offset + 10].toInt() and 0xFF) or
                                   ((bytes[offset + 11].toInt() and 0xFF) shl 8)
                        sampleRate =
                            (bytes[offset + 12].toInt() and 0xFF) or
                            ((bytes[offset + 13].toInt() and 0xFF) shl 8) or
                            ((bytes[offset + 14].toInt() and 0xFF) shl 16) or
                            ((bytes[offset + 15].toInt() and 0xFF) shl 24)
                        bitsPerSample = (bytes[offset + 22].toInt() and 0xFF) or
                                        ((bytes[offset + 23].toInt() and 0xFF) shl 8)
                    }
                    "data" -> {
                        dataStart = offset + 8
                        dataSize = chunkSize
                        break
                    }
                }
                offset += 8 + chunkSize
                if (chunkSize % 2 != 0) offset++ // padding byte
            }

            if (dataStart < 0) return null
            val end = minOf(dataStart + dataSize, bytes.size)
            WavData(sampleRate, channels, bitsPerSample, bytes.copyOfRange(dataStart, end))
        } catch (e: Exception) {
            null
        }
    }

    private fun createAudioTrack(wavData: WavData): AudioTrack? {
        return try {
            val encoding = if (wavData.bitsPerSample == 16)
                AudioFormat.ENCODING_PCM_16BIT else AudioFormat.ENCODING_PCM_8BIT
            val channelMask = if (wavData.channels >= 2)
                AudioFormat.CHANNEL_OUT_STEREO else AudioFormat.CHANNEL_OUT_MONO

            val attrs = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_GAME)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()

            val format = AudioFormat.Builder()
                .setEncoding(encoding)
                .setSampleRate(wavData.sampleRate)
                .setChannelMask(channelMask)
                .build()

            val builder = AudioTrack.Builder()
                .setAudioAttributes(attrs)
                .setAudioFormat(format)
                .setBufferSizeInBytes(wavData.pcmData.size)
                .setTransferMode(AudioTrack.MODE_STATIC)

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                builder.setPerformanceMode(AudioTrack.PERFORMANCE_MODE_LOW_LATENCY)
            }

            builder.build().also { track ->
                track.write(wavData.pcmData, 0, wavData.pcmData.size)
            }
        } catch (e: Exception) {
            null
        }
    }

    private fun playTrack(track: AudioTrack?) {
        track ?: return
        if (track.playState == AudioTrack.PLAYSTATE_PLAYING) {
            track.stop()
        }
        track.rewind()
        track.play()
    }

    // ─── Inicialização ───────────────────────────────────────────────────────

    fun initialize(tick1Bytes: ByteArray, tick2Bytes: ByteArray) {
        releaseTracks()
        tick1Track = parseWav(tick1Bytes)?.let { createAudioTrack(it) }
        tick2Track = parseWav(tick2Bytes)?.let { createAudioTrack(it) }
    }

    private fun releaseTracks() {
        tick1Track?.release()
        tick2Track?.release()
        tick1Track = null
        tick2Track = null
    }

    // ─── Controles ───────────────────────────────────────────────────────────

    fun start(intervalMs: Long, numerator: Int, mutePattern: BooleanArray) {
        if (isRunning) stop()
        this.intervalMs = intervalMs
        this.numerator = numerator
        this.mutePattern = if (mutePattern.isNotEmpty()) mutePattern else booleanArrayOf(true)
        this.currentBeat = 1
        this.isRunning = true
        this.isPaused = false
        nextBeatTime = SystemClock.elapsedRealtime()
        scheduleBeat()
    }

    fun stop() {
        isRunning = false
        isPaused = false
        handler.removeCallbacksAndMessages(null)
        currentBeat = 1
    }

    fun pause() {
        if (!isRunning) return
        isRunning = false
        isPaused = true
        handler.removeCallbacksAndMessages(null)
    }

    fun resume() {
        if (!isPaused) return
        isRunning = true
        isPaused = false
        nextBeatTime = SystemClock.elapsedRealtime()
        scheduleBeat()
    }

    fun updateBpm(newIntervalMs: Long) {
        intervalMs = newIntervalMs
    }

    fun updateSounds(tick1Bytes: ByteArray, tick2Bytes: ByteArray) {
        releaseTracks()
        tick1Track = parseWav(tick1Bytes)?.let { createAudioTrack(it) }
        tick2Track = parseWav(tick2Bytes)?.let { createAudioTrack(it) }
    }

    // ─── Scheduling com drift compensation ───────────────────────────────────

    private fun scheduleBeat() {
        if (!isRunning) return
        val now = SystemClock.elapsedRealtime()
        val delay = maxOf(0L, nextBeatTime - now)
        handler.postDelayed({
            onBeat()
            nextBeatTime += intervalMs
            scheduleBeat()
        }, delay)
    }

    private fun onBeat() {
        // Posição dentro do beat (0-indexed) para lookup no mutePattern.
        // currentBeat é 1-indexed (1 a numerator), mutePattern repete a cada
        // subdivisionFactor ticks. O padrão tem tamanho = subdivisionFactor.
        val patternSize = mutePattern.size
        val posInPattern = (currentBeat - 1) % patternSize
        val shouldPlay = mutePattern[posInPattern]

        if (shouldPlay) {
            val track = if (currentBeat == 1) tick1Track else tick2Track
            playTrack(track)
        }

        eventSink?.success(
            mapOf(
                "type" to "beat",
                "position" to currentBeat,
                "isFirstBeat" to (currentBeat == 1),
            )
        )

        if (currentBeat >= numerator) {
            currentBeat = 1
            eventSink?.success(mapOf("type" to "measure"))
        } else {
            currentBeat++
        }
    }

    // ─── Cleanup ─────────────────────────────────────────────────────────────

    fun dispose() {
        stop()
        releaseTracks()
        handlerThread.quitSafely()
    }
}
