import AVFoundation
import Darwin
import Flutter

class MetronomeEngine {

    // ─── Áudio ───────────────────────────────────────────────────────────────

    private let audioEngine  = AVAudioEngine()
    private let tick1Player  = AVAudioPlayerNode()
    private let tick2Player  = AVAudioPlayerNode()
    private var tick1Buffer: AVAudioPCMBuffer?
    private var tick2Buffer: AVAudioPCMBuffer?

    // ─── Timing ──────────────────────────────────────────────────────────────

    private let timingQueue = DispatchQueue(
        label: "br.com.lenincanuto.metronome.timing",
        qos: .userInteractive
    )
    private var timer: DispatchSourceTimer?

    private var intervalNs:  UInt64 = 500_000_000
    private var numerator:   Int    = 4
    private var currentBeat: Int    = 1
    private var isRunning:   Bool   = false
    private var isPaused:    Bool   = false

    // Padrão de mute por posição dentro de um beat (true = soa, false = silêncio).
    // Verificado em scheduling time no timingQueue — zero latência extra.
    private var mutePattern: [Bool] = [true]

    // Converte nanosegundos para unidades de mach_absolute_time (host time).
    private var timebaseInfo = mach_timebase_info_data_t()

    // ─── EventChannel ────────────────────────────────────────────────────────

    var eventSink: FlutterEventSink?

    // ─── Audio interruption ───────────────────────────────────────────────────

    private var interruptionObserver: NSObjectProtocol?

    // ─── Init ────────────────────────────────────────────────────────────────

    init() {
        mach_timebase_info(&timebaseInfo)
        setupAudioEngine()
        registerInterruptionObserver()
    }

    private func setupAudioEngine() {
        audioEngine.attach(tick1Player)
        audioEngine.attach(tick2Player)

        do {
            let session = AVAudioSession.sharedInstance()
            // .mixWithOthers: permite continuar tocando junto com música de outros apps.
            // .playback sem AVAudioSessionCategoryOptionMixWithOthers já garante background audio,
            // desde que UIBackgroundModes/audio esteja no Info.plist.
            try session.setCategory(.playback, mode: .default, options: .mixWithOthers)
            // Buffer de I/O reduzido: ~5 ms de latência de saída (padrão é 23 ms).
            try session.setPreferredIOBufferDuration(0.005)
            try session.setActive(true)
        } catch {
            print("MetronomeEngine: erro ao configurar AVAudioSession: \(error)")
        }
    }

    // ─── Inicialização de sons ───────────────────────────────────────────────

    func initialize(tick1Data: Data, tick2Data: Data) {
        tick1Buffer = loadBuffer(data: tick1Data, player: tick1Player)
        tick2Buffer = loadBuffer(data: tick2Data, player: tick2Player)
        startAudioEngine()
    }

