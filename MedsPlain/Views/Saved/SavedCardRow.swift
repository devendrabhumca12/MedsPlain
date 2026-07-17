import SwiftUI

struct SavedCardRow: View {
    let card: SavedMedicationCard
    let thumbnail: UIImage?

    var body: some View {
        HStack(spacing: 12) {
            if let thumbnail {
                Image(uiImage: thumbnail)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 48, height: 48)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .accessibilityHidden(true)
            } else {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color(.tertiarySystemFill))
                    .frame(width: 48, height: 48)
                    .overlay {
                        Image(systemName: "pills.fill")
                            .foregroundStyle(.secondary)
                    }
                    .accessibilityHidden(true)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(card.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(card.analysis.plainSummary)
                    .font(MPTypography.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                Text(DateFormatting.relativeString(for: card.updatedAt))
                    .font(MPTypography.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(card.name). \(card.analysis.plainSummary)")
    }
}
