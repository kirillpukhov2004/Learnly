import SwiftUI

enum LessonQuality: CaseIterable {
    case automatic, p360, p720, p1080

    var title: LocalizedStringKey {
        switch self {
        case .automatic: "Auto"
        case .p360: "360p"
        case .p720: "720p"
        case .p1080: "1080p"
        }
    }

    // HLS chooses the rendition. These are approximate bandwidth limits in bits/s.
    var peakBitRate: Double {
        switch self {
        case .automatic: 0
        case .p360: 1_000_000
        case .p720: 3_500_000
        case .p1080: 8_000_000
        }
    }
}
