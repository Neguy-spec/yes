import SwiftUI

enum ChessFamily: String, CaseIterable, Identifiable {
    case openGames
    case semiOpen
    case closedGames
    case indian
    case flank
    case blackAnswers

    var id: String { rawValue }

    var title: String {
        switch self {
        case .openGames: return "1.e4 e5"
        case .semiOpen: return "Semi-Open"
        case .closedGames: return "1.d4 d5"
        case .indian: return "Indian"
        case .flank: return "Flank"
        case .blackAnswers: return "Black Plans"
        }
    }

    var icon: String {
        switch self {
        case .openGames: return "crown"
        case .semiOpen: return "bolt.fill"
        case .closedGames: return "shield.fill"
        case .indian: return "square.grid.2x2.fill"
        case .flank: return "arrow.left.and.right"
        case .blackAnswers: return "figure.stand"
        }
    }

    var color: Color {
        switch self {
        case .openGames: return .blue
        case .semiOpen: return .orange
        case .closedGames: return RahhStyle.accent
        case .indian: return .teal
        case .flank: return .green
        case .blackAnswers: return .pink
        }
    }
}

struct ChessOpening: Identifiable, Hashable {
    let id: String
    let name: String
    let family: ChessFamily
    let moves: String
    let shape: String
    let whitePlan: String
    let blackPlan: String
    let followUps: [String]
    let trap: String
}

struct ChessRoadmapStep: Identifiable {
    let id: String
    let title: String
    let icon: String
    let color: Color
    let lines: [String]
}

struct ChessBotGuide: Identifiable {
    let id: String
    let name: String
    let role: String
    let settings: String
    let use: String
    let warning: String
    let color: Color
}

