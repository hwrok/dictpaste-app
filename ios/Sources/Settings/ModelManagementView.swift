import SwiftUI

struct ModelManagementView: View {
    @ObservedObject private var modelManager = ModelManager.shared

    var body: some View {
        List {
            Section {
                ForEach(WhisperModel.available) { model in
                    ModelRow(model: model, modelManager: modelManager)
                }
            } footer: {
                Text(String(localized: "models.footer"))
            }

            if !modelManager.orphanedModels.isEmpty {
                Section {
                    ForEach(modelManager.orphanedModels) { orphan in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(orphan.id)
                                    .font(.subheadline)
                                if let size = orphan.diskSize {
                                    Text(String(localized: "models.size.using \(size)"))
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Button {
                                modelManager.deleteModel(orphan.id)
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundStyle(.red)
                            }
                            .buttonStyle(.borderless)
                        }
                    }
                } header: {
                    Text(String(localized: "models.orphaned.header"))
                } footer: {
                    Text(String(localized: "models.orphaned.footer"))
                }
            }
        }
        .navigationTitle(String(localized: "models.title"))
    }
}

struct ModelRow: View {
    let model: WhisperModel
    @ObservedObject var modelManager: ModelManager

    private var isInstalled: Bool { modelManager.isInstalled(model.id) }
    private var isDownloading: Bool { modelManager.activeDownloads.contains(model.id) }
    private var isActive: Bool { modelManager.activeModel == model.id }
    private var canDelete: Bool { isInstalled && !isActive && !model.bundled }

    var body: some View {
        HStack(spacing: 12) {
            Group {
                if isInstalled {
                    Image(systemName: isActive ? "circle.inset.filled" : "circle")
                        .foregroundStyle(isActive ? .blue : .secondary)
                } else {
                    Color.clear
                }
            }
            .font(.body)
            .frame(width: 22)

            VStack(alignment: .leading, spacing: 4) {
                Text(model.displayName)
                    .font(.headline)

                Text(model.localizedDescription)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if let diskSize = modelManager.modelDiskSize(model.id) {
                    Text(String(localized: "models.size.using \(diskSize)"))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                } else {
                    Text(String(localized: "models.size.download \(model.estimatedSize)"))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                if let warning = model.localizedMemoryWarning {
                    Text(warning)
                        .font(.caption2)
                        .foregroundStyle(.orange)
                }

                if isDownloading, let progress = modelManager.downloadProgress[model.id] {
                    ProgressView(value: progress)
                        .padding(.top, 4)
                }
            }

            Spacer()

            Group {
                if isDownloading {
                    Button {
                        modelManager.cancelDownload(model.id)
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.borderless)
                } else if !isInstalled {
                    Button {
                        Task { try? await modelManager.downloadModel(model.id) }
                    } label: {
                        Image(systemName: "arrow.down.circle")
                    }
                    .buttonStyle(.borderless)
                } else if canDelete {
                    Button {
                        modelManager.deleteModel(model.id)
                    } label: {
                        Image(systemName: "trash")
                            .foregroundStyle(.red)
                    }
                    .buttonStyle(.borderless)
                } else {
                    Color.clear
                }
            }
            .font(.body)
            .frame(width: 30)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .onTapGesture {
            if isInstalled && !isActive {
                modelManager.setActive(model.id)
            }
        }
    }
}
