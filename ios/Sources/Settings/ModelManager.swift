import Foundation
import WhisperKit

struct WhisperModel: Identifiable {
    let id: String
    let displayName: String
    let descriptionKey: String.LocalizationValue
    let estimatedSize: String
    let bundled: Bool
    let memoryWarningKey: String.LocalizationValue?

    var localizedDescription: String {
        String(localized: descriptionKey)
    }

    var localizedMemoryWarning: String? {
        guard let key = memoryWarningKey else {
            return nil
        }
        return String(localized: key)
    }

    static let available: [WhisperModel] = [
        WhisperModel(
            id: "openai_whisper-base",
            displayName: "Base",
            descriptionKey: "models.base.description",
            estimatedSize: "~150 MB",
            bundled: true,
            memoryWarningKey: nil
        ),
        WhisperModel(
            id: "openai_whisper-small",
            displayName: "Small",
            descriptionKey: "models.small.description",
            estimatedSize: "~500 MB",
            bundled: false,
            memoryWarningKey: nil
        ),
        WhisperModel(
            id: "openai_whisper-large-v3_turbo_954MB",
            displayName: "Large V3 Turbo (Quantized)",
            descriptionKey: "models.large-v3-turbo-quantized.description",
            estimatedSize: "~1 GB",
            bundled: false,
            memoryWarningKey: "models.memory-warning.4gb"
        ),
        WhisperModel(
            id: "openai_whisper-large-v3_turbo",
            displayName: "Large V3 Turbo",
            descriptionKey: "models.large-v3-turbo.description",
            estimatedSize: "~3.2 GB",
            bundled: false,
            memoryWarningKey: "models.memory-warning.8gb"
        ),
    ]

    static let knownIds: Set<String> = Set(available.map(\.id))
}

struct OrphanedModel: Identifiable {
    let id: String
    let diskSize: String?
}

@MainActor
class ModelManager: ObservableObject {
    static let shared = ModelManager()

    @Published var downloadProgress: [String: Double] = [:]
    @Published var installedModels: Set<String> = []
    @Published var activeDownloads: Set<String> = []
    @Published var activeModel: String?
    @Published var orphanedModels: [OrphanedModel] = []

    private let downloadBase: URL
    private let repoDir: URL
    private let activeModelKey = "dictpaste-active-model"
    private var downloadTasks: [String: Task<Void, Error>] = [:]

    private init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        downloadBase = appSupport.appendingPathComponent("models")
        repoDir = downloadBase
            .appendingPathComponent("models")
            .appendingPathComponent("argmaxinc")
            .appendingPathComponent("whisperkit-coreml")
        try? FileManager.default.createDirectory(at: downloadBase, withIntermediateDirectories: true)
        activeModel = UserDefaults.standard.string(forKey: activeModelKey)
        refreshInstalledModels()
    }

    func refreshInstalledModels() {
        guard let contents = try? FileManager.default.contentsOfDirectory(atPath: repoDir.fsPath) else {
            installedModels = []
            orphanedModels = []
            return
        }
        let allDirs = contents.filter { !$0.hasPrefix(".") }
        installedModels = Set(allDirs.filter { WhisperModel.knownIds.contains($0) })
        orphanedModels = allDirs
            .filter { !WhisperModel.knownIds.contains($0) }
            .map { OrphanedModel(id: $0, diskSize: modelDiskSize($0)) }

        // if active model was deleted or isn't installed, pick the best available
        if let active = activeModel, !isInstalled(active) {
            activeModel = nil
        }
        if activeModel == nil, !installedModels.isEmpty {
            activeModel = bestInstalledModel()
            UserDefaults.standard.set(activeModel, forKey: activeModelKey)
        }
    }

    func isInstalled(_ modelId: String) -> Bool {
        installedModels.contains(modelId)
    }

    func hasAnyModel() -> Bool {
        !installedModels.isEmpty
    }

    func modelPath(_ modelId: String) -> String {
        repoDir.appendingPathComponent(modelId).fsPath
    }

    func bestInstalledModel() -> String {
        for model in WhisperModel.available.reversed() {
            if isInstalled(model.id) {
                return model.id
            }
        }
        return "openai_whisper-base"
    }

    func setActive(_ modelId: String) {
        activeModel = modelId
        UserDefaults.standard.set(modelId, forKey: activeModelKey)
    }

    func downloadModel(_ modelId: String) async throws {
        activeDownloads.insert(modelId)
        downloadProgress[modelId] = 0.0

        let task = Task {
            defer {
                Task { @MainActor in
                    self.activeDownloads.remove(modelId)
                    self.downloadProgress.removeValue(forKey: modelId)
                    self.downloadTasks.removeValue(forKey: modelId)
                    self.refreshInstalledModels()
                }
            }

            _ = try await WhisperKit.download(
                variant: modelId,
                downloadBase: downloadBase,
                progressCallback: { @Sendable progress in
                    Task { @MainActor in
                        self.downloadProgress[modelId] = progress.fractionCompleted
                    }
                }
            )
        }

        downloadTasks[modelId] = task
        try await task.value
    }

    func cancelDownload(_ modelId: String) {
        downloadTasks[modelId]?.cancel()
        downloadTasks.removeValue(forKey: modelId)
        activeDownloads.remove(modelId)
        downloadProgress.removeValue(forKey: modelId)
        // clean up any partial download
        let partialPath = repoDir.appendingPathComponent(modelId)
        try? FileManager.default.removeItem(at: partialPath)
        refreshInstalledModels()
    }

    func deleteModel(_ modelId: String) {
        let path = repoDir.appendingPathComponent(modelId)
        try? FileManager.default.removeItem(at: path)
        refreshInstalledModels()
    }

    func modelDiskSize(_ modelId: String) -> String? {
        let path = repoDir.appendingPathComponent(modelId)
        guard let enumerator = FileManager.default.enumerator(at: path, includingPropertiesForKeys: [.fileSizeKey]) else {
            return nil
        }
        var total: Int64 = 0
        for case let fileURL as URL in enumerator {
            if let size = try? fileURL.resourceValues(forKeys: [.fileSizeKey]).fileSize {
                total += Int64(size)
            }
        }
        if total == 0 {
            return nil
        }
        return ByteCountFormatter.string(fromByteCount: total, countStyle: .file)
    }
}
