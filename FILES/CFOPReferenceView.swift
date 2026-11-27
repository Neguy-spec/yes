import SwiftUI
import UIKit

/// Pocket CFOP cheat sheet with copyable algorithms and deep links into the 3D lesson player.
struct CFOPReferenceView: View {
    private struct Entry: Identifiable {
        let id = UUID()
        let title: String
        let notation: String
        let note: String
        let lessonID: String
    }

    private struct SectionData: Identifiable {
        let id = UUID()
        let title: String
        let icon: String
        let entries: [Entry]
    }

    private let sections: [SectionData] = [
        SectionData(title: "1 · Cross", icon: "circlebadge.fill", entries: [
            Entry(title: "Flipped cross edge", notation: "F R' D' R F2",
                  note: "Hold the bad edge at front.", lessonID: "cfop-cross-flip")
        ]),
        SectionData(title: "2 · F2L", icon: "square.grid.2x2.fill", entries: [
            Entry(title: "Basic right insert", notation: "U R U' R'",
                  note: "Opposite colors on top.", lessonID: "cfop-f2l-basic-right"),
            Entry(title: "Back-right, no rotation", notation: "U' R' U R",
                  note: "Fill back slots first for lookahead.", lessonID: "cfop-f2l-back-insert"),
            Entry(title: "Keyhole edge insert", notation: "D' R U' R' D",
                  note: "Leave one corner open; skip F2L memorization.", lessonID: "alt-keyhole-edge")
        ]),
        SectionData(title: "3 · OLL", icon: "sun.max.fill", entries: [
            Entry(title: "EO line", notation: "F R U R' U' F'",
                  note: "Yellow bar horizontal.", lessonID: "oll-eo-line"),
            Entry(title: "Sune", notation: "R U R' U R U2 R'",
                  note: "One oriented corner at front-left.", lessonID: "oll-sune"),
            Entry(title: "Anti-Sune", notation: "R U2 R' U' R U' R'",
                  note: "One oriented corner at back-right.", lessonID: "oll-antisune"),
            Entry(title: "Pi", notation: "R U2 R2 U' R2 U' R2 U2 R",
                  note: "Headlights on left.", lessonID: "oll-pi")
        ]),
        SectionData(title: "4 · PLL", icon: "arrow.triangle.2.circlepath", entries: [
            Entry(title: "T-Perm", notation: "R U R' U' R' F R2 U' R' U' R U R' F'",
                  note: "Adjacent corner swap.", lessonID: "pll-t-perm"),
            Entry(title: "Y-Perm", notation: "F R U' R' U' R U R' F' R U R' U' R' F R F'",
                  note: "Diagonal corner swap.", lessonID: "pll-y-perm"),
            Entry(title: "Ua-Perm", notation: "R U' R U R U R U' R' U' R2",
                  note: "3-edge counter-clockwise, 2-gen.", lessonID: "pll-ua-perm"),
            Entry(title: "H-Perm", notation: "M2 U M2 U2 M2 U M2",
                  note: "Opposite edge swap with M slices.", lessonID: "pll-h-perm"),
            Entry(title: "Z-Perm", notation: "M' U M2 U M2 U M' U2 M2",
                  note: "Adjacent edge swap pairs.", lessonID: "pll-z-perm")
        ])
    ]

    var body: some View {
        NavigationView {
            List {
                Section {
                    Text("Cross → F2L → OLL → PLL. Tap any algorithm to copy it, or open the animated 3D breakdown.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                ForEach(sections) { section in
                    Section(header: Label(section.title, systemImage: section.icon)) {
                        ForEach(section.entries) { entry in
                            entryRow(entry)
                        }
                    }
                }
            }
            .navigationTitle("CFOP Cheat Sheet")
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationViewStyle(.stack)
    }

    private func entryRow(_ entry: Entry) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(entry.title)
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Button(action: { UIPasteboard.general.string = entry.notation }) {
                    Image(systemName: "doc.on.doc")
                        .font(.subheadline)
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("Copy \(entry.notation)")
            }

            Text(entry.notation)
                .font(.caption.monospaced().weight(.medium))
                .foregroundColor(.accentColor)
                .textSelection(.enabled)

            Text(entry.note)
                .font(.caption2)
                .foregroundColor(.secondary)

            if let lesson = Self.lesson(withID: entry.lessonID) {
                NavigationLink("Watch in 3D", destination: LessonDetailView(lesson: lesson))
                    .font(.caption.weight(.semibold))
            }
        }
        .padding(.vertical, 4)
    }

    private static func lesson(withID id: String) -> CubeLesson? {
        CubeCurriculum.allLessons.first { $0.id == id }
    }
}
