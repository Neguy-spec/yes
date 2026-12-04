import SwiftUI

enum RahhStyle {
    static let accent = Color(red: 0.92, green: 0.38, blue: 0.16)
    static let ink = Color(red: 0.08, green: 0.09, blue: 0.11)
    static let mint = Color(red: 0.18, green: 0.62, blue: 0.52)
    static let paper = Color(red: 0.97, green: 0.96, blue: 0.92)
}

extension View {
    func rahhPanel() -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(.systemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color(.separator).opacity(0.55), lineWidth: 1)
            )
    }
}