enum ChessLabData {
    static let coreOpenings: [ChessOpening] = [
        ChessOpening(
            id: "italian",
            name: "Italian Game",
            family: .openGames,
            moves: "1.e4 e5 2.Nf3 Nc6 3.Bc4",
            shape: "Quick development, pressure on f7, castling race.",
            whitePlan: "Castle, play d3 or d4, bring the queen to e2 or f3, then c3 and Re1.",
            blackPlan: "Develop Bc5, castle, hit back with ...Nf6 and ...d6 or ...d5.",
            followUps: ["Giuoco Pianissimo: 3...Bc5 4.c3 d6 5.d3 Nf6 6.O-O", "Two Knights: 3...Nf6 4.Ng5 d5 5.exd5 Na5", "If Black plays ...Bc5, watch the pawn on f7 and prepare d4."],
            trap: "Do not spend three moves chasing f7. Develop first."
        ),
        ChessOpening(
            id: "ruy-lopez",
            name: "Ruy Lopez",
            family: .openGames,
            moves: "1.e4 e5 2.Nf3 Nc6 3.Bb5",
            shape: "Long-term pressure on the e5 pawn and queenside space.",
            whitePlan: "a3, O-O, Re1, c3, d4; then h3 and Nbd2 to reroute.",
            blackPlan: "Berlin with ...Nf6 and ...Bc5, Morphy with ...a6 ...Be7, or Steinitz with ...d6.",
            followUps: ["Berlin: 3...Nf6 4.O-O Nxe4 5.d4 Nd6 6.Bxc6 dxc6", "Morphy: 3...a6 4.Ba4 Nf6 5.O-O Be7 6.Re1 b5", "After ...a6 Ba4, retreat calmly; do not trade needlessly."],
            trap: "The bishop on b5 is pressure, not an attack. Build the center."
        ),
        ChessOpening(
            id: "scotch",
            name: "Scotch Game",
            family: .openGames,
            moves: "1.e4 e5 2.Nf3 Nc6 3.d4",
            shape: "Immediate central tension and open lines.",
            whitePlan: "Take with Nxd4, develop Bc4 or Be3, castle, use c3 and f4.",
            blackPlan: "Recapture with ...exd4, develop ...Nf6 and ...Bc5, strike d4 with ...Qb6.",
            followUps: ["Scotch Four Knights: 3...exd4 4.Nxd4 Nf6 5.Nc3 Bb4", "If Black grabs a pawn with ...Nxd4, trap the knight with c3.", "Open center means piece activity beats pawn grabbing."],
            trap: "Do not play Nxd4 twice if Black can kick the knight with ...Bc5."
        ),
        ChessOpening(
            id: "petroff",
            name: "Petroff Defense",
            family: .openGames,
            moves: "1.e4 e5 2.Nf3 Nf6",
            shape: "Symmetrical counterattack on e4.",
            whitePlan: "Take on e5, develop with d4 and Bd3 or Be2, castle quickly.",
            blackPlan: "Take back on e4, trade a pair of knights, and equalize with ...d5.",
            followUps: ["Main line: 3.Nxe5 d6 4.Nf3 Nxe4 5.d4", "If White plays d3 instead, develop normally and fight for d4.", "Know the pawn on e4 tactic before entering this."],
            trap: "The lazy ...Nxe4 can lose time after d4 and Bd3."
        ),
        ChessOpening(
            id: "sicilian-najdorf",
            name: "Sicilian Najdorf",
            family: .semiOpen,
            moves: "1.e4 c5 2.Nf3 d6 3.d4 cxd4 4.Nxd4 a6",
            shape: "Asymmetric fight, black plays for ...e5 and queenside expansion.",
            whitePlan: "Be3, f3, Qd2, long castle, h4-h5; break with e5 or g4.",
            blackPlan: "...e6 or ...e5, ...Nbd7, ...b5, and pressure on c3.",
            followUps: ["English Attack: 5.Nc3 a6 6.Be3 e6 7.Qd2 b5 8.f3", "If White castles long, race pawns: ...b5 ...Nbd7 ...Rc8.", "If White plays Be2, develop ...e6 and ...Be7, do not overpush."],
            trap: "...a6 is not a threat. Do not panic with a4 unless you know the plan."
        ),
        ChessOpening(
            id: "sicilian-dragon",
            name: "Sicilian Dragon",
            family: .semiOpen,
            moves: "1.e4 c5 2.Nf3 d6 3.d4 cxd4 4.Nxd4 Nf6 5.Nc3 g6",
            shape: "Fianchetto king safety and mutual attacking races.",
            whitePlan: "Be3, f3, Qd2, O-O-O, h4-h5; target g6 and the d6 pawn.",
            blackPlan: "...Bg7, O-O, ...Rc8, ...Nxd4, and counterplay on c-file.",
            followUps: ["Yugoslav: 6.Be3 Bg7 7.f3 O-O 8.Qd2 Nc6 9.O-O-O", "Classical: 6.Be2 Bg7 7.O-O", "If White stops castling long, play the normal Dragon, not the attack."],
            trap: "Do not push ...h5 if White has not committed to h4."
        ),
        ChessOpening(
            id: "sicilian-sveshnikov",
            name: "Sicilian Sveshnikov",
            family: .semiOpen,
            moves: "1.e4 c5 2.Nf3 Nc6 3.d4 cxd4 4.Nxd4 Nf6 5.Nc3 e5",
            shape: "Black takes space but accepts a weak d5 square.",
            whitePlan: "Ndb5, Nd5, f4, and pressure the d6 pawn; castle kingside.",
            blackPlan: "...a6, ...Be7, ...O-O, fight for d5 with ...Nxd5 when right.",
            followUps: ["Main line: 6.Ndb5 d6 7.Bg5 a6 8.Na3 b5", "If White plays Nd5, know the ...Nxd5 tactic before grabbing e4.", "Your d6 pawn is weak; trade pieces carefully."],
            trap: "Do not allow Bg5xf6 then Nd5 to hit c7 and e7."
        ),
        ChessOpening(
            id: "french",
            name: "French Defense",
            family: .semiOpen,
            moves: "1.e4 e6 2.d4 d5",
            shape: "Solid pawn chain, black attacks the base with ...c5.",
            whitePlan: "Nc3, e5, c3, f4; support d4 and attack on the kingside.",
            blackPlan: "...c5, ...Nc6, ...Qb6, ...Bd7, and pressure d4.",
            followUps: ["Advance: 3.e5 c5 4.c3 Nc6 5.Nf3 Qb6", "Exchange: 3.Nc3 dxe4 4.Nxe4 Nd7", "After ...c5, decide whether to push d5 or keep the tension."],
            trap: "The light-squared bishop is bad; trade it with ...Bb4 or ...b6."
        ),
        ChessOpening(
            id: "caro-kann",
            name: "Caro-Kann Defense",
            family: .semiOpen,
            moves: "1.e4 c6 2.d4 d5",
            shape: "Solid structure with the c6 pawn supporting d5.",
            whitePlan: "Nc3, e5, Bf4 or Bg5, castle queen-side in some lines.",
            blackPlan: "...Bf5, ...e6, ...Nd7, and ...c5 to hit d4.",
            followUps: ["Classical: 3.Nc3 dxe4 4.Nxe4 Bf5 5.Ng3 Bg6", "Advance: 3.e5 Bf5 4.Nf3 e6 5.Be2 c5", "Develop the light bishop before ...e6. This is the whole point."],
            trap: "Do not trap your own bishop with ...e6 before ...Bf5."
        ),
        ChessOpening(
            id: "pirc",
            name: "Pirc Defense",
            family: .semiOpen,
            moves: "1.e4 d6 2.d4 Nf6 3.Nc3 g6",
            shape: "Hypermodern: let White build, then strike the center.",
            whitePlan: "Be3, Qd2, f3, O-O-O, h4; take space and break through.",
            blackPlan: "...Bg7, O-O, ...c6 or ...Nbd7, then ...e5 or ...d5.",
            followUps: ["Austrian Attack: 4.f4 Bg7 5.Nf3 O-O", "Classical: 4.Be3 Bg7 5.Qd2 O-O 6.O-O-O", "Do not strike e5 before finishing development."],
            trap: "If White plays f4 and h4, you need a concrete counter, not slow moves."
        ),
        ChessOpening(
            id: "alekhine",
            name: "Alekhine Defense",
            family: .semiOpen,
            moves: "1.e4 Nf6 2.e5 Nd5 3.d4 d6",
            shape: "Invite the pawn forward, then undermine it.",
            whitePlan: "Nf3, c4, Nc3, and support e5; watch the exposed knight.",
            blackPlan: "...dxe5, ...g6, ...Bg7, and hit e5 with ...Nc6.",
            followUps: ["Four Pawns: 3.c4 Nb6 4.f4", "If White overextends, ...c5 and ...Nc6 punish it.", "Know the chase pattern before playing this seriously."],
            trap: "Do not chase the knight forever; develop while it runs."
        ),
        ChessOpening(
            id: "scandinavian",
            name: "Scandinavian Defense",
            family: .semiOpen,
            moves: "1.e4 d5 2.exd5 Qxd5 3.Nc3 Qa5",
            shape: "Early queen sortie, simple development race.",
            whitePlan: "d4, Nf3, Bd2 or Be3, castle, and gain tempi on the queen.",
            blackPlan: "...Nf6, ...c6, ...Bf5, ...e6, and castle.",
            followUps: ["Modern: 2...Qxd5 3.Nc3 Qa5 4.d4 Nf6 5.Nf3 c6", "If White plays 3.Nc3 Qd8, you lost time but have a solid shape.", "Use c6 to support d5 and prepare ...Bf5."],
            trap: "Do not bring the queen out again after Nc3. Develop."
        ),
        ChessOpening(
            id: "kings-indian",
            name: "King's Indian Defense",
            family: .indian,
            moves: "1.d4 Nf6 2.c4 g6 3.Nc3 Bg7 4.e4 d6",
            shape: "Black lets White build a big center and attacks it later.",
            whitePlan: "Nf3, Be2, O-O, Be3, Qd2, and either f4 or h4.",
            blackPlan: "...O-O, ...Nbd7, ...e5 or ...c5, then ...f5 or ...h5.",
            followUps: ["Main line: 5.Nf3 O-O 6.Be2 e5 7.O-O Nc6", "If White plays the Classical with Be3, use ...e5 and ...Ng4.", "Against the Sämisch, target c4 with ...e5 and ...a6."],
            trap: "If White casts long and pushes h4, you need counterplay fast."
        ),
        ChessOpening(
            id: "nimzo-indian",
            name: "Nimzo-Indian Defense",
            family: .indian,
            moves: "1.d4 Nf6 2.c4 e6 3.Nc3 Bb4",
            shape: "Black pins the knight and fights for the center indirectly.",
            whitePlan: "e3, a3, Ne2, O-O; or play the sharp 4.e4 line.",
            blackPlan: "...O-O, ...b6, ...Bb7, ...c5, and pressure c4.",
            followUps: ["Rubenstein: 4.e3 O-O 5.Bd3 d5 6.Ne2", "If White trades on c6, double pawns but take the bishop pair.", "Prepare ...c5; that is the main central break."],
            trap: "Do not win the pinned knight at the cost of your structure."
        ),
        ChessOpening(
            id: "queens-indian",
            name: "Queen's Indian Defense",
            family: .indian,
            moves: "1.d4 Nf6 2.c4 e6 3.Nf3 b6",
            shape: "Fianchetto pressure on the long diagonal.",
            whitePlan: "g3, Bg2, O-O, Nc3, and fight for d5.",
            blackPlan: "...Bb7, ...Be7, O-O, ...d5 or ...c5.",
            followUps: ["Classical: 4.g3 Bb7 5.Bg2 Be7 6.O-O O-O", "If White plays Nc3, consider ...Bb4 and the Nimzo move order.", "Hit d5 at the right moment, not automatically."],
            trap: "The bishop on b7 is strong only if the long diagonal stays open."
        ),
        ChessOpening(
            id: "slav",
            name: "Slav Defense",
            family: .closedGames,
            moves: "1.d4 d5 2.c4 c6 3.Nf3 Nf6",
            shape: "Very solid queenside with ...dxc4 available.",
            whitePlan: "Nc3, e3, Bd3, O-O, and prepare e4.",
            blackPlan: "...dxc4, ...Bf5, ...e6, ...Nbd7, and ...c5 later.",
            followUps: ["Main line: 4.Nc3 dxc4 5.a4 Bf5 6.e3 e6", "If White plays e3 early, ...Bf5 is comfortable.", "Recapture on c4 only when you can hold it."],
            trap: "Do not grab c4 and then fail to defend it with ...b5 or ...Bf5."
        ),
        ChessOpening(
            id: "qgd",
            name: "Queen's Gambit Declined",
            family: .closedGames,
            moves: "1.d4 d5 2.c4 e6 3.Nc3 Nf6",
            shape: "Classical wall in the center, slow maneuvering.",
            whitePlan: "Bg5, e3, Nf3, Rc1, and prepare e4 or a queenside push.",
            blackPlan: "...Be7, O-O, ...Nbd7, ...c6, and break with ...e5 or ...c5.",
            followUps: ["Orthodox: 4.Bg5 Be7 5.e3 O-O 6.Nf3 Nbd7", "If White takes on d5, recapture with the e-pawn to keep the center.", "Your break is ...c5 or ...e5; choose based on piece placement."],
            trap: "Passive ...Nbd7 ...Re8 without a break gives White a free attack."
        ),
        ChessOpening(
            id: "grunfeld",
            name: "Grünfeld Defense",
            family: .indian,
            moves: "1.d4 Nf6 2.c4 g6 3.Nc3 d5",
            shape: "Hypermodern counterattack on the c4 and d4 pawns.",
            whitePlan: "Nf3, Bf4 or e3, cxd5, and build a broad center.",
            blackPlan: "...dxc4, ...Bg7, ...Nxd5, ...Nb4, and hit c4.",
            followUps: ["Exchange: 4.cxd5 Nxd5 5.e4 Nxc3 6.bxc3 Bg7", "If White keeps c4, ...Nxd5 and ...Nb4 pressures c2.", "Know the Nxc3 tactic before entering."],
            trap: "Do not play ...d5 if you cannot recapture cleanly on d5."
        ),
        ChessOpening(
            id: "london",
            name: "London System",
            family: .closedGames,
            moves: "1.d4 d5 2.Nf3 Nf6 3.Bf4",
            shape: "A fixed, repeatable setup for White.",
            whitePlan: "e3, c3, Nbd2, Bd3, O-O, then Ne5 or e4.",
            blackPlan: "...e6, ...Bd6, ...O-O, ...b6, and fight for e4 and c5.",
            followUps: ["If Black plays ...c5, decide between dxc5 and e3.", "Against ...g6, add Bg2-style pressure with h4 only when justified.", "The plan is Ne5, f3, e4; do not miss it."],
            trap: "The London is not autopilot. If you never play e4 or Ne5, you get squeezed."
        ),
        ChessOpening(
            id: "colle",
            name: "Colle System",
            family: .closedGames,
            moves: "1.d4 d5 2.Nf3 Nf6 3.e3 e6 4.c3",
            shape: "Solid triangle with e4 as the main break.",
            whitePlan: "Nbd2, Bd3, O-O, Re1, then e4.",
            blackPlan: "...c5, ...Nc6, ...Bd6, ...O-O, and ...Qc7.",
            followUps: ["If Black delays ...c5, build e4 and attack.", "If Black plays ...b6 and ...Bb7, watch the long diagonal.", "Re1 supports e4; play it before the break."],
            trap: "Do not play e4 before Re1 and Nbd2 or it is easily challenged."
        ),
        ChessOpening(
            id: "catalan",
            name: "Catalan",
            family: .closedGames,
            moves: "1.d4 Nf6 2.c4 e6 3.Nf3 d5 4.g3",
            shape: "Queen's Gambit plus a fianchetto on g2.",
            whitePlan: "Bg2, O-O, Nc3, and pressure d5 and c6.",
            blackPlan: "...dxc4 or ...Be7, ...O-O, ...c6, ...b5 to hold the extra pawn.",
            followUps: ["Open Catalan: 4...dxc4 5.Bg2 a6 6.O-O", "Closed Catalan: 4...Be7 5.Bg2 O-O 6.O-O", "If you take on c4, know how to defend with ...a6 and ...b5."],
            trap: "The g2 bishop is strong only if the center stays under control."
        ),
        ChessOpening(
            id: "english",
            name: "English Opening",
            family: .flank,
            moves: "1.c4 e5 2.Nc3 Nf6 3.g3 d5",
            shape: "English reversed Sicilian ideas with a fianchetto.",
            whitePlan: "cxd5, Bg2, O-O, d3, and play on the queenside or e4.",
            blackPlan: "...Nxd5, ...Be7, O-O, and use the space in the center.",
            followUps: ["Reversed Sicilian: 1.c4 e5 2.Nc3 Nf6 3.g3", "If Black plays ...d5 early, cxd5 and Bg2 is simple.", "Learn one symmetric line and one reversed Sicilian line."],
            trap: "Do not copy Sicilian moves mechanically; you moved the c-pawn, not the e-pawn."
        ),
        ChessOpening(
            id: "reti",
            name: "Réti Opening",
            family: .flank,
            moves: "1.Nf3 d5 2.c4 e6 3.g3 Nf6 4.Bg2",
            shape: "Flexible start that can transpose into many systems.",
            whitePlan: "O-O, d4 or d3, Nc3, and pressure d5 with the bishop.",
            blackPlan: "...Be7, O-O, ...c6 or ...c5, and occupy the center.",
            followUps: ["Réti-Slav: 1.Nf3 d5 2.c4 c6 3.g3 Nf6 4.Bg2", "If Black grabs c4, play Nbd2 or Qa4 to regain it.", "Choose the resulting structure before move five."],
            trap: "Flexibility becomes weakness if you do not commit to a plan."
        ),
        ChessOpening(
            id: "kia",
            name: "King's Indian Attack",
            family: .flank,
            moves: "1.Nf3 d5 2.g3 Nf6 3.Bg2 e6 4.O-O",
            shape: "One setup against many pawn structures.",
            whitePlan: "d3, Nbd2, e4, Re1, and a kingside attack.",
            blackPlan: "...Be7, O-O, ...c5, ...Nc6, and play in the center.",
            followUps: ["Against ...c5, use e4 and Nbd2.", "Against ...e5, challenge with e4 or c3.", "The main break is e4; prepare it with Re1."],
            trap: "If Black takes the center with ...e5 and ...c5, you need a break immediately."
        ),
        ChessOpening(
            id: "birds",
            name: "Bird's Opening",
            family: .flank,
            moves: "1.f4",
            shape: "Unbalanced, fights for e5 and weakens the king diagonal.",
            whitePlan: "Nf3, g3, Bg2, O-O, then e4 or c4.",
            blackPlan: "...d5, ...Nf6, ...g6, and target e4 or the a7-g1 diagonal.",
            followUps: ["From's Gambit: 1.f4 e5 2.fxe5 d6", "If Black answers ...d5, build the reversed Dutch setup.", "Check the long diagonal before castling."],
            trap: "Never ignore 1...e5. Know the gambit or do not play 1.f4."
        ),
        ChessOpening(
            id: "black-e4-answers",
            name: "Black Answers to 1.e4",
            family: .blackAnswers,
            moves: "1.e4 c5 / e5 / e6 / c6 / d6 / d5 / Nf6",
            shape: "Choose one main answer and one surprise answer.",
            whitePlan: "Know which structures you are happy playing against each defense.",
            blackPlan: "Pick based on style: Sicilian for counterplay, French or Caro for solidity.",
            followUps: ["Start with one main defense: Sicilian Najdorf or Caro-Kann.", "Keep one simple backup: Scandinavian or French.", "Learn the first 8 moves and the plans, not 25 moves of theory."],
            trap: "Switching defenses every game prevents pattern learning."
        ),
        ChessOpening(
            id: "black-d4-answers",
            name: "Black Answers to 1.d4",
            family: .blackAnswers,
            moves: "1.d4 d5 / Nf6 / c5 / f5 / g6",
            shape: "Choose a structure: classical, Indian, or gambit.",
            whitePlan: "Have a system against the Nimzo, the King's Indian, and the Slav.",
            blackPlan: "Nimzo for pressure, KID for dynamic play, Slav for solid structure.",
            followUps: ["Start with Nimzo-Indian plus Queen's Indian.", "Add King's Indian when you want a win with Black.", "Against 1.c4, use the English plans you already know."],
            trap: "Do not learn 1.d4 replies without a plan against c4 and Nf3."
        )
    ]

