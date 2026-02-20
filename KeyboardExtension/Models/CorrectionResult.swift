import Foundation

struct CorrectionResult {
    let originalText: String
    let correctedText: String

    var hasCorrections: Bool {
        return originalText != correctedText
    }
}
