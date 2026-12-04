import SwiftUI

enum RahhStyle {
    static let accent = Color(red: 0.78, green: 0.34, blue: 0.19)
    static let accentSoft = Color(red: 0.93, green: 0.56, blue: 0.40)
    static let mint = Color(red: 0.24, green: 0.54, blue: 0.46)
    static let paper = Color(red: 0.96, green: 0.94, blue: 0.90)
    static let ink = Color(red: 0.14, green: 0.13, blue: 0.15)
    static let inkSecondary = Color(red: 0.44, green: 0.43, blue: 0.45)

    static var surface: Color { Color(uiColor: .systemBackground) }
    static var surfaceRaised: Color { Color(uiColor: .secondarySystemGroupedBackground) }
    static var hairline: Color { Color(uiColor: .separator).opacity(0.35) }
}

extension View {
    func rahhCard(cornerRadius: CGFloat = 14) -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(RahhStyle.surfaceRaised)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(RahhStyle.hairline, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.07), radius: 8, x: 0, y: 3)
    }

    func rahhPanel(cornerRadius: CGFloat = 12) -> some View {
        rahhCard(cornerRadius: cornerRadius)
    }
}
