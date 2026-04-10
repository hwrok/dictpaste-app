import SwiftUI
import UIKit

struct RecordView: View {
    @StateObject private var transcriber = TranscriptionService()
    @Environment(\.scenePhase) private var scenePhase
    @ObservedObject private var settings = SettingsService.shared
    @State private var showingSettings = false
    @State private var showingTranscriptionDetail = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Spacer()

                statusArea
                    .font(.title3)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 32)

                recordButton

                Spacer()

                lastTranscriptionArea
                    .frame(height: 120, alignment: .bottom)
                    .padding(.bottom, 8)
            }
            .padding(.horizontal)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showingTranscriptionDetail) {
                if let text = transcriber.lastTranscription {
                    TranscriptionDetailView(text: text) {
                        transcriber.clearTranscription()
                    }
                    .presentationDetents([.medium, .large])
                }
            }
            .onAppear {
                transcriber.loadModel()
            }
            .onReceive(NotificationCenter.default.publisher(for: .toggleRecording)) { _ in
                handleRecordTap()
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .background && transcriber.state == .recording && !settings.allowBackgroundRecording {
                    transcriber.stopAndTranscribe()
                }
                if newPhase == .active {
                    transcriber.transcribePendingIfNeeded()
                }
            }
        }
    }

    @ViewBuilder
    private var statusArea: some View {
        switch transcriber.state {
        case .idle:
            if transcriber.modelState == .none {
                Text(String(localized: "record.status.no-model"))
                    .foregroundStyle(.secondary)
            } else if transcriber.modelState == .downloading {
                HStack(spacing: 8) {
                    ProgressView()
                        .controlSize(.small)
                    Text(String(localized: "record.status.downloading-model"))
                }
                .foregroundStyle(.secondary)
            } else {
                Text(String(localized: "record.status.idle"))
                    .foregroundStyle(.secondary)
            }
        case .recording:
            HStack(spacing: 8) {
                Circle()
                    .fill(.red)
                    .frame(width: 10, height: 10)
                Text(String(localized: "record.status.recording"))
            }
            .foregroundStyle(.red)
        case .waitingForModel:
            HStack(spacing: 8) {
                ProgressView()
                    .controlSize(.small)
                Text(String(localized: "record.status.waiting-for-model"))
                Button {
                    transcriber.cancelTranscription()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        case .transcribing:
            HStack(spacing: 8) {
                ProgressView()
                    .controlSize(.small)
                Text(String(localized: "record.status.transcribing"))
                Button {
                    transcriber.cancelTranscription()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        case .error(let message):
            Text(message)
                .foregroundStyle(.red)
        }
    }

    private var recordButton: some View {
        Button {
            handleRecordTap()
        } label: {
            Circle()
                .fill(buttonColor)
                .frame(width: 80, height: 80)
                .overlay {
                    Image(systemName: transcriber.state == .recording ? "stop.fill" : "mic.fill")
                        .font(.title)
                        .foregroundStyle(.white)
                }
        }
        .disabled(!canRecord)
    }

    private var canRecord: Bool {
        switch transcriber.state {
        case .idle, .recording, .error:
            return transcriber.modelState != .downloading
        case .waitingForModel, .transcribing:
            return false
        }
    }

    private var buttonColor: Color {
        if !canRecord {
            return .gray
        }
        return transcriber.state == .recording ? .red : .blue
    }

    @ViewBuilder
    private var lastTranscriptionArea: some View {
        if let text = transcriber.lastTranscription {
            VStack(spacing: 8) {
                HStack(alignment: .top, spacing: 8) {
                    Text(text)
                        .font(.subheadline)
                        .lineLimit(3)
                        .truncationMode(.tail)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Image(systemName: "chevron.up")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.top, 2)
                }
                .padding(12)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))
                .onTapGesture {
                    showingTranscriptionDetail = true
                }

                TranscriptionActions(text: text) {
                    withAnimation {
                        transcriber.clearTranscription()
                    }
                }
            }
        }
    }

    private func handleRecordTap() {
        switch transcriber.state {
        case .idle, .error:
            transcriber.startRecording()
        case .recording:
            transcriber.stopAndTranscribe()
        default:
            break
        }
    }
}