    static let roadmap: [ChessRoadmapStep] = [
        ChessRoadmapStep(
            id: "principles",
            title: "1. Finish the principles",
            icon: "checkmark.seal.fill",
            color: .green,
            lines: [
                "Center, develop, castle, connect rooks.",
                "Ask on every move: what did they threaten, what changed, what is my worst piece?",
                "Do not move the same piece twice in the opening without a concrete reason."
            ]
        ),
        ChessRoadmapStep(
            id: "tactics",
            title: "2. Build the tactical eye",
            icon: "eye.fill",
            color: .orange,
            lines: [
                "Drill forks, pins, skewers, discovered attacks, deflection, back rank, and x-rays.",
                "Calculate candidate moves, opponent's best reply, then your reply.",
                "Solve until the pattern is instant, then play slow games to use it."
            ]
        ),
        ChessRoadmapStep(
            id: "endgames",
            title: "3. Learn the endgames",
            icon: "cube.fill",
            color: RahhStyle.accent,
            lines: [
                "King activity, opposition, rook behind passed pawns, and basic mates.",
                "Know when a trade helps you and when it kills your attack.",
                "Practice rook endings; they decide a huge share of games."
            ]
        ),
        ChessRoadmapStep(
            id: "repertoire",
            title: "4. Build a small repertoire",
            icon: "book.fill",
            color: .blue,
            lines: [
                "One main 1.e4 line, one main 1.d4 line, two Black defenses.",
                "Learn plans to move eight, not endless theory to move twenty.",
                "After every game, write the exact move where your preparation ended."
            ]
        ),
        ChessRoadmapStep(
            id: "review",
            title: "5. Review like a human",
            icon: "brain.head.profile",
            color: .pink,
            lines: [
                "Play ten games focused on one theme only, like rook activity or king safety.",
                "Analyze your own game first, then check the engine.",
                "Keep a mistake list. Convert each mistake into a drill."
            ]
        ),
        ChessRoadmapStep(
            id: "bots",
            title: "6. Use bots correctly",
            icon: "robot.fill",
            color: .teal,
            lines: [
                "Maia-3 is the newest human-like sparring partner. It covers 600–2600 and predicts the human move 57.1% of the time.",
                "Use Maia-1 bots (1100, 1500, 1900) for classic human mistakes, then Maia-3 5M or 23M for a modern human model.",
                "Stockfish 19 is the microscope. Analyze yourself first, then check the missed tactic."
            ]
        )
    ]

