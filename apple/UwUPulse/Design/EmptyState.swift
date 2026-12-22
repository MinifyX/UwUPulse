import SwiftUI

/// A symbol with a line that says what to do, for empty lists.
struct EmptyState: View {
    let title: LocalizedStringKey
    let message: LocalizedStringKey
    let symbol: String
    var action: (LocalizedStringKey, String, () -> Void)?

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 34, weight: .semibold))
                .foregroundStyle(Palette.pinkInk)
                .frame(width: 76, height: 76)
                .background(Palette.pinkTint, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .accessibilityHidden(true)
            Text(title)
                .font(UwUFont.style(.title3, weight: .bold))
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
            Text(message)
                .font(UwUFont.style(.subheadline))
                .foregroundStyle(Palette.muted)
                .multilineTextAlignment(.center)
            if let action {
                Button(action: action.2) {
                    Label(action.0, systemImage: action.1)
                        .foregroundStyle(Palette.onAccent)
                }
                .font(UwUFont.style(.body, weight: .semibold))
                .primaryButton()
                .tint(Palette.pinkSolid)
                .controlSize(.large)
                .padding(.top, 4)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
    }
}
