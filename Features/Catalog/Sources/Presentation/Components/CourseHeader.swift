import SwiftUI
import CatalogInterface

struct CourseHeader: View {
    let course: CourseDetails

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            AsyncImage(url: course.coverURL) { phase in
                if let image = phase.image {
                    image.resizable().scaledToFit()
                } else {
                    Color.clear
                        .aspectRatio(16 / 9, contentMode: .fit)
                        .background { bookCover }
                }
            }
            .frame(maxWidth: .infinity)
            .clipShape(.rect(cornerRadius: 18))
            .accessibilityHidden(true)
            .padding(.bottom, 10)
            Text(course.category.rawValue)
                .textCase(.uppercase)
                .font(.caption.weight(.medium))
                .foregroundStyle(.blue)
            Text(course.title).font(.title.bold())
            HStack(spacing: 8) {
                Text("^[\(course.lessonsCount) lesson](inflect: true)")
                Text("·")
                Text(course.totalDuration, format: .units(allowed: [.hours, .minutes], width: .narrow))
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
    }

    private var bookCover: some View {
        LinearGradient(
            colors: [Color(red: 0.06, green: 0.15, blue: 0.28), Color(red: 0.13, green: 0.28, blue: 0.51)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay(alignment: .trailing) {
            ZStack {
                ForEach([154, 184, 214], id: \.self) { size in
                    Circle().stroke(.white.opacity(0.14)).frame(width: CGFloat(size), height: CGFloat(size))
                }
            }
            .offset(x: 48, y: -20)
        }
        .overlay {
            Image(systemName: "book")
                .font(.system(size: 26, weight: .medium))
                .foregroundStyle(Color(red: 0.8, green: 0.88, blue: 1))
                .frame(width: 62, height: 62)
                .background(Color(red: 0.12, green: 0.26, blue: 0.48), in: .rect(cornerRadius: 18))
        }
    }
}
