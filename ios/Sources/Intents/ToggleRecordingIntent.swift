import AppIntents

struct ToggleRecordingIntent: AppIntent {
    nonisolated(unsafe) static var title: LocalizedStringResource = "Toggle Recording"
    nonisolated(unsafe) static var description: IntentDescription = "Start or stop a dictpaste recording."
    nonisolated(unsafe) static var openAppWhenRun = true

    @MainActor
    func perform() async throws -> some IntentResult {
        NotificationCenter.default.post(name: .toggleRecording, object: nil)
        return .result()
    }
}

struct DictpasteShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ToggleRecordingIntent(),
            phrases: [
                "Record with \(.applicationName)",
                "Start \(.applicationName)",
                "Transcribe with \(.applicationName)",
            ],
            shortTitle: "Toggle Recording",
            systemImageName: "mic.fill"
        )
    }
}
