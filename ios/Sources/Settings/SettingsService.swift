import Foundation

@MainActor
class SettingsService: ObservableObject {
    static let shared = SettingsService()

    @Published var allowBackgroundRecording: Bool {
        didSet {
            UserDefaults.standard.set(allowBackgroundRecording, forKey: Keys.allowBackgroundRecording)
        }
    }

    private enum Keys {
        static let allowBackgroundRecording = "allow-background-recording"
    }

    private init() {
        allowBackgroundRecording = UserDefaults.standard.bool(forKey: Keys.allowBackgroundRecording)
    }
}
