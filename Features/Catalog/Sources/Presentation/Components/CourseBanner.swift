import SwiftUI

struct CourseBanner: View {
    let eyebrow: String
    let title: String
    let subtitle: String
    let count: Int
    let completed: Int?
    let showArrow: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 7) {
                    Text(eyebrow).textCase(.uppercase).font(.caption).foregroundStyle(.white.opacity(0.8))
                    Text(title).font(.title.bold()).fixedSize(horizontal: false, vertical: true)
                    Text("^[\(count) lesson](inflect: true) · \(subtitle)")
                        .font(.subheadline).foregroundStyle(.white.opacity(0.8))
                }
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "book").font(.title).foregroundStyle(.white.opacity(0.8))
                        .frame(width: 70, height: 70)
                        .background(.blue.opacity(0.15), in: .rect(cornerRadius: 20))
                    if showArrow {
                        Image(systemName: "arrow.forward").frame(width: 36, height: 36)
                            .background(.blue.opacity(0.12), in: Circle())
                    }
                }
                .accessibilityHidden(true)
            }
            if let completed, count > 0 {
                let fraction = Double(completed) / Double(count)
                VStack(spacing: 8) {
                    HStack {
                        Text("\(completed) of \(count) lessons complete")
                        Spacer()
                        Text(fraction, format: .percent.precision(.fractionLength(0)))
                    }
                    .font(.subheadline.weight(.semibold))
                    ProgressView(value: fraction).tint(Color(red: 0.66, green: 0.8, blue: 1))
                }
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .background(
            LinearGradient(colors: [Color(red: 0.06, green: 0.15, blue: 0.28),
                                    Color(red: 0.13, green: 0.28, blue: 0.51)],
                           startPoint: .topLeading, endPoint: .bottomTrailing),
            in: .rect(cornerRadius: 22)
        )
    }
}