    static let coreBots: [ChessBotGuide] = [
        ChessBotGuide(
            id: "maia",
            name: "Maia",
            role: "Human-like opponent",
            settings: "Pick the model closest to your rating, 1100–1900.",
            use: "Play slow games. If you win easily, move up one model. If you get crushed, move down one.",
            warning: "Maia makes human mistakes. Do not treat every move as objectively best.",
            color: RahhStyle.accent
        ),
        ChessBotGuide(
            id: "stockfish",
            name: "Stockfish",
            role: "Objective analyst",
            settings: "Use depth 18–24 in analysis; deeper is not always more useful.",
            use: "Analyze yourself first, then compare. Ask what your move threatened and what the best reply was.",
            warning: "It plays perfection. Copying its moves without understanding leaves you lost on move nine.",
            color: .green
        ),
        ChessBotGuide(
            id: "maia-stockfish-loop",
            name: "Maia → Stockfish Loop",
            role: "Training method",
            settings: "Maia game, self-annotation, then Stockfish check.",
            use: "Find the first move where your evaluation and Stockfish disagree. That is your lesson.",
            warning: "Do not review twenty moves. One precise lesson per game is enough.",
            color: .orange
        ),
        ChessBotGuide(
            id: "puzzle-bots",
            name: "Puzzle Training",
            role: "Pattern builder",
            settings: "Easy enough to solve in under 30 seconds, hard enough to miss sometimes.",
            use: "Use themed sets, then mixed sets. Say the pattern name before the move.",
            warning: "Blind repetition of puzzles without pattern names does not transfer to games.",
            color: .blue
        )
    ]
}

