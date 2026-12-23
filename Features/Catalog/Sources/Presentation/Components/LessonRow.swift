import SwiftUI
import CoreModels

struct LessonRow: View {
    let number: Int
    let lesson: ContinueWatching
    let started: Bool
    let upNext: Bool

    private var tint: Color { lesson.isCompleted ? .teal : .blue }

    var body: some View {
        HStack(spacing: 12) {
            Text(number, format: .number.precision(.integerLength(2...)))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(started ? tint : Color.secondary)
                .frame(width: 36, height: 36)
                .background(started ? tint.opacity(0.12) : Color(.systemGroupedBackground),
                            in: .rect(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 5) {
                Text(lesson.lessonTitle).font(.subheadline.weight(.semibold))
                HStack {
                    Text(Duration.seconds(lesson.durationSeconds),
                         format: .units(allowed: [.minutes], width: .abbreviated))
                    if !lesson.isCompleted && lesson.progress > 0 {
                        Text(lesson.progress, format: .percent.precision(.fractionLength(0)))
                            .foregroundStyle(.blue)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            if lesson.isCompleted {
                Text("Complete").font(.caption.weight(.medium)).foregroundStyle(.teal)
            } else if started && upNext {
                Text("Up next").font(.caption.weight(.medium)).foregroundStyle(.blue)
            } else if !started {
                Image(systemName: "chevron.forward").font(.caption.bold()).foregroundStyle(.secondary)
                    .padding(.trailing, 8).accessibilityHidden(true)
            }
        }
        .padding(12)
        .background {
            if !started { Color(.secondarySystemGroupedBackground).clipShape(.rect(cornerRadius: 13)) }
        }
        .overlay {
            if !started { RoundedRectangle(cornerRadius: 13).strokeBorder(Color(.separator).opacity(0.45)) }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
