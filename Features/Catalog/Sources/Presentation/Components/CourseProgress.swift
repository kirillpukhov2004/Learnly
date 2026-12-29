import SwiftUI

struct CourseProgress: View {
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Ready to start")
                Spacer()
                Text(0.0, format: .percent).foregroundStyle(.blue)
            }
            .font(.subheadline.weight(.semibold))
            ProgressView(value: 0.0).tint(.blue)
        }
        .courseCard()
    }
}

private extension View {
    func courseCard() -> some View {
        padding(12)
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 13))
            .overlay {
                RoundedRectangle(cornerRadius: 13)
                    .strokeBorder(Color(.separator).opacity(0.45), lineWidth: 1)
            }
    }
}