struct ChessLabView: View {
    private enum Section: String, CaseIterable, Identifiable {
        case board
        case play
        case drills
        case vision
        case tacticsLab
        case endgameLab
        case repertoire
        case theoryQuiz
        case fenLab
        case mastery
        case masteryMatrix
        case chessSeasons
        case analysis
        case gameImport
        case vault
        case rating
        case openings
        case middlegame
        case endgame
        case theory
        case roadmap
        case bots
        case storm
        case battle
        case saves
        case engines
        case gm

        var id: String { rawValue }

        var title: String {
            switch self {
            case .board: return "Board"
            case .play: return "Play Game"
            case .drills: return "Drill Library"
            case .vision: return "Vision Trainer"
            case .tacticsLab: return "Tactic Themes"
            case .endgameLab: return "Endgame Lab"
            case .repertoire: return "Repertoire"
            case .theoryQuiz: return "Theory Quiz"
            case .fenLab: return "FEN Lab"
            case .mastery: return "Drill Lanes"
            case .masteryMatrix: return "Progress"
            case .chessSeasons: return "Summer & Winter"
            case .analysis: return "Analysis"
            case .gameImport: return "Game Import"
            case .vault: return "Live Analysis"
            case .rating: return "Rating"
            case .openings: return "Openings"
            case .middlegame: return "Middlegame"
            case .endgame: return "Endgame"
            case .theory: return "If / Then Theory"
            case .roadmap: return "After Lessons"
            case .bots: return "Bots"
            case .storm: return "Puzzle Storm"
            case .battle: return "Battle"
            case .saves: return "Saves"
            case .engines: return "Engines"
            case .gm: return "GM Path"
            }
        }
    }

    @StateObject private var chessStore = ChessSaveStore()
    @StateObject private var engineManager = ChessEngineDownloadManager()
    @State private var section: Section = .board
    @State private var boardPresetID: String = "free-play"
    @State private var family: ChessFamily = .openGames
    @State private var middleTheme: ChessMiddleTheme = .pawnStructure
    @State private var endgameTheme: ChessEndgameTheme = .kingPawn
    @State private var theoryGroup: ChessTheoryGroup = .opening
    @State private var query: String = ""

