import SwiftUI
import CatalogInterface

struct CatalogCard: View {
    let course: CourseSummary
    let fraction: Double?

    var body: some View {
        VStack(spacing: 15) {
            HStack(spacing: 12) {
                Image(systemName: "book").font(.title3).foregroundStyle(.purple)
                    .frame(width: 42, height: 42).background(.purple.opacity(0.1), in: .rect(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 4) {
                    Text(course.title).font(.headline)
                    Text("^[\(course.lessonsCount) lesson](inflect: true) · \(course.category.rawValue)")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                if let fraction {
                    Text(fraction, format: .percent.precision(.fractionLength(0)))
                        .font(.subheadline.bold()).foregroundStyle(.blue)
                }
            }
            if let fraction {
                ProgressView(value: fraction).tint(.blue)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 18))
        .overlay { RoundedRectangle(cornerRadius: 18).strokeBorder(Color(.separator).opacity(0.45)) }
    }
}
