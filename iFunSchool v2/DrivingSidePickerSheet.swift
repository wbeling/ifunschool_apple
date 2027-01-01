import SwiftUI

struct DrivingSidePickerSheet: View {
    let game: GameItem
    let onStart: (DrivingHandedness) -> Void
    let onCancel: () -> Void

    @State private var chosen: DrivingHandedness

    init(
        game: GameItem,
        onStart: @escaping (DrivingHandedness) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.game = game
        self.onStart = onStart
        self.onCancel = onCancel
        _chosen = State(initialValue: DrivingHandedness.selected)
    }

    var body: some View {
        VStack(spacing: 18) {
            // Header
            VStack(spacing: 6) {
                HStack {
                    Spacer()
                    Button(action: onCancel) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(LocalizedStringKey("common_cancel"))
                }

                Image(systemName: "car.2.fill")
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundColor(.teal)

                Text(LocalizedStringKey("driving_side_picker_title"))
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)

                Text(game.level.title)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.secondary)
            }

            // Side Cards
            VStack(spacing: 12) {
                ForEach(DrivingHandedness.allCases) { side in
                    sideCard(for: side)
                }
            }

            Spacer(minLength: 4)

            // Primary Start CTA
            Button(action: {
                DrivingHandedness.selected = chosen
                onStart(chosen)
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "play.fill")
                    Text(LocalizedStringKey("driving_side_picker_start"))
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.teal)
                )
            }
            .buttonStyle(FunActionButtonStyle(cornerRadius: 14, scaleOnFocus: true))
            .accessibilityIdentifier("btn_start_driving_side")
        }
        .padding(22)
        .background(FunColors.bgColor.ignoresSafeArea())
    }

    private func sideCard(for side: DrivingHandedness) -> some View {
        let isSelected = (chosen == side)

        return Button(action: {
            withAnimation(.easeInOut(duration: 0.15)) {
                chosen = side
            }
        }) {
            HStack(spacing: 14) {
                laneBadge(for: side)

                VStack(alignment: .leading, spacing: 3) {
                    Text(side.flagBadges)
                        .font(.subheadline)
                    Text(side.title)
                        .font(.body.weight(.semibold))
                        .foregroundColor(.primary)
                    Text(side.subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 0)

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundColor(isSelected ? .teal : .secondary.opacity(0.5))
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? Color.teal.opacity(0.12) : FunColors.bgColor2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isSelected ? Color.teal : Color.gray.opacity(0.25), lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(FunActionButtonStyle(cornerRadius: 14, scaleOnFocus: true))
    }

    private func laneBadge(for side: DrivingHandedness) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(red: 0.28, green: 0.31, blue: 0.35))
                .frame(width: 48, height: 54)
            HStack(spacing: 7) {
                Image(systemName: side == .leftHand ? "arrow.up" : "arrow.down")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(side == .leftHand ? .teal : .white.opacity(0.55))
                Rectangle()
                    .fill(Color.white.opacity(0.7))
                    .frame(width: 1.5, height: 34)
                Image(systemName: side == .rightHand ? "arrow.up" : "arrow.down")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(side == .rightHand ? .teal : .white.opacity(0.55))
            }
        }
    }
}

#Preview("Driving Side Picker") {
    DrivingSidePickerSheet(
        game: GameItem(
            id: "preview_traffic",
            gameType: .trafficPriority,
            level: .medium,
            requiredGoldStars: 0,
            requiredSilverStars: 0
        ),
        onStart: { _ in },
        onCancel: { }
    )
}
