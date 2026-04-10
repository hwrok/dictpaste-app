import AVFoundation
import Foundation
import UIKit
@preconcurrency import WhisperKit

enum TranscriptionState: Equatable {
    case idle
    case recording
    case transcribing
    case waitingForModel
    case error(String)
}

enum ModelState: Equatable {
    case none
    case downloading
    case loading
    case ready
    case error(String)
}

@MainActor
class TranscriptionService: ObservableObject {
    @Published var state: TranscriptionState = .idle
    @Published var modelState: ModelState = .none
    @Published var lastTranscription: String?

    private static let lastTranscriptionKey = "dictpaste-last-transcription"
    private static let transcribedFromKey = "dictpaste-transcribed-from"
    private var audioRecorder: AVAudioRecorder?
    private var transcriptionTask: Task<Void, Never>?
    private var modelLoadTask: Task<Void, Never>?
    private var whisperKit: WhisperKit?

    private static let recordingURL = FileManager.default.temporaryDirectory
        .appendingPathComponent("dictpaste-recording.wav")

    init() {
        lastTranscription = UserDefaults.standard.string(forKey: Self.lastTranscriptionKey)
    }

    func loadModel() {
        guard modelState != .ready && modelState != .loading && modelState != .downloading else {
            return
        }
        modelLoadTask = Task {
            do {
                let modelManager = ModelManager.shared
                if !modelManager.hasAnyModel() {
                    modelState = .downloading
                    try await modelManager.downloadModel("openai_whisper-base")
                }

                modelState = .loading
                let modelName = modelManager.activeModel ?? modelManager.bestInstalledModel()
                let modelFolder = modelManager.modelPath(modelName)

                let config = WhisperKitConfig(
                    model: modelName,
                    modelFolder: modelFolder,
                    download: false
                )
                whisperKit = try await WhisperKit(config)
                modelState = .ready
                modelLoadTask = nil

                if state == .waitingForModel {
                    state = .transcribing
                    transcriptionTask = Task {
                        await transcribe(url: Self.recordingURL)
                    }
                } else {
                    transcribePendingIfNeeded()
                }
            } catch {
                modelState = .error(String(localized: "error.model-load-failed \(error.localizedDescription)"))
                modelLoadTask = nil
            }
        }
    }

    func startRecording() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.record, mode: .default)
            try session.setActive(true)
        } catch {
            state = .error(String(localized: "error.audio-session-failed \(error.localizedDescription)"))
            return
        }

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatLinearPCM),
            AVSampleRateKey: 16000.0,
            AVNumberOfChannelsKey: 1,
            AVLinearPCMBitDepthKey: 16,
            AVLinearPCMIsFloatKey: false,
        ]

        do {
            audioRecorder = try AVAudioRecorder(url: Self.recordingURL, settings: settings)
            audioRecorder?.record()
            state = .recording
        } catch {
            deactivateAudioSession()
            state = .error(String(localized: "error.recording-failed \(error.localizedDescription)"))
        }
    }

    func stopAndTranscribe() {
        audioRecorder?.stop()
        audioRecorder = nil
        deactivateAudioSession()

        if modelState == .ready {
            state = .transcribing
            transcriptionTask = Task {
                await transcribe(url: Self.recordingURL)
            }
        } else {
            state = .waitingForModel
        }
    }

    func cancelTranscription() {
        transcriptionTask?.cancel()
        transcriptionTask = nil
        state = .idle
    }

    func transcribePendingIfNeeded() {
        guard state == .idle, modelState == .ready, hasPendingRecording() else {
            return
        }
        state = .transcribing
        transcriptionTask = Task {
            await transcribe(url: Self.recordingURL)
        }
    }

    private func hasPendingRecording() -> Bool {
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: Self.recordingURL.fsPath) else {
            return false
        }
        guard let attrs = try? fileManager.attributesOfItem(atPath: Self.recordingURL.fsPath) else {
            return false
        }
        guard let fileModified = attrs[.modificationDate] as? Date else {
            return false
        }

        let transcribedFrom = UserDefaults.standard.double(forKey: Self.transcribedFromKey)
        if transcribedFrom == 0 {
            return true
        }
        return fileModified.timeIntervalSince1970 > transcribedFrom
    }

    private func transcribe(url: URL) async {
        guard let kit = whisperKit else {
            state = .error(String(localized: "error.model-not-loaded"))
            return
        }

        do {
            let results = try await kit.transcribe(audioPath: url.fsPath)

            if Task.isCancelled {
                state = .idle
                return
            }

            if let text = results.first?.text.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty {
                let fileModified = try? FileManager.default.attributesOfItem(
                    atPath: url.fsPath
                )[.modificationDate] as? Date

                lastTranscription = text
                UserDefaults.standard.set(text, forKey: Self.lastTranscriptionKey)
                if let ts = fileModified {
                    UserDefaults.standard.set(ts.timeIntervalSince1970, forKey: Self.transcribedFromKey)
                }
                UIPasteboard.general.string = text
            } else {
                state = .error(String(localized: "error.no-speech"))
                return
            }

            state = .idle
        } catch {
            if Task.isCancelled {
                state = .idle
                return
            }
            state = .error(String(localized: "error.transcription-failed \(error.localizedDescription)"))
        }

        transcriptionTask = nil
    }

    func clearTranscription() {
        lastTranscription = nil
        UserDefaults.standard.removeObject(forKey: Self.lastTranscriptionKey)
        UserDefaults.standard.removeObject(forKey: Self.transcribedFromKey)
        try? FileManager.default.removeItem(at: Self.recordingURL)
    }

    func reloadModel() {
        whisperKit = nil
        modelState = .none
    }

    private func deactivateAudioSession() {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}