    private var openings: [ChessOpening] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return ChessLabData.openings.filter { opening in
            guard opening.family == family else { return false }
            guard !needle.isEmpty else { return true }
            return opening.name.lowercased().contains(needle)
                || opening.moves.lowercased().contains(needle)
                || opening.shape.lowercased().contains(needle)
        }
    }

    private var middlegamePlans: [ChessMiddlegamePlan] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return ChessLabData.middlegamePlans.filter { plan in
            guard plan.theme == middleTheme else { return false }
            guard !needle.isEmpty else { return true }
            return plan.title.lowercased().contains(needle)
                || plan.trigger.lowercased().contains(needle)
                || plan.shape.lowercased().contains(needle)
                || plan.plan.lowercased().contains(needle)
        }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    unlockedCard

                    Picker("Section", selection: $section) {
                        ForEach(Section.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                    .pickerStyle(.menu)

                    switch section {
                    case .board: boardSection
                    case .play: ChessPlayView()
                    case .drills: ChessDrillLibraryView()
                    case .vision: ChessBoardVisionTrainerView()
                    case .tacticsLab: ChessTacticLabView()
                    case .endgameLab: ChessEndgameLabView()
                    case .repertoire: ChessOpeningRepertoireView()
                    case .theoryQuiz: ChessTheoryQuizView()
                    case .fenLab: ChessFENLabView()
                    case .mastery: ChessMasteryLabView()
                    case .masteryMatrix: ChessSkillMatrixView()
                    case .chessSeasons: ChessSeasonLabView()
                    case .analysis: ChessAnalysisView()
                    case .gameImport: ChessGameImportView()
                    case .vault: WorkshopLiveAnalysisView()
                    case .rating: WorkshopRatingLabView()
                    case .openings: openingsSection
                    case .middlegame: middlegameSection
                    case .endgame: endgameSection
                    case .theory: theorySection
                    case .roadmap: roadmapSection
                    case .bots: botsSection
                    case .storm: ChessPuzzleStormView()
                    case .battle: ChessBattleSetupView()
                    case .saves: ChessSavesView()
                    case .engines: ChessEngineLibraryView()
                    case .gm: ChessGMPathView()
                    }
                }
                .padding()
            }
            .navigationTitle("Chess Lab")
            .navigationBarTitleDisplayMode(.inline)
        }
        .environmentObject(chessStore)
        .environmentObject(engineManager)
        .navigationViewStyle(.stack)
    }

    private var unlockedCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                Image(systemName: "sparkles")
                    .font(.title2)
                    .foregroundColor(RahhStyle.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Chess lab open")
                        .font(.headline)
                    Text("Ten seconds of shaking, or the corner dot. It stays open on this phone.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("ELO \(chessStore.state.elo) · storm \(chessStore.state.stormRating)")
                        .font(.caption2.monospacedDigit())
                        .foregroundColor(.blue)
                }
                Spacer()
            }
        }
        .padding(14)
        .background(RahhStyle.accent.opacity(0.12))
        .cornerRadius(6)
    }

    private var boardPreset: ChessSequencePreset {
        ChessLabData.boardSequences.first { $0.id == boardPresetID }
            ?? ChessLabData.boardSequences[0]
    }

    private var boardSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Label("Live chess board", systemImage: "square.grid.2x2.fill")
                    .font(.headline)
                Text("Tap a friendly piece, then a green square. Legal moves, captures, castling, en passant, promotion, and move scrubbing are active.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    Button(action: { section = .theory }) {
                        Label("Open If / Then", systemImage: "questionmark.circle.fill")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(RahhStyle.mint.opacity(0.18))
                            .foregroundColor(RahhStyle.mint)
                            .cornerRadius(5)
                    }
                    .buttonStyle(.plain)
                    Button(action: { section = .openings }) {
                        Label("Openings", systemImage: "book.fill")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(Color.blue.opacity(0.16))
                            .foregroundColor(.blue)
                            .cornerRadius(5)
                    }
                    .buttonStyle(.plain)
                    Button(action: { section = .middlegame }) {
                        Label("Middlegame", systemImage: "arrow.branch")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(Color.green.opacity(0.16))
                            .foregroundColor(.green)
                            .cornerRadius(5)
                    }
                    .buttonStyle(.plain)
                    Button(action: { section = .endgame }) {
                        Label("Endgame", systemImage: "crown")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(Color.orange.opacity(0.16))
                            .foregroundColor(.orange)
                            .cornerRadius(5)
                    }
                    .buttonStyle(.plain)
                    Button(action: { section = .play }) {
                        Label("Play", systemImage: "gamecontroller.fill")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(RahhStyle.accent.opacity(0.18))
                            .foregroundColor(RahhStyle.accent)
                            .cornerRadius(5)
                    }
                    .buttonStyle(.plain)
                    Button(action: { section = .drills }) {
                        Label("Drills", systemImage: "brain")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(RahhStyle.mint.opacity(0.18))
                            .foregroundColor(RahhStyle.mint)
                            .cornerRadius(5)
                    }
                    .buttonStyle(.plain)
                    Button(action: { section = .fenLab }) {
                        Label("FEN Lab", systemImage: "doc.text.magnifyingglass")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(Color.purple.opacity(0.16))
                            .foregroundColor(.purple)
                            .cornerRadius(5)
                    }
                    .buttonStyle(.plain)
                    Button(action: { section = .vision }) {
                        Label("Vision", systemImage: "eye.fill")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(Color.teal.opacity(0.16))
                            .foregroundColor(.teal)
                            .cornerRadius(5)
                    }
                    .buttonStyle(.plain)
                    Button(action: { section = .tacticsLab }) {
                        Label("Tactics", systemImage: "target")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(Color.red.opacity(0.14))
                            .foregroundColor(.red)
                            .cornerRadius(5)
                    }
                    .buttonStyle(.plain)
                    Button(action: { section = .endgameLab }) {
                        Label("Endgame Lab", systemImage: "crown.fill")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(Color.orange.opacity(0.16))
                            .foregroundColor(.orange)
                            .cornerRadius(5)
                    }
                    .buttonStyle(.plain)
                    Button(action: { section = .repertoire }) {
                        Label("Recall", systemImage: "brain.head.profile")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(RahhStyle.accent.opacity(0.14))
                            .foregroundColor(RahhStyle.accent)
                            .cornerRadius(5)
                    }
                    .buttonStyle(.plain)
                }
            }

            Picker("Playable sequence", selection: $boardPresetID) {
                ForEach(ChessLabData.boardSequences) { preset in
                    Text(preset.title).tag(preset.id)
                }
            }
            .pickerStyle(.menu)

            ChessSequenceBoardView(
                title: boardPreset.title,
                initialMoves: ChessSequenceEngine.parseLine(boardPreset.moves),
                source: boardPreset.source,
                note: boardPreset.note
            )
            .id(boardPreset.id)

            Text("\(ChessLabData.boardSequences.count) playable sequences · \(ChessLabData.theoryCases.count) if/then rules · \(ChessLabData.openings.count) openings")
                .font(.caption2.weight(.semibold))
                .foregroundColor(.secondary)
        }
    }

    private var openingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("Search openings or move orders", text: $query)
                .textFieldStyle(.roundedBorder)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(ChessFamily.allCases) { option in
                        Button(action: { family = option }) {
                            HStack(spacing: 5) {
                                Image(systemName: option.icon)
                                Text(option.title)
                            }
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(family == option ? option.color.opacity(0.22) : Color(.tertiarySystemBackground))
                            .foregroundColor(family == option ? option.color : .primary)
                            .cornerRadius(5)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            Text("\(openings.count) opening plans · core + advanced families")
                .font(.caption2.weight(.semibold))
                .foregroundColor(.secondary)

            ForEach(openings) { opening in
                NavigationLink(destination: ChessOpeningDetailView(opening: opening)) {
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(opening.family.color.opacity(0.16))
                                .frame(width: 44, height: 44)
                            Image(systemName: opening.family.icon)
                                .foregroundColor(opening.family.color)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(opening.name)
                                .font(.subheadline.weight(.semibold))
                            Text(opening.moves)
                                .font(.caption.monospaced())
                                .foregroundColor(.accentColor)
                                .lineLimit(1)
                            Text(opening.shape)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.secondary)
                    }
                    .padding(12)
                    .rahhPanel()
                    .cornerRadius(6)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var middlegameSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("Search middlegame plans or triggers", text: $query)
                .textFieldStyle(.roundedBorder)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(ChessMiddleTheme.allCases) { option in
                        Button(action: { middleTheme = option }) {
                            HStack(spacing: 5) {
                                Image(systemName: option.icon)
                                Text(option.title)
                            }
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(middleTheme == option ? option.color.opacity(0.22) : Color(.tertiarySystemBackground))
                            .foregroundColor(middleTheme == option ? option.color : .primary)
                            .cornerRadius(5)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(middleTheme.title)
                    .font(.headline)
                Text(middleTheme.focus)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Text("\(middlegamePlans.count) middlegame plans")
                .font(.caption2.weight(.semibold))
                .foregroundColor(.secondary)

            ForEach(middlegamePlans) { plan in
                NavigationLink(destination: ChessMiddlegameDetailView(plan: plan)) {
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(plan.theme.color.opacity(0.16))
                                .frame(width: 44, height: 44)
                            Image(systemName: plan.theme.icon)
                                .foregroundColor(plan.theme.color)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(plan.title)
                                .font(.subheadline.weight(.semibold))
                            Text(plan.trigger)
                                .font(.caption)
                                .foregroundColor(.accentColor)
                                .lineLimit(1)
                            Text(plan.shape)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.secondary)
                    }
                    .padding(12)
                    .rahhPanel()
                    .cornerRadius(6)
                }
                .buttonStyle(.plain)
            }

            if middlegamePlans.isEmpty {
                Text("No middlegame plan matches that search.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            }
        }
    }

    private var endgameSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("Search endgames or triggers", text: $query)
                .textFieldStyle(.roundedBorder)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(ChessEndgameTheme.allCases) { option in
                        Button(action: { endgameTheme = option }) {
                            HStack(spacing: 5) {
                                Image(systemName: option.icon)
                                Text(option.title)
                            }
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(endgameTheme == option ? option.color.opacity(0.22) : Color(.tertiarySystemBackground))
                            .foregroundColor(endgameTheme == option ? option.color : .primary)
                            .cornerRadius(5)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(endgameTheme.title)
                    .font(.headline)
                Text(endgameTheme.focus)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Text("\(endgameCases.count) endgame cases")
                .font(.caption2.weight(.semibold))
                .foregroundColor(.secondary)

            ForEach(endgameCases) { ending in
                NavigationLink(destination: ChessEndgameDetailView(ending: ending)) {
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 5)
                                .fill(ending.theme.color.opacity(0.16))
                                .frame(width: 44, height: 44)
                            Image(systemName: ending.theme.icon)
                                .foregroundColor(ending.theme.color)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(ending.title)
                                .font(.subheadline.weight(.semibold))
                            Text(ending.trigger)
                                .font(.caption)
                                .foregroundColor(.accentColor)
                                .lineLimit(1)
                            Text(ending.shape)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.secondary)
                    }
                    .padding(12)
                    .rahhPanel()
                }
                .buttonStyle(.plain)
            }

            if endgameCases.isEmpty {
                Text("No endgame case matches that search.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            }
        }
    }

    private var endgameCases: [ChessEndgameCase] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return ChessLabData.endgameCases.filter { ending in
            guard ending.theme == endgameTheme else { return false }
            guard !needle.isEmpty else { return true }
            return ending.title.lowercased().contains(needle)
                || ending.trigger.lowercased().contains(needle)
                || ending.shape.lowercased().contains(needle)
                || ending.plan.lowercased().contains(needle)
        }
    }

    private var theorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("Search if/then rules", text: $query)
                .textFieldStyle(.roundedBorder)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(ChessTheoryGroup.allCases) { option in
                        Button(action: { theoryGroup = option }) {
                            HStack(spacing: 5) {
                                Image(systemName: option.icon)
                                Text(option.title)
                            }
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(theoryGroup == option ? option.color.opacity(0.22) : Color(.tertiarySystemBackground))
                            .foregroundColor(theoryGroup == option ? option.color : .primary)
                            .cornerRadius(5)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Label("Chess.com sources", systemImage: "link.circle.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(RahhStyle.accent)
                Text("Read from chess.com Openings, Explorer, Lessons, and Endgames. These are bundled if/then notes from those public references, not a live scrape. Each rule has its source link below.")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Link("Openings", destination: URL(string: "https://www.chess.com/openings")!)
                        Link("Principles", destination: URL(string: "https://www.chess.com/lessons/opening-principles")!)
                        Link("Explorer", destination: URL(string: "https://www.chess.com/analysis/explorer")!)
                        Link("Lessons", destination: URL(string: "https://www.chess.com/lessons/openings")!)
                        Link("Endgames", destination: URL(string: "https://www.chess.com/endgames")!)
                    }
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(.blue)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .rahhPanel()

            Text("\(theoryCases.count) if/then rules")
                .font(.caption2.weight(.semibold))
                .foregroundColor(.secondary)

            ForEach(theoryCases) { rule in
                VStack(alignment: .leading, spacing: 7) {
                    HStack(spacing: 6) {
                        Image(systemName: rule.group.icon)
                            .foregroundColor(rule.group.color)
                        Text(rule.group.title)
                            .font(.caption2.weight(.bold))
                            .foregroundColor(rule.group.color)
                        Spacer(minLength: 0)
                    }
                    Text(rule.title)
                        .font(.subheadline.weight(.bold))
                    HStack(alignment: .top, spacing: 6) {
                        Text("IF")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(.orange)
                        Text(rule.trigger)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer(minLength: 0)
                    }
                    HStack(alignment: .top, spacing: 6) {
                        Text("THEN")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(RahhStyle.mint)
                        Text(rule.thenMove)
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.primary)
                        Spacer(minLength: 0)
                    }
                    HStack(alignment: .top, spacing: 6) {
                        Text("WHY")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(RahhStyle.accent)
                        Text(rule.why)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Spacer(minLength: 0)
                    }
                    HStack(alignment: .top, spacing: 6) {
                        Text("SRC")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(.blue)
                        if rule.source.hasPrefix("http"), let sourceURL = URL(string: rule.source) {
                            Link(rule.source.replacingOccurrences(of: "https://www.", with: ""), destination: sourceURL)
                                .font(.caption2)
                                .foregroundColor(.blue)
                                .lineLimit(1)
                        } else {
                            Text(rule.source)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        Spacer(minLength: 0)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .rahhPanel()

                NavigationLink(destination: ChessTheoryDetailView(rule: rule)) {
                    HStack(spacing: 8) {
                        Image(systemName: "square.grid.2x2.fill")
                            .foregroundColor(RahhStyle.accent)
                        Text("Open this rule's sequence board")
                            .font(.caption.weight(.bold))
                        Spacer(minLength: 0)
                        Text("IF → THEN")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(RahhStyle.mint)
                        Image(systemName: "chevron.right")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(.secondary)
                    }
                    .padding(12)
                    .background(RahhStyle.accent.opacity(0.10))
                    .cornerRadius(5)
                }
                .buttonStyle(.plain)
            }

            if theoryCases.isEmpty {
                Text("No if/then rule matches that search.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            }
        }
    }

    private var theoryCases: [ChessTheoryCase] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return ChessLabData.theoryCases.filter { rule in
            guard rule.group == theoryGroup else { return false }
            guard !needle.isEmpty else { return true }
            return rule.title.lowercased().contains(needle)
                || rule.trigger.lowercased().contains(needle)
                || rule.thenMove.lowercased().contains(needle)
                || rule.why.lowercased().contains(needle)
                || rule.source.lowercased().contains(needle)
        }
    }

    private var roadmapSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("What to follow after all lessons")
                .font(.headline)
            Text("The cubing lessons build recognition. These steps turn recognition into results.")
                .font(.caption)
                .foregroundColor(.secondary)

            ForEach(ChessLabData.roadmap) { step in
                VStack(alignment: .leading, spacing: 6) {
                    Label(step.title, systemImage: step.icon)
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(step.color)
                    ForEach(step.lines, id: \.self) { line in
                        HStack(alignment: .top, spacing: 8) {
                            Circle()
                                .fill(step.color)
                                .frame(width: 5, height: 5)
                                .padding(.top, 6)
                            Text(line)
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Spacer(minLength: 0)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .rahhPanel()
                .cornerRadius(6)
            }
        }
    }

    private var botsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Good bots, used correctly")
                .font(.headline)
            Text("Maia is the sparring partner. Stockfish is the microscope.")
                .font(.caption)
                .foregroundColor(.secondary)

            ForEach(ChessLabData.bots) { bot in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Label(bot.name, systemImage: "cpu")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(bot.color)
                        Spacer()
                        Text(bot.role)
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(.secondary)
                    }
                    botLine("Settings", bot.settings, color: bot.color)
                    botLine("Use", bot.use, color: bot.color)
                    botLine("Careful", bot.warning, color: .orange)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .rahhPanel()
                .cornerRadius(6)
            }
        }
    }

    private func botLine(_ title: String, _ text: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption2.weight(.bold))
                .foregroundColor(color)
            Text(text)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct ChessOpeningDetailView: View {
    let opening: ChessOpening

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(opening.name)
                        .font(.title3.weight(.bold))
                    Text(opening.moves)
                        .font(.caption.monospaced().weight(.semibold))
                        .foregroundColor(.accentColor)
                    Text(opening.shape)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                block(title: "White plan", icon: "crown", color: .blue, lines: [opening.whitePlan])
                block(title: "Black plan", icon: "shield.fill", color: RahhStyle.accent, lines: [opening.blackPlan])
                block(title: "Follow-ups", icon: "arrow.branch", color: .green, lines: opening.followUps)

                NavigationLink(destination: ChessOpeningRecognitionView(opening: opening)) {
                    HStack {
                        Label("Sequence recognition", systemImage: "brain.head.profile")
                            .font(.subheadline.weight(.bold))
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                    }
                    .foregroundColor(RahhStyle.mint)
                    .padding(14)
                    .rahhPanel()
                }
                .buttonStyle(.plain)

                ChessSequenceBoardView(
                    title: "\(opening.name) - sequence board",
                    initialMoves: sequenceMoves,
                    source: "https://www.chess.com/openings",
                    note: "Move order read from this opening card. Scrub the line, then add your own legal moves."
                )

                NavigationLink(destination: ChessOpeningCounterListView(opening: opening)) {
                    HStack {
                        Label("Counters & variations", systemImage: "arrow.triangle.branch")
                            .font(.subheadline.weight(.bold))
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                    }
                    .foregroundColor(RahhStyle.accent)
                    .padding(14)
                    .rahhPanel()
                }
                .buttonStyle(.plain)

                block(title: "Trap to avoid", icon: "exclamationmark.triangle.fill", color: .orange, lines: [opening.trap])
            }
            .padding()
        }
        .navigationTitle(opening.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var sequenceMoves: [String] {
        if let preset = ChessLabData.boardSequences.first(where: { $0.id == opening.id }) {
            return ChessSequenceEngine.parseLine(preset.moves)
        }
        let combined = ([opening.moves] + opening.followUps).joined(separator: " ")
        let parsed = ChessSequenceEngine.parseLine(combined)
        return parsed.isEmpty ? ["e4", "e5"] : parsed
    }

    private func block(title: String, icon: String, color: Color, lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.subheadline.weight(.bold))
                .foregroundColor(color)
            ForEach(lines, id: \.self) { line in
                HStack(alignment: .top, spacing: 8) {
                    Circle()
                        .fill(color)
                        .frame(width: 5, height: 5)
                        .padding(.top, 6)
                    Text(line)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer(minLength: 0)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .rahhPanel()
        .cornerRadius(6)
    }
}

struct ChessMiddlegameDetailView: View {
    let plan: ChessMiddlegamePlan

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Image(systemName: plan.theme.icon)
                            .foregroundColor(plan.theme.color)
                        Text(plan.theme.title)
                            .font(.caption.weight(.bold))
                            .foregroundColor(plan.theme.color)
                    }
                    Text(plan.title)
                        .font(.title3.weight(.bold))
                    Text(plan.trigger)
                        .font(.caption.monospaced().weight(.semibold))
                        .foregroundColor(.accentColor)
                    Text(plan.shape)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                middleBlock(title: "Position Read", icon: "eye.fill", color: .blue, lines: [plan.shape])
                middleBlock(title: "Main Plan", icon: "target", color: .green, lines: [plan.plan])
                middleBlock(title: "Candidate Moves", icon: "arrow.branch", color: RahhStyle.accent, lines: plan.candidates)
                middleBlock(title: "Drill", icon: "repeat", color: .orange, lines: [plan.drill])
                middleBlock(title: "Trap to Avoid", icon: "exclamationmark.triangle.fill", color: .red, lines: [plan.trap])
            }
            .padding()
        }
        .navigationTitle(plan.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func middleBlock(title: String, icon: String, color: Color, lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.subheadline.weight(.bold))
                .foregroundColor(color)
            ForEach(lines, id: \.self) { line in
                HStack(alignment: .top, spacing: 8) {
                    Circle()
                        .fill(color)
                        .frame(width: 5, height: 5)
                        .padding(.top, 6)
                    Text(line)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer(minLength: 0)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .rahhPanel()
        .cornerRadius(6)
    }
}


