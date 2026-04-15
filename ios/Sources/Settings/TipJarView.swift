import StoreKit
import SwiftUI

struct TipJarView: View {
    @State private var products: [Product] = []
    @State private var loaded = false
    @State private var thankYou = false
    @State private var purchasingId: String?

    private static let productIds = [
        "com.hwrok.dictpaste.tip.small",
        "com.hwrok.dictpaste.tip.medium",
        "com.hwrok.dictpaste.tip.large",
    ]

    private static let labels: [String: String.LocalizationValue] = [
        "com.hwrok.dictpaste.tip.small": "tips.small",
        "com.hwrok.dictpaste.tip.medium": "tips.medium",
        "com.hwrok.dictpaste.tip.large": "tips.large",
    ]

    var body: some View {
        List {
            if !loaded {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
            } else if products.isEmpty {
                ContentUnavailableView(
                    String(localized: "tips.unavailable"),
                    systemImage: "heart.slash",
                    description: Text(String(localized: "tips.unavailable.description"))
                )
            } else {
                Section {
                    ForEach(products.sorted { $0.price < $1.price }) { product in
                        Button {
                            Task { await purchase(product) }
                        } label: {
                            HStack {
                                Text(String(localized: Self.labels[product.id] ?? "tips.small"))
                                Spacer()
                                if purchasingId == product.id {
                                    ProgressView()
                                        .controlSize(.small)
                                } else {
                                    Text(product.displayPrice)
                                }
                            }
                        }
                        .disabled(purchasingId != nil)
                    }
                } footer: {
                    Text(String(localized: thankYou ? "tips.thanks" : "tips.footer"))
                }
            }
        }
        .navigationTitle(String(localized: "tips.header"))
        .task { await loadProducts() }
    }

    private func loadProducts() async {
        guard products.isEmpty else {
            return
        }
        do {
            products = try await Product.products(for: Self.productIds)
        } catch {
            // no products available
        }
        loaded = true
    }

    private func purchase(_ product: Product) async {
        purchasingId = product.id
        defer { purchasingId = nil }

        do {
            let result = try await product.purchase()
            if case .success(let verification) = result {
                if case .verified(let transaction) = verification {
                    await transaction.finish()
                }
                thankYou = true
            }
        } catch {
            // purchase cancelled or failed
        }
    }
}
