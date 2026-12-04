import SwiftUI

struct HomeView: View {
    private enum Tab: Hashable {
        case learn
        case practice
        case timer
        case reference
        case memorize
        case zb
        case songs
        case chess
        case workshop
    }

    @AppStorage("chessUnlocked") private var chessUnlocked: Bool = false
    @StateObject private var shake = ShakeUnlockMonitor()
    @State private var selection: Tab = .learn

    var body: some View {
        TabView(selection: $selection) {
            LearnView()
                .tabItem {
                    Label("Learn", systemImage: "book.fill")
                }
                .tag(Tab.learn)

            PracticeView()
                .tabItem {
                    Label("Practice", systemImage: "cube.fill")
                }
                .tag(Tab.practice)

            FingerTimerView()
                .tabItem {
                    Label("Hands", systemImage: "hand.point.up.left.fill")
                }
                .tag(Tab.timer)

            CFOPReferenceView()
                .tabItem {
                    Label("Reference", systemImage: "list.bullet.rectangle")
                }
                .tag(Tab.reference)

            DrillzView()
                .tabItem {
                    Label("Training", systemImage: "brain.head.profile")
                }
                .tag(Tab.memorize)

            ZBAcademyView()
                .tabItem {
                    Label("ZB Lab", systemImage: "bolt.horizontal.circle.fill")
                }
                .tag(Tab.zb)

            SpotifyView()
                .tabItem {
                    Label("Songs", systemImage: "music.note")
                }
                .tag(Tab.songs)

            RahhWorkshopView()
                .tabItem {
                    Label("Workshop", systemImage: "wrench.and.screwdriver.fill")
                }
                .tag(Tab.workshop)

            if chessUnlocked {
                ChessLabView()
                    .tabItem {
                        Label("Chess", systemImage: "sparkles")
                    }
                    .tag(Tab.chess)
            }
        }
        .tint(RahhStyle.accent)
        .onAppear {
            shake.start()
        }
        .onReceive(shake.$isUnlocked) { unlocked in
            if unlocked {
                chessUnlocked = true
                selection = .chess
            }
        }
        .overlay(alignment: .top) {
            if !chessUnlocked && shake.progress > 0 {
                VStack(spacing: 8) {
                    Label("Shake phone for 10 seconds", systemImage: "hand.raised.fingers.spread.fill")
                        .font(.caption.weight(.bold))
                        .foregroundColor(RahhStyle.ink)
                    Text("Keep shaking to unlock the chess easter egg")
                        .font(.caption2)
                        .foregroundColor(RahhStyle.inkSecondary)
                    ProgressView(value: shake.progress)
                        .tint(RahhStyle.accent)
                    Text(String(format: "%.1f / 10.0 seconds", shake.progress * 10))
                        .font(.caption2.monospacedDigit())
                        .foregroundColor(RahhStyle.inkSecondary)
                }
                .padding(14)
                .rahhCard()
                .padding()
            }
        }
        .overlay(alignment: .topTrailing) {
            if !chessUnlocked {
                Button(action: {
                    chessUnlocked = true
                    selection = .chess
                }) {
                    Image(systemName: "circle.dashed")
                        .font(.caption2)
                        .foregroundColor(.secondary.opacity(0.18))
                        .padding(12)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Secret chess unlock")
            }
        }
    }
}
