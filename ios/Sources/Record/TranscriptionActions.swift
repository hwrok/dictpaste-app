import SwiftUI
import UIKit

struct TranscriptionActions: View {
    let text: String
    let onDelete: () -> Void
    @State private var copiedFeedback = false

    var body: some View {
        HStack {
            Button(role: .destructive) {
                onDelete()
            } label: {
                Image(systemName: "trash")
            }
            .buttonStyle(.bordered)

            Spacer()

            HStack(spacing: 16) {
                Button {
                    UIPasteboard.general.string = text
                    copiedFeedback = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        copiedFeedback = false
                    }
                } label: {
                    Image(systemName: copiedFeedback ? "checkmark" : "doc.on.doc")
                        .frame(width: 20, height: 20)
                }
                .buttonStyle(.borderedProminent)

                ShareLink(item: text) {
                    Image(systemName: "square.and.arrow.up")
                }
                .buttonStyle(.bordered)
            }
        }
    }
}
