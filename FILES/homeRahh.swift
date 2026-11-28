import SwiftUI

struct HomeView: View {
    private enum Tab: Hashable {
        case learn
        case practice
        case timer
        case reference
        case memorize
    }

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
        }
    }
}