    /// Dart envia os bytes do WAV diretamente.
    /// Escrevemos num temp file, lemos com AVAudioFile e apagamos em seguida.
    private func loadBuffer(data: Data, player: AVAudioPlayerNode) -> AVAudioPCMBuffer? {
        let tmpURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString + ".wav")
        do {
            try data.write(to: tmpURL)
            let file = try AVAudioFile(forReading: tmpURL)
            guard let buffer = AVAudioPCMBuffer(
                pcmFormat: file.processingFormat,
                frameCapacity: AVAudioFrameCount(file.length)
            ) else {
                try? FileManager.default.removeItem(at: tmpURL)
                return nil
            }
            try file.read(into: buffer)
            try? FileManager.default.removeItem(at: tmpURL)

            audioEngine.disconnectNodeOutput(player)
            audioEngine.connect(player, to: audioEngine.mainMixerNode, format: file.processingFormat)

            return buffer
        } catch {
            try? FileManager.default.removeItem(at: tmpURL)
            print("MetronomeEngine: erro ao carregar buffer: \(error)")
            return nil
        }
    }

    private func startAudioEngine() {
        guard !audioEngine.isRunning else { return }
        guard tick1Buffer != nil || tick2Buffer != nil else {
            print("MetronomeEngine: nenhum buffer carregado, engine não iniciado")
            return
        }
        do {
            try audioEngine.start()
            // Mantém os players rodando (saída silenciosa entre batidas).
            // Buffers agendados são renderizados no instante correto pelo hardware.
            tick1Player.play()
            tick2Player.play()
        } catch {
            print("MetronomeEngine: erro ao iniciar AVAudioEngine: \(error)")
        }
    }

    // ─── Controles ───────────────────────────────────────────────────────────

    func start(intervalMs: Int, numerator: Int, mutePattern: [Bool]) {
        stop()
        self.intervalNs  = UInt64(intervalMs) * 1_000_000
        self.numerator   = numerator
        self.mutePattern = mutePattern.isEmpty ? [true] : mutePattern
        self.currentBeat = 1
        self.isRunning   = true
        self.isPaused    = false
        startTimer(immediate: true)
    }

    func stop() {
        isRunning = false
        isPaused  = false
        cancelTimer()
        currentBeat = 1
    }

    func pause() {
        guard isRunning else { return }
        isRunning = false
        isPaused  = true
        cancelTimer()
    }

    func resume() {
        guard isPaused else { return }
        isRunning = true
        isPaused  = false
        startTimer(immediate: false)
    }

    func updateBpm(intervalMs: Int) {
        intervalNs = UInt64(intervalMs) * 1_000_000
        if isRunning {
            cancelTimer()
            startTimer(immediate: false)
        }
    }

    func updateSounds(tick1Data: Data, tick2Data: Data) {
        tick1Buffer = loadBuffer(data: tick1Data, player: tick1Player)
        tick2Buffer = loadBuffer(data: tick2Data, player: tick2Player)
    }

    // ─── Timer ───────────────────────────────────────────────────────────────

    private func startTimer(immediate: Bool) {
        let newTimer = DispatchSource.makeTimerSource(flags: .strict, queue: timingQueue)
        let start: DispatchTime = immediate ? .now() : .now() + .nanoseconds(Int(intervalNs))
        newTimer.schedule(
            deadline: start,
            repeating: .nanoseconds(Int(intervalNs)),
            leeway: .nanoseconds(0)
        )
        newTimer.setEventHandler { [weak self] in self?.onBeat() }
        newTimer.resume()
        timer = newTimer
    }

    private func cancelTimer() {
        timer?.cancel()
        timer = nil
    }

    // ─── Beat ────────────────────────────────────────────────────────────────

    /// Converte nanosegundos para unidades de mach host time.
    private func nsToHostTime(_ ns: UInt64) -> UInt64 {
        // host_time = ns * denom / numer
        // (inverso de: ns = host_time * numer / denom)
        return ns &* UInt64(timebaseInfo.denom) / UInt64(timebaseInfo.numer)
    }

    private func onBeat() {
        guard isRunning else { return }

        let beat    = currentBeat
        let isFirst = currentBeat == 1

        // Verifica mute em scheduling time no timingQueue (zero latência extra).
        // posInPattern é 0-indexed dentro do beat; mutePattern repete a cada beat.
        let patternSize = mutePattern.count
        let posInPattern = (beat - 1) % patternSize
        let shouldPlay = mutePattern[posInPattern]

        if shouldPlay {
            let buffer = isFirst ? tick1Buffer : tick2Buffer
            let player = isFirst ? tick1Player : tick2Player

            if let buffer = buffer {
                // Agendamento sample-accurate: programa o buffer para tocar exatamente
                // no instante atual convertido para o clock de hardware da AVAudioEngine.
                // Look-ahead de 5 ms garante que o pipeline de renderização não sofra
                // underrun mesmo com o I/O buffer de 5 ms configurado acima.
                let lookAheadNs: UInt64 = 5_000_000
                let playHostTime = mach_absolute_time() + nsToHostTime(lookAheadNs)
                let audioTime = AVAudioTime(hostTime: playHostTime)

                player.scheduleBuffer(buffer, at: audioTime, options: .interrupts)
                if !player.isPlaying { player.play() }
            }
        }

        // Evento de batida: enviado de forma assíncrona para não bloquear o timing.
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.eventSink?(["type": "beat", "position": beat, "isFirstBeat": isFirst])
            if beat >= self.numerator {
                self.eventSink?(["type": "measure"])
            }
        }

        currentBeat = currentBeat >= numerator ? 1 : currentBeat + 1
    }

    // ─── Audio interruption ───────────────────────────────────────────────────

    private func registerInterruptionObserver() {
        interruptionObserver = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance(),
            queue: nil
        ) { [weak self] notification in
            self?.handleAudioInterruption(notification)
        }
    }

    private func handleAudioInterruption(_ notification: Notification) {
        guard let typeValue = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else { return }

        switch type {
        case .began:
            pause()
        case .ended:
            let optionsValue = notification.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
            let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
            if options.contains(.shouldResume) {
                try? AVAudioSession.sharedInstance().setActive(true)
                resume()
            }
        @unknown default:
            break
        }
    }

    // ─── Cleanup ─────────────────────────────────────────────────────────────

    func dispose() {
        stop()
        if let observer = interruptionObserver {
            NotificationCenter.default.removeObserver(observer)
            interruptionObserver = nil
        }
        tick1Player.stop()
        tick2Player.stop()
        audioEngine.stop()
    }
}
