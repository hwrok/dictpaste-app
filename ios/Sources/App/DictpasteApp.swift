import StoreKit
import SwiftUI

@main
struct DictpasteApp: App {
    private var transactionUpdates: Task<Void, Never>?

    init() {
        transactionUpdates = Task {
            for await verificationResult in Transaction.updates {
                if case .verified(let transaction) = verificationResult {
                    await transaction.finish()
                }
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            RecordView()
        }
    }
}
