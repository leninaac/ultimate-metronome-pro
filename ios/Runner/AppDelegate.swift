import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate {

    // ─── Engine nativa ───────────────────────────────────────────────────────

    lazy var metronomeEngine = MetronomeEngine()

    // ─── Flutter Engine (pre-warmed, registrado antes do Dart rodar) ─────────

    let flutterEngine = FlutterEngine(name: "main_engine")

    // ─── Nomes dos canais ────────────────────────────────────────────────────

    private let alarmChannelName     = "br.com.lenin.canuto.ultimateMetronomePro"
    private let metronomeChannel     = "br.com.lenincanuto.ultimateMetronomePro/metronome"
    private let metronomeBeatChannel = "br.com.lenincanuto.ultimateMetronomePro/metronome/beats"

    // ─── Lifecycle ───────────────────────────────────────────────────────────

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        // Inicia o engine e registra plugins ANTES do Dart executar
        flutterEngine.run()
        GeneratedPluginRegistrant.register(with: flutterEngine)
        registerChannels()

        requestNotificationPermission()
        UNUserNotificationCenter.current().delegate = self

        return true
    }

    override func applicationWillTerminate(_ application: UIApplication) {
        metronomeEngine.dispose()
    }

    // ─── Registro de canais ──────────────────────────────────────────────────

    private func registerChannels() {
        let messenger = flutterEngine.binaryMessenger
        registerAlarmChannel(messenger: messenger)
        registerMetronomeChannels(messenger: messenger)
    }

    // ─── Notificações ────────────────────────────────────────────────────────

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Erro ao solicitar permissão de notificação: \(error.localizedDescription)")
            }
        }
    }

    private func registerAlarmChannel(messenger: FlutterBinaryMessenger) {
        FlutterMethodChannel(name: alarmChannelName, binaryMessenger: messenger)
            .setMethodCallHandler { [weak self] call, result in
                guard call.method == "showNotification",
                      let args  = call.arguments as? [String: Any],
                      let title = args["title"] as? String,
                      let body  = args["body"]  as? String
                else {
                    result(FlutterMethodNotImplemented)
                    return
                }
                self?.showNativeIosNotification(title: title, body: body)
                result(nil)
            }
    }

    // ─── Canais do metrônomo ─────────────────────────────────────────────────

    private func registerMetronomeChannels(messenger: FlutterBinaryMessenger) {
        FlutterEventChannel(name: metronomeBeatChannel, binaryMessenger: messenger)
            .setStreamHandler(MetronomeBeatStreamHandler(engine: metronomeEngine))

        FlutterMethodChannel(name: metronomeChannel, binaryMessenger: messenger)
            .setMethodCallHandler { [weak self] call, result in
                self?.handleMetronomeCall(call: call, result: result)
            }
    }

    private func handleMetronomeCall(call: FlutterMethodCall, result: @escaping FlutterResult) {
        let args = call.arguments as? [String: Any]

        switch call.method {
        case "initialize":
            guard let tick1 = (args?["tick1"] as? FlutterStandardTypedData)?.data,
                  let tick2 = (args?["tick2"] as? FlutterStandardTypedData)?.data else {
                result(FlutterError(code: "ARGS", message: "tick1 ou tick2 ausente", details: nil))
                return
            }
            metronomeEngine.initialize(tick1Data: tick1, tick2Data: tick2)
            result(nil)

        case "start":
            let intervalMs  = args?["intervalMs"]  as? Int ?? 500
            let numerator   = args?["numerator"]   as? Int ?? 4
            let mutePattern = (args?["mutePattern"] as? [Bool]) ?? [true]
            metronomeEngine.start(intervalMs: intervalMs, numerator: numerator, mutePattern: mutePattern)
            result(nil)

        case "stop":
            metronomeEngine.stop()
            result(nil)

        case "pause":
            metronomeEngine.pause()
            result(nil)

        case "resume":
            metronomeEngine.resume()
            result(nil)

        case "updateBpm":
            let intervalMs = args?["intervalMs"] as? Int ?? 500
            metronomeEngine.updateBpm(intervalMs: intervalMs)
            result(nil)

        case "updateSounds":
            guard let tick1 = (args?["tick1"] as? FlutterStandardTypedData)?.data,
                  let tick2 = (args?["tick2"] as? FlutterStandardTypedData)?.data else {
                result(FlutterError(code: "ARGS", message: "tick1 ou tick2 ausente", details: nil))
                return
            }
            metronomeEngine.updateSounds(tick1Data: tick1, tick2Data: tick2)
            result(nil)

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    // ─── Notificação nativa iOS ───────────────────────────────────────────────

    func showNativeIosNotification(title: String, body: String) {
        let content       = UNMutableNotificationContent()
        content.title     = title
        content.body      = body
        content.sound     = .default
        let trigger       = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request       = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Erro ao agendar notificação: \(error.localizedDescription)")
            }
        }
    }
}

// ─── UNUserNotificationCenterDelegate ────────────────────────────────────────

extension AppDelegate {
    override func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.alert, .sound])
    }

    override func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        completionHandler()
    }
}

// ─── FlutterStreamHandler para o EventChannel ────────────────────────────────

class MetronomeBeatStreamHandler: NSObject, FlutterStreamHandler {
    private weak var engine: MetronomeEngine?

    init(engine: MetronomeEngine) {
        self.engine = engine
    }

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        engine?.eventSink = events
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        engine?.eventSink = nil
        return nil
    }
}
