import Foundation

extension URL {
    var fsPath: String {
        path(percentEncoded: false)
    }
}
