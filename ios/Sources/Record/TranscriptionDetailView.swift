import SwiftUI

struct TranscriptionDetailView: View {
    let text: String
    let onDelete: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    Text(text)
                        .font(.body)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                }

                Divider()

                TranscriptionActions(text: text) {
                    onDelete()
                    dismiss()
                }
                .padding(.horizontal)
                .padding(.vertical, 10)
            }
            .navigationTitle(String(localized: "transcription.detail.title"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
