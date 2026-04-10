import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var settings = SettingsService.shared

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        ModelManagementView()
                    } label: {
                        Label(String(localized: "settings.models"), systemImage: "cpu")
                    }
                }

                Section {
                    Toggle(isOn: $settings.allowBackgroundRecording) {
                        Label(String(localized: "settings.background-recording"), systemImage: "record.circle")
                    }
                } footer: {
                    Text(String(localized: "settings.background-recording.footer"))
                }

                Section {
                    NavigationLink {
                        TipJarView()
                    } label: {
                        Label(String(localized: "tips.header"), systemImage: "heart")
                    }
                }

                Section {
                    NavigationLink {
                        AboutView()
                    } label: {
                        Label(String(localized: "settings.about"), systemImage: "info.circle")
                    }
                }
            }
            .navigationTitle(String(localized: "settings.title"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(String(localized: "common.done")) { dismiss() }
                }
            }
        }
    }
}
