import SwiftUI
import UIKit

struct ChessAnalysisView: View {
    @State private var pgn: String = ChessPgnAnalyzer.samplePGN()
    @State private var game: ChessPgnGame = ChessPgnAnalyzer.parse(ChessPgnAnalyzer.samplePGN())
    @State private var copied: Bool = false
    @State private var showMoveList: Bool = true

    private let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                introCard
                inputCard
                if !game.moves.isEmpty {
                    gameHeader
                    copySummaryButton
                    insightsGrid
                    moveListToggle
                    if showMoveList { moveList }
                } else {
                    emptyCard
                }
            }
            .padding()
        }
    }

    private var introCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Free Flash PGN Scan", systemImage: "bolt.horizontal.circle.fill")
                .font(.headline)
                .foregroundColor(.purple)
            Text("Paste any PGN and get an instant local pattern read: king safety, center, development, tactics, and spark. No engine, no account, no paid board editor. You only paste or copy the PGN.")
                .font(.caption)
                .foregroundColor(.secondary)
            HStack(spacing: 10) {
                Label("Pattern scan", systemImage: "eye.fill")
                Label("PGN only", systemImage: "doc.on.doc")
                Label("Offline", systemImage: "wifi.slash")
            }
            .font(.caption2.weight(.semibold))
            .foregroundColor(.blue)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            LinearGradient(
                colors: [Color.purple.opacity(0.18), Color.blue.opacity(0.08)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
    }

    private var inputCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("PGN")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.secondary)
                Spacer()
                Button(action: { pgn = ChessPgnAnalyzer.samplePGN(); analyze() }) {
                    Label("Sample", systemImage: "sparkles")
                        .font(.caption2.weight(.bold))
                }
                Button(action: { pastePGN() }) {
                    Label("Paste", systemImage: "arrow.down.doc")
                        .font(.caption2.weight(.bold))
                }
                Button(action: { copyPGN() }) {
                    Label(copied ? "Copied" : "Copy PGN", systemImage: copied ? "checkmark.circle.fill" : "doc.on.doc")
                        .font(.caption2.weight(.bold))
                }
            }

            TextEditor(text: $pgn)
                .frame(minHeight: 130)
                .font(.caption.monospaced())
                .padding(8)
                .background(Color(.tertiarySystemBackground))
                .cornerRadius(12)

            Button(action: { analyze() }) {
                Label("Analyze PGN", systemImage: "waveform.path.ecg")
                    .font(.subheadline.weight(.bold))
                    .frame(maxWidth: .infinity, minHeight: 42)
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private var gameHeader: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(game.eventName)
                .font(.headline)
            Text("\(game.whiteName) vs \(game.blackName) · \(game.result)")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Text("\(game.moves.count) half-moves · \(game.openingLine)")
                .font(.caption.monospaced())
                .foregroundColor(.accentColor)
                .lineLimit(3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var copySummaryButton: some View {
        Button(action: { copySummary() }) {
            HStack {
                Label(copied ? "Scan Copied" : "Copy Flash Scan", systemImage: copied ? "checkmark.circle.fill" : "doc.on.doc.fill")
                    .font(.caption.weight(.bold))
                Spacer()
                Text("free · offline")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 40)
            .padding(.horizontal, 12)
            .background(Color.purple.opacity(0.10))
            .foregroundColor(copied ? .green : .purple)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }

    private var insightsGrid: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(ChessPgnAnalyzer.insights(for: game)) { insight in
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .top) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 11)
                                .fill(color(for: insight.tone).opacity(0.20))
                                .frame(width: 38, height: 38)
                            Image(systemName: insight.symbol)
                                .font(.title3)
                                .foregroundColor(color(for: insight.tone))
                        }
                        Spacer()
                        Text(insight.value)
                            .font(.caption.weight(.bold))
                            .foregroundColor(color(for: insight.tone))
                    }
                    Text(insight.title)
                        .font(.subheadline.weight(.bold))
                    Text(insight.detail)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(15)
            }
        }
    }

    private var moveListToggle: some View {
        Button(action: { showMoveList.toggle() }) {
            HStack {
                Label("Move-by-Move Flash Tags", systemImage: "list.bullet.rectangle")
                    .font(.subheadline.weight(.bold))
                Spacer()
                Image(systemName: showMoveList ? "chevron.up" : "chevron.down")
                    .font(.caption.weight(.bold))
            }
            .foregroundColor(.primary)
        }
    }

    private var moveList: some View {
        LazyVStack(spacing: 8) {
            ForEach(game.moves) { move in
                HStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 9)
                            .fill(color(for: move.tone).opacity(0.18))
                            .frame(width: 32, height: 32)
                        Image(systemName: move.symbol)
                            .font(.caption.weight(.bold))
                            .foregroundColor(color(for: move.tone))
                    }
                    Text(move.display)
                        .font(.caption.monospaced().weight(.semibold))
                        .frame(width: 58, alignment: .leading)
                    Text(move.note)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Spacer(minLength: 0)
                    Text(move.color)
                        .font(.caption2.weight(.bold))
                        .foregroundColor(move.color == "White" ? .blue : .purple)
                }
                .padding(10)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
            }
        }
    }

    private var emptyCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("No moves found", systemImage: "exclamationmark.triangle.fill")
                .font(.subheadline.weight(.bold))
                .foregroundColor(.orange)
            Text("Paste a PGN with moves such as 1. e4 e5 2. Nf3 Nc6, then tap Analyze PGN.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.orange.opacity(0.10))
        .cornerRadius(15)
    }

    private func analyze() {
        game = ChessPgnAnalyzer.parse(pgn)
        copied = false
    }

    private func pastePGN() {
        if let pasted = UIPasteboard.general.string, !pasted.isEmpty {
            pgn = pasted
            analyze()
        }
    }

    private func copyPGN() {
        UIPasteboard.general.string = pgn
        copied = true
    }

    private func copySummary() {
        let lines = ChessPgnAnalyzer.insights(for: game).map { "\($0.title): \($0.value) — \($0.detail)" }
        let summary = """
        \(game.eventName)
        \(game.whiteName) vs \(game.blackName) · \(game.result)
        \(game.openingLine)

        \(lines.joined(separator: "\n"))

        PGN:
        \(pgn)
        """
        UIPasteboard.general.string = summary
        copied = true
    }

    private func color(for tone: String) -> Color {
        switch tone {
        case "orange": return .orange
        case "blue": return .blue
        case "green": return .green
        case "purple": return .purple
        case "red": return .red
        case "teal": return .teal
        default: return .gray
        }
    }
}
