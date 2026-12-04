import Foundation
import SwiftUI

enum ChessGMStage: String, CaseIterable, Identifiable, Sendable {
    case foundations
    case tactics
    case openings
    case middlegame
    case endgame
    case calculation
    case training

    var id: String { rawValue }

    var title: String {
        switch self {
        case .foundations: return "Foundations"
        case .tactics: return "Tactics"
        case .openings: return "Openings"
        case .middlegame: return "Middlegame"
        case .endgame: return "Endgame"
        case .calculation: return "Calculation"
        case .training: return "Training"
        }
    }

    var icon: String {
        switch self {
        case .foundations: return "square.grid.2x2"
        case .tactics: return "target"
        case .openings: return "book"
        case .middlegame: return "arrow.branch"
        case .endgame: return "crown"
        case .calculation: return "brain.head.profile"
        case .training: return "repeat"
        }
    }
}

struct ChessGMModule: Identifiable, Hashable, Sendable {
    let id: String
    let stage: ChessGMStage
    let title: String
    let minutes: Int
    let summary: String
    let ideas: [String]
    let drill: String
    let checkpoint: String
}

enum ChessGMData {
    static let modules: [ChessGMModule] = [
        ChessGMModule(id: "board-sight", stage: .foundations, title: "Board sight", minutes: 10,
                      summary: "Name every square from memory, forwards and backwards, until the board is automatic.",
                      ideas: ["Files a–h, ranks 1–8, white on the right from White's side", "Call out the square before the piece", "Never touch pieces while learning squares"],
                      drill: "Set a timer for two minutes and name 50 random squares without looking.",
                      checkpoint: "You can answer any square in under one second."),
        ChessGMModule(id: "notation", stage: .foundations, title: "Read and write SAN", minutes: 15,
                      summary: "Move notation is the language of preparation, annotations, and engine output.",
                      ideas: ["K Q R B N P and the a–h files", "x for capture, + check, # mate, O-O and O-O-O", "Promotion suffixes such as =Q and =N"],
                      drill: "Replay the sample PGN by writing each move's SAN from the board.",
                      checkpoint: "You can replay a ten-move game from notation without a board."),
        ChessGMModule(id: "piece-values", stage: .foundations, title: "Material and exchange", minutes: 12,
                      summary: "Use values as a starting point, then adjust for activity, king safety, and pawn structure.",
                      ideas: ["Pawn 1, knight and bishop 3, rook 5, queen 9", "Bishop pair and open files add real value", "A piece that cannot move is worth less than its number"],
                      drill: "For five positions, write the material count and one positional factor that changes it.",
                      checkpoint: "You can explain why a materially equal position is not necessarily equal."),
        ChessGMModule(id: "king-safety-basics", stage: .foundations, title: "King safety basics", minutes: 15,
                      summary: "Castling, pawn cover, and open lines around the king decide more games than people admit.",
                      ideas: ["Castle early unless you have a concrete reason", "Do not push the pawns in front of your castled king", "Count attackers and defenders before sacrificing"],
                      drill: "Review three games and mark the moment king safety changed.",
                      checkpoint: "You can list the attackers before every attacking move you make."),
        ChessGMModule(id: "development", stage: .foundations, title: "Development", minutes: 12,
                      summary: "Develop pieces to useful squares, not just any square, and connect your rooks.",
                      ideas: ["Knights before bishops when both have good squares", "One pawn move in the opening is usually enough", "Ask what your opponent threatens after every move"],
                      drill: "Play ten games where your first six moves include both knights and one bishop.",
                      checkpoint: "You finish development within ten moves in most games."),
        ChessGMModule(id: "pawn-structure-basics", stage: .foundations, title: "Pawn structure basics", minutes: 18,
                      summary: "Pawns decide where pieces can go. Learn isolated, doubled, passed, and backward pawns.",
                      ideas: ["Isolated pawns need support and care", "Doubled pawns can be weak or useful depending on openness", "Passed pawns grow stronger as pieces disappear"],
                      drill: "From a fresh game, label every pawn in your position as healthy or weak.",
                      checkpoint: "You can name your worst pawn and explain why."),
        ChessGMModule(id: "mate-patterns", stage: .foundations, title: "Basic mating patterns", minutes: 20,
                      summary: "Recognise back rank, smothered, ladder, and bishop-and-knight ideas instantly.",
                      ideas: ["Back rank mate needs luft or a defender", "Ladder mate with two rooks on the seventh", "Smothered mate often starts with a knight check"],
                      drill: "Solve twenty mate-in-one positions with a two-minute cap.",
                      checkpoint: "You spot mate-in-one in under five seconds."),

        ChessGMModule(id: "forcing-moves", stage: .tactics, title: "Forcing moves first", minutes: 15,
                      summary: "Checks, captures, and threats narrow the tree. Look at them before quiet moves.",
                      ideas: ["List every check, capture, and threat in order", "If a forcing line fails, prove why", "Quiet moves are allowed only after the forcing list is checked"],
                      drill: "In five positions, write the forcing move list before choosing a move.",
                      checkpoint: "You never miss an obvious check or capture."),
        ChessGMModule(id: "forks", stage: .tactics, title: "Forks", minutes: 12,
                      summary: "One piece attacks two or more targets at once, usually a knight or queen.",
                      ideas: ["Check plus attack is the strongest fork", "Look for knight squares that hit king, queen, and rook", "Ask what your opponent's pieces have in common"],
                      drill: "Solve fifteen fork puzzles and say the fork square aloud before moving.",
                      checkpoint: "You see knight forks before your opponent does."),
        ChessGMModule(id: "pins-skewers", stage: .tactics, title: "Pins and skewers", minutes: 15,
                      summary: "A pinned piece cannot move without exposing something more valuable behind it.",
                      ideas: ["Absolute pin hides a check on the king", "Relative pin still hurts because of material", "Skewers work in the opposite direction: valuable piece first"],
                      drill: "Find every pin and skewer in ten positions without moving anything.",
                      checkpoint: "You can tell a real pin from a fake one instantly."),
        ChessGMModule(id: "discovered", stage: .tactics, title: "Discovered attacks", minutes: 14,
                      summary: "Move one piece to unleash another. The moving piece should also do something useful.",
                      ideas: ["Discovered check is the sharpest version", "Look for a rook or bishop blocked by a friendly piece", "The discovered move often wins material with tempo"],
                      drill: "Solve twelve discovered-attack puzzles and name both attackers.",
                      checkpoint: "You check for discovered ideas whenever a line is blocked."),
        ChessGMModule(id: "deflection", stage: .tactics, title: "Deflection and decoy", minutes: 16,
                      summary: "Pull a defender away from its job or drag the king onto a bad square.",
                      ideas: ["Find the piece that holds everything together", "Sacrifice to remove that one defender", "Decoy the king into a mating net"],
                      drill: "In six positions, identify the overloaded defender first.",
                      checkpoint: "You ask what is defending before every sacrifice."),
        ChessGMModule(id: "intermezzo", stage: .tactics, title: "Intermezzo and desperado", minutes: 14,
                      summary: "Between two expected moves, insert a check or capture that changes the position.",
                      ideas: ["Do not recapture automatically", "A desperado piece takes as much as possible before it dies", "Intermediate checks can win a whole piece"],
                      drill: "Replay five games and find one in-between move in each.",
                      checkpoint: "You pause before every automatic recapture."),
        ChessGMModule(id: "mating-nets", stage: .tactics, title: "Mating nets", minutes: 20,
                      summary: "Build a net instead of chasing a single check: restrict squares, then deliver mate.",
                      ideas: ["Take away flight squares before checking", "Use two pieces to cover the escape route", "A quiet move is often the actual mating move"],
                      drill: "Solve ten mate-in-two problems, writing the key move first.",
                      checkpoint: "You can name the flight squares before choosing the check."),
        ChessGMModule(id: "tactic-review", stage: .tactics, title: "Tactic review cycle", minutes: 15,
                      summary: "Puzzle rating grows from reviewed mistakes, not from volume alone.",
                      ideas: ["Redo missed puzzles the next day and again after a week", "Write the reason you missed it: pattern, calculation, or attention", "Stop a set when your accuracy drops"],
                      drill: "Keep a list of ten missed motifs and revisit it every session.",
                      checkpoint: "You can explain every mistake instead of just seeing the solution."),

        ChessGMModule(id: "opening-principles", stage: .openings, title: "Opening principles", minutes: 18,
                      summary: "Centre, development, king safety, and no premature queen sorties.",
                      ideas: ["Fight for d4, e4, d5, e5", "Develop with threats", "Castle before you start attacking"],
                      drill: "Play ten slow games where you follow only these principles.",
                      checkpoint: "Your first ten moves follow the principles without memorised lines."),
        ChessGMModule(id: "repertoire-size", stage: .openings, title: "Small, deep repertoire", minutes: 20,
                      summary: "A few lines you understand beat a hundred lines you half-remember.",
                      ideas: ["One main answer to 1.e4 and one to 1.d4", "Pick lines that match your style, not a champion's", "Learn the plans and typical structures, not just moves"],
                      drill: "Write down your first six moves as White and Black with a note for each.",
                      checkpoint: "You can reach your main middlegame structure in under twelve moves."),
        ChessGMModule(id: "book-to-plan", stage: .openings, title: "From book to plan", minutes: 18,
                      summary: "The moment theory ends, a plan must begin. Never memorise past that point blindly.",
                      ideas: ["Ask which pawn break your position wants", "Identify your worst piece and improve it", "Know the typical endgame arising from your opening"],
                      drill: "For each opening line, write one middlegame plan and one endgame goal.",
                      checkpoint: "You never sit down after move twelve without a plan."),
        ChessGMModule(id: "typical-structures", stage: .openings, title: "Typical pawn structures", minutes: 22,
                      summary: "Open Sicilian, French, Caro-Kann, Queen's Gambit, and King's Indian structures each have rules.",
                      ideas: ["Learn the main break for each structure", "Know which side attacks on which wing", "Remember the good and bad minor pieces"],
                      drill: "Build a one-page cheat sheet for five structures you face most often.",
                      checkpoint: "You can name the main plan for both sides in each structure."),
        ChessGMModule(id: "trap-avoidance", stage: .openings, title: "Traps and early pitfalls", minutes: 15,
                      summary: "Know the first tactical trap in every line you play, so you never lose on move eight.",
                      ideas: ["Look for hanging pawns and undefended pieces", "Check every opponent threat before developing", "Learn the refutation, not just the trap"],
                      drill: "Write down one early trap for each line in your repertoire.",
                      checkpoint: "You are never surprised by the same opening trick twice."),
        ChessGMModule(id: "prep-routine", stage: .openings, title: "Opening prep routine", minutes: 20,
                      summary: "Prepare the opponent's likely first eight moves and one concrete idea against each.",
                      ideas: ["Start from their last three games", "Prepare the most likely line deeply, not every line shallowly", "End preparation with a short checklist you can recall"],
                      drill: "Before one game, write a two-line preparation note for your opponent.",
                      checkpoint: "You walk into every game with at least one prepared idea."),

        ChessGMModule(id: "candidate-moves", stage: .middlegame, title: "Candidate moves", minutes: 18,
                      summary: "Generate two or three reasonable moves before calculating any of them deeply.",
                      ideas: ["Write moves down before you judge them", "Include one quiet candidate", "Discard a candidate only after a concrete reason"],
                      drill: "In five positions, write three candidates and rank them before moving.",
                      checkpoint: "You never calculate only the move you already want to play."),
        ChessGMModule(id: "threat-check", stage: .middlegame, title: "Ask what they threaten", minutes: 12,
                      summary: "After every opponent move, state their threat in one sentence before replying.",
                      ideas: ["Threats can be checks, captures, or quiet mating ideas", "Answer a real threat or make a bigger one", "Ignoring a threat must be a conscious decision"],
                      drill: "Play one game aloud, announcing the threat after each opponent move.",
                      checkpoint: "You no longer lose to simple one-move threats."),
        ChessGMModule(id: "prophylaxis", stage: .middlegame, title: "Prophylaxis", minutes: 20,
                      summary: "Stop the opponent's good plan before improving your own.",
                      ideas: ["Ask what I would play if it were my turn", "Look at their best piece and their main pawn break", "A quiet defensive move can be the strongest move"],
                      drill: "Find one prophylactic move in six positions.",
                      checkpoint: "You consider the opponent's plan on every turn."),
        ChessGMModule(id: "worst-piece", stage: .middlegame, title: "Improve your worst piece", minutes: 14,
                      summary: "Positional play is often just trading your least active piece for their best one.",
                      ideas: ["Rank your pieces from best to worst", "Find the square your worst piece wants", "Trade a bad piece when you can"],
                      drill: "Rank all your pieces in five middlegames and make the worst one better.",
                      checkpoint: "You can name your worst piece in any position."),
        ChessGMModule(id: "pawn-breaks", stage: .middlegame, title: "Pawn breaks", minutes: 18,
                      summary: "Pawn breaks open lines. Timing the break is a core grandmaster skill.",
                      ideas: ["Prepare the break with pieces behind the pawn", "Calculate the recapture before pushing", "A break on the wrong wing loses time"],
                      drill: "In five structures, name the main break and the square that supports it.",
                      checkpoint: "You can explain why a break works or fails."),
        ChessGMModule(id: "rook-files", stage: .middlegame, title: "Rooks on open files", minutes: 15,
                      summary: "Put rooks on open and semi-open files, then invade the seventh rank.",
                      ideas: ["Doubling on a file beats one rook shouting", "The seventh rank cuts off the enemy king", "Trade your passive rook for their active one"],
                      drill: "Review three games and mark when a rook reached an open file.",
                      checkpoint: "Your rooks rarely sit behind their own pawns."),
        ChessGMModule(id: "attack-calculation", stage: .middlegame, title: "Attack with calculation", minutes: 22,
                      summary: "Attacks are calculation, not hope. Count attackers, defenders, and king escape squares.",
                      ideas: ["Count before sacrificing", "Check the defensive resources first", "If the attack fails, take the positional compensation"],
                      drill: "Analyse one attacking game move by move with an engine off.",
                      checkpoint: "You can list the opponent's defences before you commit."),
        ChessGMModule(id: "positional-vs-tactical", stage: .middlegame, title: "Positional or tactical", minutes: 14,
                      summary: "Classify the position before choosing a plan: sharp positions need tactics, quiet ones need structure.",
                      ideas: ["Open king and many pieces means calculate", "Closed pawn chains mean plan and manoeuvre", "Do not force tactics in a closed position"],
                      drill: "Label twenty positions as tactical or positional before solving them.",
                      checkpoint: "Your plan matches the character of the position."),

        ChessGMModule(id: "opposition", stage: .endgame, title: "Opposition", minutes: 16,
                      summary: "King opposition decides pawn endgames. Know distant, direct, and diagonal opposition.",
                      ideas: ["Whoever moves second often has the opposition", "Use it to escort or stop a passed pawn", "Zugzwang usually follows the opposition"],
                      drill: "Solve twelve king-and-pawn positions with the opposition as the first idea.",
                      checkpoint: "You can tell who has the opposition at a glance."),
        ChessGMModule(id: "zugzwang", stage: .endgame, title: "Zugzwang", minutes: 14,
                      summary: "A position where moving is a disadvantage. Triangulate to give the move to the opponent.",
                      ideas: ["Look for waiting moves", "Triangulation loses a tempo without changing the structure", "Every piece may be a liability in zugzwang"],
                      drill: "Solve ten simple zugzwang studies and name the waiting move.",
                      checkpoint: "You actively look for tempo moves in endgames."),
        ChessGMModule(id: "king-activity", stage: .endgame, title: "King activity", minutes: 12,
                      summary: "In the endgame the king becomes a fighting piece. Activate it safely.",
                      ideas: ["King reaches the centre before the pawns decide", "Check whether the king can be cut off", "Material is less important than king position"],
                      drill: "Play five king-and-pawn endings starting with the worst king position.",
                      checkpoint: "Your king is central once queens leave the board."),
        ChessGMModule(id: "rook-endings", stage: .endgame, title: "Rook endings", minutes: 25,
                      summary: "The most common endgame. Cut off the king, activate the rook, and push pawns.",
                      ideas: ["Rook behind the passed pawn", "Fifth-rank cutoff for the attacking rook", "Know when a rook ending is drawn"],
                      drill: "Study ten positions of the Lucena and Philidor type.",
                      checkpoint: "You know the drawing and winning setups by heart."),
        ChessGMModule(id: "minor-endings", stage: .endgame, title: "Minor piece endings", minutes: 22,
                      summary: "Bishop versus knight, same-colour bishops, and bad bishop scenarios.",
                      ideas: ["Bishop is better in open positions with pawns on both wings", "Knight is better in blocked positions", "Same-colour bishop endings are often drawish"],
                      drill: "Play four minor-piece endings from a known theoretical position.",
                      checkpoint: "You can explain which minor piece you want to keep."),
        ChessGMModule(id: "pawn-races", stage: .endgame, title: "Pawn races", minutes: 16,
                      summary: "Count tempi before pushing. A race won by one tempo is still won.",
                      ideas: ["Count the queening squares for both sides", "Watch for checks that stop the pawn", "A outside passed pawn pulls the enemy king away"],
                      drill: "Solve twelve pawn-race positions by counting first, moving second.",
                      checkpoint: "You count before every pawn push in a race."),
        ChessGMModule(id: "tablebase-basics", stage: .endgame, title: "Tablebase basics", minutes: 18,
                      summary: "Know which reduced endings are won, drawn, or lost before you reach them.",
                      ideas: ["King and pawn against king patterns", "Rook pawn and wrong bishop exceptions", "Use tablebases after analysis, not during calculation"],
                      drill: "Build a short list of five reduced endings you keep misplaying.",
                      checkpoint: "You recognise the wrong rook pawn and wrong bishop instantly."),

        ChessGMModule(id: "visualization", stage: .calculation, title: "Visualization", minutes: 20,
                      summary: "Hold a position in your head and move pieces without touching them.",
                      ideas: ["Start with one line, then add branches", "Name squares, not just piece shapes", "Close your eyes and replay a short game"],
                      drill: "Visualise a ten-move line from a game you know, then verify it.",
                      checkpoint: "You can replay a ten-move sequence from memory."),
        ChessGMModule(id: "blunder-check", stage: .calculation, title: "Blunder check", minutes: 12,
                      summary: "A fixed final scan before you move: checks, captures, threats, and loose pieces.",
                      ideas: ["Ask what my opponent plays if I make this move", "Look for hanging pieces on both sides", "Reject the move if the answer is an immediate loss"],
                      drill: "Use the scan in ten games, even when the move feels obvious.",
                      checkpoint: "Simple one-move blunders disappear from your games."),
        ChessGMModule(id: "forcing-tree", stage: .calculation, title: "Forcing trees", minutes: 22,
                      summary: "Build a move tree of checks, captures, and threats before going deeper.",
                      ideas: ["Write each branch and its evaluation", "Only go quiet when the forcing line settles", "Compare branch endings, not intermediate positions"],
                      drill: "Draw a full forcing tree for five tactical positions.",
                      checkpoint: "Your calculation has branches instead of a single hope line."),
        ChessGMModule(id: "depth-management", stage: .calculation, title: "Depth management", minutes: 18,
                      summary: "Calculate as deep as the position demands, not as deep as time allows.",
                      ideas: ["Sharp positions need more depth", "Simple positions need accurate evaluation", "Spend time where the game is decided"],
                      drill: "Review a game and mark where you spent too little time.",
                      checkpoint: "Your time matches the critical moments."),
        ChessGMModule(id: "time-management", stage: .calculation, title: "Clock discipline", minutes: 14,
                      summary: "Use the clock to protect decisions, not to escape them.",
                      ideas: ["Budget more time in the opening when a plan is unclear", "Never spend five minutes on a forced recapture", "Leave a small reserve for the first critical middlegame moment"],
                      drill: "Play three games with a written time plan and compare it to reality.",
                      checkpoint: "You reach move 30 with time to think."),

        ChessGMModule(id: "deliberate-practice", stage: .training, title: "Deliberate practice", minutes: 20,
                      summary: "Work at the edge of your ability, get feedback, and repeat until it is automatic.",
                      ideas: ["One theme per session", "Stop when you stop learning", "Track accuracy, not just minutes"],
                      drill: "Plan five sessions with one measurable goal each.",
                      checkpoint: "Every session has a defined outcome."),
        ChessGMModule(id: "spaced-review", stage: .training, title: "Spaced review", minutes: 15,
                      summary: "Review mistakes after a day, a week, and a month so patterns stick.",
                      ideas: ["A missed puzzle is a lesson, not a score", "Rewrite the reason in your own words", "Keep the review list short enough to finish"],
                      drill: "Rebuild your ten worst puzzles from memory once a week.",
                      checkpoint: "Old mistakes stop repeating."),
        ChessGMModule(id: "model-games", stage: .training, title: "Model games", minutes: 25,
                      summary: "Copy how masters handle the structures you play, then borrow their plans.",
                      ideas: ["Pick games in your own openings", "Guess each move before reading it", "Write the plan in one sentence after the game"],
                      drill: "Annotate one master game by hand each week.",
                      checkpoint: "You can name a model game for your main structure."),
        ChessGMModule(id: "annotation", stage: .training, title: "Annotate your games", minutes: 20,
                      summary: "Write your own moves, thoughts, and evaluations before asking an engine.",
                      ideas: ["Mark the turning point you felt at the board", "State the plan you intended for each move", "Compare your story with the engine afterwards"],
                      drill: "Annotate two own games with no engine, then check them.",
                      checkpoint: "You can find your own decisive mistake without help."),
        ChessGMModule(id: "engine-discipline", stage: .training, title: "Engine discipline", minutes: 18,
                      summary: "Use Stockfish as a microscope after you decide, not as a substitute for deciding.",
                      ideas: ["Guess first, then check", "Study one turning point deeply instead of every move", "Use Maia for human-like sparring and Stockfish for truth"],
                      drill: "Analyse one game with your own notes, then verify with an engine file.",
                      checkpoint: "Engine work changes your next game's plan."),
        ChessGMModule(id: "match-routine", stage: .training, title: "Match routine", minutes: 22,
                      summary: "A repeatable pre-game, in-game, and post-game loop turns practice into rating.",
                      ideas: ["Prep two opponent ideas and one own plan", "During the game, check threats and time", "After the game, write one thing to keep and one to fix"],
                      drill: "Run the same routine for five games and log the results.",
                      checkpoint: "Your games feel like one planned session instead of five random ones.")
    ]

    static func modules(for stage: ChessGMStage) -> [ChessGMModule] {
        modules.filter { $0.stage == stage }
    }
}

struct ChessGMPathView: View {
    @EnvironmentObject private var store: ChessSaveStore

    @State private var stage: ChessGMStage = .foundations
    @State private var showCompleted: Bool = false

    private var modules: [ChessGMModule] {
        ChessGMData.modules(for: stage).filter { showCompleted || !isDone($0) }
    }

    private var completedCount: Int {
        ChessGMData.modules.filter { isDone($0) }.count
    }

    private var targetNote: String {
        let elo = store.state.elo
        if elo < 1200 { return "First target: stop losing to one-move threats and finish development." }
        if elo < 1600 { return "First target: tactic patterns and simple endgames." }
        if elo < 2000 { return "First target: plans by pawn structure and calculation discipline." }
        if elo < 2400 { return "First target: opening preparation and endgame precision." }
        return "First target: convert small advantages and manage your preparation."
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Label("GM Path", systemImage: "figure.walk")
                    .font(.headline)
                    .foregroundColor(RahhStyle.accent)
                Text(targetNote)
                    .font(.caption)
                    .foregroundColor(.secondary)
                HStack {
                    Text("\(completedCount) / \(ChessGMData.modules.count) modules")
                        .font(.caption2.monospacedDigit())
                        .foregroundColor(.secondary)
                    Spacer()
                    Button(showCompleted ? "Hide done" : "Show done") { showCompleted.toggle() }
                        .font(.caption2)
                        .buttonStyle(.plain)
                }
                ProgressView(value: Double(completedCount), total: Double(ChessGMData.modules.count))
                    .tint(RahhStyle.accent)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(ChessGMStage.allCases) { option in
                        Button(action: { stage = option }) {
                            HStack(spacing: 5) {
                                Image(systemName: option.icon)
                                Text(option.title)
                            }
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .rahhPanel()
                            .foregroundColor(stage == option ? RahhStyle.accent : .secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            ForEach(modules) { module in
                moduleCard(module)
            }

            if modules.isEmpty {
                Text("Everything in this stage is done. Pick another stage.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            }
        }
    }

    private func moduleCard(_ module: ChessGMModule) -> some View {
        let done = isDone(module)
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: done ? "checkmark.square.fill" : "square")
                    .foregroundColor(done ? RahhStyle.mint : .secondary)
                    .onTapGesture { toggle(module) }
                VStack(alignment: .leading, spacing: 4) {
                    Text(module.title)
                        .font(.subheadline.weight(.bold))
                        .strikethrough(done)
                    Text("\(module.minutes) min · \(module.stage.title)")
                        .font(.caption2.monospacedDigit())
                        .foregroundColor(.secondary)
                }
                Spacer(minLength: 0)
            }

            Text(module.summary)
                .font(.caption)
                .foregroundColor(.secondary)

            VStack(alignment: .leading, spacing: 4) {
                ForEach(module.ideas, id: \.self) { idea in
                    HStack(alignment: .top, spacing: 6) {
                        Text("-")
                            .foregroundColor(RahhStyle.accent)
                        Text(idea)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Spacer(minLength: 0)
                    }
                }
            }

            HStack(alignment: .top, spacing: 6) {
                Text("DRILL")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(RahhStyle.accent)
                Text(module.drill)
                    .font(.caption2)
                    .foregroundColor(.primary)
            }

            HStack(alignment: .top, spacing: 6) {
                Text("CHECK")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(RahhStyle.mint)
                Text(module.checkpoint)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .rahhPanel()
    }

    private func isDone(_ module: ChessGMModule) -> Bool {
        store.state.completedGMModules.contains(module.id)
    }

    private func toggle(_ module: ChessGMModule) {
        if let index = store.state.completedGMModules.firstIndex(of: module.id) {
            store.state.completedGMModules.remove(at: index)
        } else {
            store.state.completedGMModules.append(module.id)
        }
        store.save()
    }
}

enum ChessEndgameTheme: String, CaseIterable, Identifiable {
    case kingPawn
    case rook
    case minor
    case queen
    case pawnRace
    case technique
    case fortress
    case tablebase

    var id: String { rawValue }

    var title: String {
        switch self {
        case .kingPawn: return "King & Pawn"
        case .rook: return "Rook Endings"
        case .minor: return "Minor Pieces"
        case .queen: return "Queen Endings"
        case .pawnRace: return "Pawn Races"
        case .technique: return "Technique"
        case .fortress: return "Fortress & Draw"
        case .tablebase: return "Tablebase"
        }
    }

    var icon: String {
        switch self {
        case .kingPawn: return "crown"
        case .rook: return "shield.fill"
        case .minor: return "square.grid.2x2.fill"
        case .queen: return "sparkles"
        case .pawnRace: return "bolt.fill"
        case .technique: return "target"
        case .fortress: return "lock.fill"
        case .tablebase: return "square.grid.3x3.fill"
        }
    }

    var color: Color {
        switch self {
        case .kingPawn: return .blue
        case .rook: return .green
        case .minor: return .orange
        case .queen: return RahhStyle.accent
        case .pawnRace: return .red
        case .technique: return .teal
        case .fortress: return .indigo
        case .tablebase: return .pink
        }
    }

    var focus: String {
        switch self {
        case .kingPawn: return "Count squares, take the opposition, and use the king as an attacking piece."
        case .rook: return "The most common ending. Activate the rook, cut the king, and know the drawn setups."
        case .minor: return "Bishop or knight: the pawn structure decides which one you want to keep."
        case .queen: return "Check first, keep the king safe, and know when a queen trade wins."
        case .pawnRace: return "Count tempi before pushing. A race won by one tempo is still won."
        case .technique: return "Convert small advantages with king activity, trades, and two weaknesses."
        case .fortress: return "Know when to defend a fortress and when to break one."
        case .tablebase: return "Recognize reduced endings before you reach them."
        }
    }
}

struct ChessEndgameCase: Identifiable, Hashable {
    let id: String
    let title: String
    let theme: ChessEndgameTheme
    let trigger: String
    let shape: String
    let plan: String
    let candidates: [String]
    let drill: String
    let trap: String
}

extension ChessLabData {
    static let endgameCases: [ChessEndgameCase] = [
        ChessEndgameCase(id: "opposition", title: "Direct Opposition", theme: .kingPawn,
                         trigger: "Kings face each other with one square between them.",
                         shape: "Whoever moves second controls the key squares in a pawn ending.",
                         plan: "Take the opposition with the king, then step around it to escort or stop the pawn.",
                         candidates: ["Kd5 or Kd4 to face the king", "Keep the pawn on its square", "Wait with the king if you already have it", "Calculate whose move it is after each trade"],
                         drill: "Solve twelve king-and-pawn positions by naming who has the opposition first.",
                         trap: "Pushing the pawn too early can throw away the opposition."),
        ChessEndgameCase(id: "distant-opposition", title: "Distant Opposition", theme: .kingPawn,
                         trigger: "Kings are separated by several squares on the same rank or file.",
                         shape: "The opposition still works at a distance, but tempo moves matter.",
                         plan: "Use king moves on the same line to keep the distant opposition, then convert it into direct opposition at the right moment.",
                         candidates: ["Kd5 facing Kd7", "Kc4 facing Kc6", "Zigzag only when it preserves the opposition", "Counttempo before pushing"],
                         drill: "Practice five distant-opposition positions with a strict no-pawn-push rule.",
                         trap: "A diagonal king move can lose the opposition even though it looks active."),
        ChessEndgameCase(id: "triangulation", title: "Triangulation", theme: .kingPawn,
                         trigger: "You need to give the move to the opponent without changing the position.",
                         shape: "A three-move king triangle loses a tempo at the right time.",
                         plan: "Move around a triangle so the same position returns with the opponent to move, forcing zugzwang.",
                         candidates: ["Kb4-Kc4-Kd4", "Wait with the king", "Avoid unnecessary pawn moves", "Use zugzwang to win the opposition"],
                         drill: "Solve ten triangulation studies and name the target position before moving.",
                         trap: "Triangulation fails if the opponent has a free waiting pawn move."),
        ChessEndgameCase(id: "outside-passer-king", title: "Outside Passed Pawn", theme: .kingPawn,
                         trigger: "One side has a passed pawn far from the enemy king.",
                         shape: "The passer pulls the king away and creates a second weakness.",
                         plan: "Advance the outside passer only far enough to distract, then break through on the other side with your king.",
                         candidates: ["Push the a- or h-pawn", "King toward the weaker side", "Trade the last blocking piece", "Calculate the tempo count"],
                         drill: "Play five king-and-pawn endings where the outside passer is the only advantage.",
                         trap: "Pushing the passer too far can make it easy to stop and leave the king behind."),
        ChessEndgameCase(id: "king-pawn-breakthrough", title: "Pawn Breakthrough", theme: .kingPawn,
                         trigger: "Pawns are blocked but a sacrifice can create a passer.",
                         shape: "A pawn sacrifice clears a path for another pawn to queen.",
                         plan: "Look for a pawn that can be pushed to draw the defender away, then push the pawn behind it.",
                         candidates: ["b5-b6 then c5-c6", "a4-a5 to deflect", "Sacrifice one pawn to free another", "Count the queen squares"],
                         drill: "Solve ten breakthrough positions by writing the final queening square first.",
                         trap: "A breakthrough that gives check to the wrong king shape is still a loss."),

        ChessEndgameCase(id: "lucena", title: "Lucena Position", theme: .rook,
                         trigger: "Rook and pawn against rook with the pawn on the seventh rank.",
                         shape: "The winning bridge cuts off the defender and shields the king.",
                         plan: "Build the bridge with your rook on the fourth rank, then escort the pawn off the seventh.",
                         candidates: ["Rook to the fourth rank", "King to the queening square side", "Bridge then advance the pawn", "Avoid stalemate tricks"],
                         drill: "Set up the Lucena position ten times and reach the bridge from memory.",
                         trap: "Pushing the pawn before building the bridge lets the defender draw."),
        ChessEndgameCase(id: "philidor", title: "Philidor Position", theme: .rook,
                         trigger: "Defending rook and pawn against rook with the defender to move.",
                         shape: "The rook cuts the king off on the third rank and waits.",
                         plan: "Keep the rook on the third rank, do not check, and wait until the pawn advances before switching to the back rank.",
                         candidates: ["Rf3 or Rg3", "King behind the pawn", "No premature checks", "Back-rank draw once the pawn moves"],
                         drill: "Defend the Philidor position against a training partner ten times.",
                         trap: "Checking from behind lifts the blockade and lets the attacking king advance."),
        ChessEndgameCase(id: "rook-behind-passer", title: "Rook Behind the Passer", theme: .rook,
                         trigger: "A passed pawn needs support as it advances.",
                         shape: "A rook behind the pawn is more useful than a rook in front of it.",
                         plan: "Place the rook behind the passed pawn, advance the pawn step by step, and activate the king once the rook is fixed.",
                         candidates: ["Ra1 behind the a-pawn", "Rd1 behind the d-pawn", "King in front of the pawn", "Trade when the ending simplifies"],
                         drill: "Practice ten rook endings where your only plan is rook behind passer.",
                         trap: "Putting the rook in front blocks your own pawn."),
        ChessEndgameCase(id: "rook-cutoff", title: "Fifth-Rank Cutoff", theme: .rook,
                         trigger: "The enemy king is on a file away from your passed pawn.",
                         shape: "A rook on the fifth rank prevents the king from reaching the pawn.",
                         plan: "Cut the king off horizontally, activate your own king, then push the passer under protection.",
                         candidates: ["Ra5 or Rh5", "King to the center", "Double rooks if needed", "Push only when the king cannot enter"],
                         drill: "From five rook endings, find the cutoff square before choosing a rook move.",
                         trap: "A cutoff that can be broken by a king step loses its value."),
        ChessEndgameCase(id: "rook-vs-minor", title: "Rook Against Minor Piece", theme: .rook,
                         trigger: "You have a rook against a bishop or knight with pawns on the board.",
                         shape: "The rook wins when pawns are spread and can be attacked on both wings.",
                         plan: "Create a second weakness, avoid exchanging into a blocked position, and use the rook to pick off pawns.",
                         candidates: ["Attack pawns on both wings", "Keep the rook active", "Force the minor piece to defend", "Trade only if the pawn ending wins"],
                         drill: "Review five rook-versus-minor games and mark the second weakness.",
                         trap: "A rook is not automatically winning if all pawns are locked on one wing."),

        ChessEndgameCase(id: "bad-bishop-ending", title: "Fix the Bad Bishop", theme: .minor,
                         trigger: "Your bishop is blocked by pawns on its own color.",
                         shape: "A bad bishop makes the whole ending hard to play.",
                         plan: "Move the blocking pawns to the opposite color or trade the bishop for a knight when the structure cannot change.",
                         candidates: ["Push the blocking pawn", "Trade bishop for knight", "Reroute through a long diagonal", "Place pawns on the opposite color"],
                         drill: "Find the worst piece in ten minor-piece endings before moving.",
                         trap: "Saving a bad bishop with slow moves can cost more than trading it."),
        ChessEndgameCase(id: "bishop-vs-knight-open", title: "Bishop in Open Endings", theme: .minor,
                         trigger: "Pawns are on both wings and lines are open.",
                         shape: "The bishop's long range beats the knight when the board opens.",
                         plan: "Open lines, play on both wings, and force the knight to defend pawns it cannot reach quickly.",
                         candidates: ["Pawn breaks on both wings", "Bishop on a long diagonal", "Trade queens if ahead", "Target pawns on the bishop's color"],
                         drill: "Play four open minor-piece endings and compare bishop activity each game.",
                         trap: "Keeping the board closed can make the bishop worse than the knight."),
        ChessEndgameCase(id: "knight-vs-bishop-blocked", title: "Knight in Blocked Endings", theme: .minor,
                         trigger: "Pawns are locked and the position is cramped.",
                         shape: "The knight's hopping is more useful than a blocked bishop.",
                         plan: "Block lines, use outposts, and target weak pawns the bishop cannot reach.",
                         candidates: ["Fix pawns on one color", "Knight to an outpost", "Attack from both wings", "Avoid opening the board"],
                         drill: "Compare knight and bishop activity in five locked structures.",
                         trap: "Trading into a blocked ending with a bishop can be a losing decision."),
        ChessEndgameCase(id: "same-color-bishops", title: "Same-Color Bishops", theme: .minor,
                         trigger: "Both sides have bishops moving on the same color complex.",
                         shape: "These endings are often drawn unless you have a clear extra pawn or better king.",
                         plan: "Create a second weakness, improve the king, and only trade when the remaining pawn ending is winning.",
                         candidates: ["Activate the king", "Target pawns on the bishop color", "Create an outside passer", "Trade bishops only if winning"],
                         drill: "Study five same-color bishop endings and write the drawing resource each time.",
                         trap: "Material alone rarely wins with same-color bishops."),
        ChessEndgameCase(id: "wrong-rook-pawn-bishop", title: "Wrong Rook Pawn and Bishop", theme: .minor,
                         trigger: "You have a rook pawn and a bishop that does not control the queening square.",
                         shape: "The defending king can reach the corner and draw even with extra material.",
                         plan: "Check the bishop color before pushing. If it is the wrong bishop, look for another plan or trade differently.",
                         candidates: ["Verify the queening square color", "Avoid needless pawn pushes", "Use the king to cut off the defender", "Know the drawing corner"],
                         drill: "Test both rook-pawn endings from a tablebase position until the drawing pattern is automatic.",
                         trap: "Pushing the rook pawn is a common way to throw away a win."),

        ChessEndgameCase(id: "queen-vs-pawn", title: "Queen Against Advanced Pawn", theme: .queen,
                         trigger: "The opponent has a pawn close to queening and you have a queen.",
                         shape: "Checks and king approach matter more than material.",
                         plan: "Check from a safe distance, bring the king closer, and stop the pawn before it reaches the seventh with support.",
                         candidates: ["Qe4 or Qd3 checks", "King toward the pawn", "Cut off the pawn's support", "Avoid stalemate"],
                         drill: "Solve ten queen-versus-pawn positions with a move limit.",
                         trap: "A careless check can let the pawn queen with check."),
        ChessEndgameCase(id: "queen-king-safety", title: "Queen Ending King Safety", theme: .queen,
                         trigger: "Both sides have queens and exposed kings.",
                         shape: "Perpetual checks are always nearby.",
                         plan: "Keep your king behind pawns, trade queens only when the pawn ending is won, and check only when it gains something.",
                         candidates: ["Pawn shield for the king", "Queen checks with a purpose", "Trade into a winning pawn ending", "Avoid useless perpetual checks"],
                         drill: "Review five queen endings and mark every forcing perpetual resource.",
                         trap: "Trading queens without calculating the pawn ending can lose the win."),
        ChessEndgameCase(id: "queen-trade-conversion", title: "Trade Queens into a Win", theme: .queen,
                         trigger: "You are up material or own a protected passer in a queen ending.",
                         shape: "The queen trade converts an advantage into a calculable ending.",
                         plan: "Force the trade when your king is active and the remaining pawn structure favors you.",
                         candidates: ["Offer a queen trade", "Keep the passed pawn", "Activate the king first", "Calculate the pawn race"],
                         drill: "From ten queen endings, decide whether the queen trade wins or draws.",
                         trap: "Trading queens with a passive king can turn a win into a draw."),

        ChessEndgameCase(id: "count-tempo-race", title: "Count the Race", theme: .pawnRace,
                         trigger: "Both sides have passed pawns running toward promotion.",
                         shape: "The winner is decided by tempo count, not by pawn value.",
                         plan: "Count how many moves each pawn needs, include checks, then choose the pawn that queens first or with check.",
                         candidates: ["Push the faster pawn", "Use a check to gain a tempo", "Block the enemy pawn with a piece", "King support if time allows"],
                         drill: "Solve twelve pawn races by writing both counts before your first move.",
                         trap: "Queening first still loses if the opponent queens with check."),
        ChessEndgameCase(id: "passed-pawn-check", title: "Check to Gain a Tempo", theme: .pawnRace,
                         trigger: "Your pawn is one move from promoting but the enemy pawn is close too.",
                         shape: "A check can stop the enemy king while keeping your pawn alive.",
                         plan: "Find a check that forces the king away from the queening square, then promote on the next move.",
                         candidates: ["Queen check on the file", "Rook check from behind", "Bishop check on the diagonal", "Avoid blocking your own pawn"],
                         drill: "Solve ten positions where the only winning move is a check before promotion.",
                         trap: "A check that lets the enemy pawn promote immediately is useless."),
        ChessEndgameCase(id: "connected-passers", title: "Connected Passed Pawns", theme: .pawnRace,
                         trigger: "Two adjacent passed pawns advance together.",
                         shape: "Connected passers protect each other and can force promotion.",
                         plan: "Push the front pawn only when it is supported, then use the second pawn to escort it to the eighth rank.",
                         candidates: ["Advance the leading pawn", "Keep pawns side by side", "King in front", "Trade pieces to remove blockers"],
                         drill: "Practice ten connected-passer endings against a defender with a rook.",
                         trap: "Splitting connected passers makes both easy to stop."),
        ChessEndgameCase(id: "rook-pawn-race", title: "Pawn Race With Rooks", theme: .pawnRace,
                         trigger: "Rooks are present and both sides have passers.",
                         shape: "Checks, rook sacrifices, and back-rank tricks change the count.",
                         plan: "Calculate the pure race first, then add every check your rook can give without losing support of its own pawn.",
                         candidates: ["Rook behind the passer", "Check to gain a move", "Sacrifice the rook to stop a pawn", "King shelter from checks"],
                         drill: "Solve ten rook-and-pawn races with a written check list.",
                         trap: "A rook check that abandons your passer can lose the race."),

        ChessEndgameCase(id: "activate-king", title: "Activate the King", theme: .technique,
                         trigger: "Pieces have come off and the king has no immediate danger.",
                         shape: "In the endgame the king is a fighting piece.",
                         plan: "Walk the king to the center before pushing pawns or forcing trades.",
                         candidates: ["Kd4 or Ke4", "King toward the passed pawn", "Avoid edge squares", "Check whether the king can be cut off"],
                         drill: "Play five endings starting with your king in the worst possible position.",
                         trap: "A centralized king that walks into a rook check loses the tempo."),
        ChessEndgameCase(id: "trade-pieces-not-pawns", title: "Trade Pieces, Not Pawns", theme: .technique,
                         trigger: "You are up material or have a better structure.",
                         shape: "Pieces can be traded; pawns are the winning material.",
                         plan: "Remove the opponent's active pieces while keeping the pawns that create your advantage.",
                         candidates: ["Trade queens or the active rook", "Keep the passed pawn", "Trade the defender of a weak pawn", "Activate the king before the last trade"],
                         drill: "From ten positions, list the piece you trade and the pawn you must keep.",
                         trap: "Trading pawns can erase a winning edge even while pieces come off."),
        ChessEndgameCase(id: "two-weaknesses", title: "Create Two Weaknesses", theme: .technique,
                         trigger: "The opponent can defend one target comfortably.",
                         shape: "Two weaknesses stretch the defense until something falls.",
                         plan: "Fix one weakness, then open a second front on the opposite wing with a pawn break or rook invasion.",
                         candidates: ["Fix a pawn with a4 or h4", "Open a file on the other wing", "Trade the defender", "Bring the king to the decisive side"],
                         drill: "Review five winning endings and name the moment the second weakness appeared.",
                         trap: "Attacking the same weakness twice is not two weaknesses."),
        ChessEndgameCase(id: "endgame-zugzwang", title: "Endgame Zugzwang", theme: .technique,
                         trigger: "The opponent would be fine if it were not their turn.",
                         shape: "Every move makes something worse, including king and pawn moves.",
                         plan: "Bring the position to a waiting-move balance, then give the move to the opponent with triangulation or a tempo move.",
                         candidates: ["Triangulate with the king", "Make a useful pawn waiting move", "Keep a rook on a waiting square", "Avoid giving a free tempo"],
                         drill: "Solve ten zugzwang endings and name the move you want the opponent to make.",
                         trap: "A zugzwang plan fails if you run out of safe waiting moves first."),
        ChessEndgameCase(id: "convert-extra-pawn", title: "Convert One Extra Pawn", theme: .technique,
                         trigger: "You are up a single pawn with limited material.",
                         shape: "The extra pawn must become a passer or draw the enemy king away.",
                         plan: "Activate the king, create a passed pawn, trade pieces, and only push when the opposition is favorable.",
                         candidates: ["King to the center", "Create a passed pawn", "Trade the defender", "Calculate the opposition"],
                         drill: "Play ten one-pawn endings from a tablebase starting position.",
                         trap: "One extra pawn is not a win if all pawns are locked and the king is passive."),

        ChessEndgameCase(id: "fortress-bishop-pawns", title: "Bishop Fortress", theme: .fortress,
                         trigger: "The defender has a bishop and pawns on the right color complex.",
                         shape: "A fortress holds even when material is lower.",
                         plan: "Keep the bishop on the fortress diagonal, avoid pawn moves that open a second route, and wait.",
                         candidates: ["Bishop on the key diagonal", "Pawns on one color", "King inside the safe zone", "No unnecessary pawn pushes"],
                         drill: "Defend five fortress positions and identify the move that would break them.",
                         trap: "One pawn move on the wrong wing can destroy the fortress."),
        ChessEndgameCase(id: "rook-fortress", title: "Rook Fortress", theme: .fortress,
                         trigger: "A rook and king can build an impenetrable back-rank wall.",
                         shape: "The attacker cannot make progress without breaking the wall.",
                         plan: "Keep the rook on the rank that blocks the king, watch for zugzwang, and trade only if the fortress holds.",
                         candidates: ["Rook on the back rank", "King protected by pawns", "Avoid checking unnecessarily", "Hold the same setup"],
                         drill: "Study five fortress draws and write the attacker's only penetration attempt.",
                         trap: "A forced zugzwang can break even a perfect-looking fortress."),
        ChessEndgameCase(id: "stalemate-resource", title: "Stalemate Resource", theme: .fortress,
                         trigger: "You are losing but can reach a position with no legal moves.",
                         shape: "Stalemate is a defensive resource, not an accident.",
                         plan: "Look for a move that removes your last legal move while leaving the opponent unable to capture the key piece.",
                         candidates: ["Pawn to the last safe square", "Rook or queen sacrifice", "King to a corner", "Block with the last piece"],
                         drill: "Solve ten stalemate studies before using them in games.",
                         trap: "The opponent can decline the sacrifice if another legal move remains."),

        ChessEndgameCase(id: "king-pawn-tablebase", title: "King and Pawn Tablebase", theme: .tablebase,
                         trigger: "Only kings and a few pawns remain.",
                         shape: "Small errors change a win into a draw instantly.",
                         plan: "Know the key square, the opposition, and the rook-pawn exception before you reach the position.",
                         candidates: ["Key square in front of the pawn", "Opposition count", "Capture the defender's pawn", "Avoid the wrong corner"],
                         drill: "Build a list of five king-and-pawn positions you keep misplaying.",
                         trap: "Pushing the pawn from the wrong square can turn a win into a draw."),
        ChessEndgameCase(id: "rook-pawn-exceptions", title: "Rook Pawn Exceptions", theme: .tablebase,
                         trigger: "The only pawn is an a- or h-pawn.",
                         shape: "The defending king can reach the corner and hold many positions.",
                         plan: "Check whether the attacking bishop controls the promotion square and whether the defending king can enter the corner.",
                         candidates: ["Verify bishop color", "King path to the corner", "Avoid premature pawn pushes", "Know the drawn setup"],
                         drill: "Test both colored bishop versions from a tablebase until the pattern is clear.",
                         trap: "Extra material does not win with the wrong rook pawn and bishop."),
        ChessEndgameCase(id: "reduced-material-checklist", title: "Reduced Material Checklist", theme: .tablebase,
                         trigger: "Only a handful of pieces remain and the result is unclear.",
                         shape: "A short checklist prevents wasting time in a won or drawn position.",
                         plan: "Check material, king activity, passed pawns, opposition, and known tablebase exceptions before choosing a move.",
                         candidates: ["Material count", "King distance to the action", "Pawn race count", "Known drawing pattern"],
                         drill: "Use the checklist on ten reduced endings and compare with an engine or tablebase.",
                         trap: "Assuming a position is won because of material alone is the most common error.")
    ]
}

struct ChessEndgameDetailView: View {
    let ending: ChessEndgameCase

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Image(systemName: ending.theme.icon)
                            .foregroundColor(ending.theme.color)
                        Text(ending.theme.title)
                            .font(.caption.weight(.bold))
                            .foregroundColor(ending.theme.color)
                    }
                    Text(ending.title)
                        .font(.title3.weight(.bold))
                    Text(ending.trigger)
                        .font(.caption.monospaced().weight(.semibold))
                        .foregroundColor(.accentColor)
                    Text(ending.shape)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                endgameBlock(title: "Position Read", icon: "eye.fill", color: .blue, lines: [ending.shape])
                endgameBlock(title: "Main Plan", icon: "target", color: .green, lines: [ending.plan])
                endgameBlock(title: "Candidate Moves", icon: "arrow.branch", color: RahhStyle.accent, lines: ending.candidates)
                endgameBlock(title: "Drill", icon: "repeat", color: .orange, lines: [ending.drill])
                endgameBlock(title: "Trap to Avoid", icon: "exclamationmark.triangle.fill", color: .red, lines: [ending.trap])
            }
            .padding()
        }
        .navigationTitle(ending.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func endgameBlock(title: String, icon: String, color: Color, lines: [String]) -> some View {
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
    }
}

struct ChessOpeningCounter: Identifiable, Hashable {
    let id: String
    let openingID: String
    let title: String
    let lines: [String]
    let idea: String
    let warning: String
}

extension ChessLabData {
    static let openingCounters: [ChessOpeningCounter] = [
        ChessOpeningCounter(id: "italian-counter", openingID: "italian", title: "Italian counters",
                            lines: ["Giuoco Pianissimo: 3...Bc5 4.c3 d6 5.d3 Nf6 6.O-O", "Two Knights: 3...Nf6 4.Ng5 d5 5.exd5 Na5", "Hungarian: 3...Be7 4.O-O Nf6 5.Nc3 d6"],
                            idea: "Challenge e4 and develop before chasing f7.",
                            warning: "Do not play ...d6 and ...Nf6 and then forget ...d5 or castling."),
        ChessOpeningCounter(id: "ruy-counter", openingID: "ruy-lopez", title: "Ruy Lopez defenses",
                            lines: ["Berlin: 3...Nf6 4.O-O Nxe4 5.d4 Nd6 6.Bxc6 dxc6", "Morphy: 3...a6 4.Ba4 Nf6 5.O-O Be7 6.Re1 b5", "Steinitz: 3...d6 4.c3 Nd7 5.d4 g6"],
                            idea: "Choose between the solid Berlin and the flexible Morphy.",
                            warning: "After ...a6 Ba4, do not trade the bishop unless the structure helps."),
        ChessOpeningCounter(id: "scotch-counter", openingID: "scotch", title: "Scotch counters",
                            lines: ["Main: 3...exd4 4.Nxd4 Nf6 5.Nc3 Bb4", "Gambit: 3...Nf6 4.Nxc6 bxc6 5.e5", "Open center favors activity over pawn grabbing"],
                            idea: "Open the center and develop with tempo.",
                            warning: "Do not grab a pawn with ...Nxd4 if c3 traps the knight."),
        ChessOpeningCounter(id: "petroff-counter", openingID: "petroff", title: "Petroff counters",
                            lines: ["Main: 3.Nxe5 d6 4.Nf3 Nxe4 5.d4", "Stafford: 3...Nc6 4.Nxc6 dxc6", "If White plays d3, develop and fight for d4"],
                            idea: "Mirror the e4 pressure and simplify cleanly.",
                            warning: "Taking on e4 without the d4 follow-up can lose time."),
        ChessOpeningCounter(id: "najdorf-counter", openingID: "sicilian-najdorf", title: "Najdorf counterlines",
                            lines: ["English Attack: 6.Be3 e6 7.Qd2 b5 8.f3", "6.Bg5 e6 7.f4 Qb6", "6.Be2 e6 7.O-O Be7"],
                            idea: "Use ...e5 or ...b5 according to White's setup.",
                            warning: "Do not push ...b5 before checking what White's queen and bishop are doing."),
        ChessOpeningCounter(id: "dragon-counter", openingID: "sicilian-dragon", title: "Dragon counterlines",
                            lines: ["Yugoslav: 6.Be3 Bg7 7.f3 O-O 8.Qd2 Nc6 9.O-O-O", "Classical: 6.Be2 Bg7 7.O-O", "If White stops long castling, play the normal Dragon"],
                            idea: "Race on the c-file while covering g6 and d6.",
                            warning: "...h5 is premature if White has not committed to h4."),
        ChessOpeningCounter(id: "sveshnikov-counter", openingID: "sicilian-sveshnikov", title: "Sveshnikov counters",
                            lines: ["Main: 6.Ndb5 d6 7.Bg5 a6 8.Na3 b5", "If Nd5, know the ...Nxd5 tactic", "Castle once the center is stable"],
                            idea: "Accept the weak d5 square but fight for the center.",
                            warning: "Do not allow Bg5xf6 followed by Nd5 without a response."),
        ChessOpeningCounter(id: "french-counter", openingID: "french", title: "French counterlines",
                            lines: ["Advance: 3.e5 c5 4.c3 Nc6 5.Nf3 Qb6", "Exchange: 3.Nc3 dxe4 4.Nxe4 Nd7", "Winawer: 3.Nc3 Bb4 4.e5 c5"],
                            idea: "Hit the d4 base with ...c5 and free the bad bishop.",
                            warning: "...e6 before ...Bf5 traps the light-squared bishop."),
        ChessOpeningCounter(id: "caro-counter", openingID: "caro-kann", title: "Caro-Kann counters",
                            lines: ["Classical: 3.Nc3 dxe4 4.Nxe4 Bf5 5.Ng3 Bg6", "Advance: 3.e5 Bf5 4.Nf3 e6 5.Be2 c5", "Panov: 3.c4 dxc4 4.Nf3"],
                            idea: "Develop the light bishop before ...e6 and hit d4 with ...c5.",
                            warning: "Trapping your own bishop with ...e6 first wastes the opening."),
        ChessOpeningCounter(id: "pirc-counter", openingID: "pirc", title: "Pirc counterlines",
                            lines: ["Austrian: 4.f4 Bg7 5.Nf3 O-O", "Classical: 4.Be3 Bg7 5.Qd2 O-O 6.O-O-O", "Against 150, prepare ...c6 and ...b5"],
                            idea: "Let White build, then strike with ...e5 or ...c5.",
                            warning: "Do not strike before development is complete."),
        ChessOpeningCounter(id: "alekhine-counter", openingID: "alekhine", title: "Alekhine counterlines",
                            lines: ["Four Pawns: 3.c4 Nb6 4.f4", "Chase pattern: ...Nc6 hits e5", "...g6 and ...Bg7 support the center"],
                            idea: "Undermine the advanced e5 pawn instead of chasing the knight forever.",
                            warning: "Overextending with pawns gives Black clear targets."),
        ChessOpeningCounter(id: "scandi-counter", openingID: "scandinavian", title: "Scandinavian counters",
                            lines: ["Modern: 2...Qxd5 3.Nc3 Qa5 4.d4 Nf6 5.Nf3 c6", "3...Qd8 solid but loses time", "3...Qd6 keeps the queen active"],
                            idea: "Use c6 to support d5 and develop the bishop to f5.",
                            warning: "Do not bring the queen out again after Nc3."),
        ChessOpeningCounter(id: "kid-counter", openingID: "kings-indian", title: "King's Indian counters",
                            lines: ["Classical: 5.Nf3 O-O 6.Be2 e5 7.O-O Nc6", "Sämisch: target c4 with ...e5 and ...a6", "Mar del Plata: ...Nc6, ...e5, ...f5"],
                            idea: "Strike the big center from e5, c5, or f5 at the right moment.",
                            warning: "If White castles long and pushes h4, you need counterplay immediately."),
        ChessOpeningCounter(id: "nimzo-counter", openingID: "nimzo-indian", title: "Nimzo counterlines",
                            lines: ["Rubinstein: 4.e3 O-O 5.Bd3 d5 6.Ne2", "Leningrad: 4.a3 Bxc3+ 5.bxc3", "Sharp 4.e4 d5 5.e5 c5"],
                            idea: "Pin the knight and prepare ...c5 or ...d5.",
                            warning: "Doubling White's pawns is not a win by itself; you need a plan."),
        ChessOpeningCounter(id: "queens-indian-counter", openingID: "queens-indian", title: "Queen's Indian counters",
                            lines: ["Classical: 4.g3 Bb7 5.Bg2 Be7 6.O-O O-O", "4.Nc3 Bb4 transposes to Nimzo ideas", "...d5 or ...c5 at the right moment"],
                            idea: "Pressure the long diagonal and hit d5 when the bishop is ready.",
                            warning: "The bishop on b7 is useless if its diagonal is blocked."),
        ChessOpeningCounter(id: "slav-counter", openingID: "slav", title: "Slav counters",
                            lines: ["Main: 4.Nc3 dxc4 5.a4 Bf5 6.e3 e6", "If White plays e3 early, ...Bf5 is comfortable", "Recapture on c4 only when you can hold it"],
                            idea: "Hold d5 with c6 and develop the light bishop outside the pawn chain.",
                            warning: "Taking c4 without ...b5 or ...Bf5 support can lose the pawn."),
        ChessOpeningCounter(id: "qgd-counter", openingID: "qgd", title: "QGD counters",
                            lines: ["Orthodox: 4.Bg5 Be7 5.e3 O-O 6.Nf3 Nbd7", "Tarrasch: 3.Nc3 Nf6 4.Bg5 Be7 5.e3 O-O 6.cxd5", "Cambridge Springs: ...Qa5 and ...Nbd7"],
                            idea: "Build a solid wall and break with ...c5 or ...e5.",
                            warning: "Passive ...Nbd7 and ...Re8 without a break gives White a free attack."),
        ChessOpeningCounter(id: "grunfeld-counter", openingID: "grunfeld", title: "Grünfeld counters",
                            lines: ["Exchange: 4.cxd5 Nxd5 5.e4 Nxc3 6.bxc3 Bg7", "Russian: 4.Nf3 Bg7 5.Qb3", "...Nxd5 and ...Nb4 pressure c2"],
                            idea: "Attack the broad center before White consolidates.",
                            warning: "Do not play ...d5 if you cannot recapture cleanly."),
        ChessOpeningCounter(id: "london-counter", openingID: "london", title: "London counters",
                            lines: ["Against ...c5, decide between dxc5 and e3", "Against ...Bf5, challenge with f3 and g4", "Black plays ...e6, ...Bd6, ...b6 and fights e4"],
                            idea: "Do not let White play Ne5, f3, and e4 uninterrupted.",
                            warning: "The London is a system, not autopilot. Challenge the e4 break."),
        ChessOpeningCounter(id: "colle-counter", openingID: "colle", title: "Colle counters",
                            lines: ["...c5 and ...Nc6 hit the d4 base", "...b6 and ...Bb7 pressure the long diagonal", "...Qc7 supports e5 or c5"],
                            idea: "Stop Re1 and e4 before White gets the ideal triangle.",
                            warning: "Allowing e4 after Re1 and Nbd2 gives White the main plan."),
        ChessOpeningCounter(id: "catalan-counter", openingID: "catalan", title: "Catalan counters",
                            lines: ["Open: 4...dxc4 5.Bg2 a6 6.O-O", "Closed: 4...Be7 5.Bg2 O-O 6.O-O", "...b5 to hold the extra pawn"],
                            idea: "Either take on c4 and hold it, or castle and challenge the center.",
                            warning: "The g2 bishop is strong only while the center stays controlled."),
        ChessOpeningCounter(id: "english-counter", openingID: "english", title: "English counters",
                            lines: ["Reversed Sicilian: 1.c4 e5 2.Nc3 Nf6 3.g3", "If White plays ...d5, cxd5 and Bg2 is simple", "Symmetric: 1.c4 c5 2.Nc3 Nc6 3.g3 g6"],
                            idea: "Use reversed Sicilian plans with the c-pawn already advanced.",
                            warning: "Do not copy Sicilian moves mechanically; the pawn structure is different."),
        ChessOpeningCounter(id: "reti-counter", openingID: "reti", title: "Réti counters",
                            lines: ["Réti-Slav: 1.Nf3 d5 2.c4 c6 3.g3 Nf6 4.Bg2", "If Black takes c4, White plays Nbd2 or Qa4", "...Be7, O-O, ...c5 to occupy the center"],
                            idea: "Choose the resulting structure before move five.",
                            warning: "Flexibility becomes weakness if you never commit to a plan."),
        ChessOpeningCounter(id: "kia-counter", openingID: "kia", title: "KIA counters",
                            lines: ["Against ...c5, prepare e4 and Nbd2", "Against ...e5, challenge with e4 or c3", "Black plays ...Be7, O-O, ...Nc6, ...c5"],
                            idea: "Use one setup but choose the correct central break.",
                            warning: "If Black takes the full center with ...e5 and ...c5, you need e4 immediately."),
        ChessOpeningCounter(id: "birds-counter", openingID: "birds", title: "Bird counters",
                            lines: ["From's Gambit: 1.f4 e5 2.fxe5 d6", "...d5 and ...Nf6 build a reversed Dutch", "Watch the a7-g1 diagonal before castling"],
                            idea: "Punish the weakened king diagonal or build a solid reversed Dutch.",
                            warning: "Never ignore 1...e5 unless you know the gambit."),
        ChessOpeningCounter(id: "black-e4-counter", openingID: "black-e4-answers", title: "Choose an e4 answer",
                            lines: ["Sicilian for counterplay", "Caro-Kann or French for solidity", "Najdorf as a main defense and Scandinavian as backup"],
                            idea: "Pick one main answer and one backup, then learn plans not memorized moves.",
                            warning: "Switching defenses every game prevents pattern learning."),
        ChessOpeningCounter(id: "black-d4-counter", openingID: "black-d4-answers", title: "Choose a d4 answer",
                            lines: ["Nimzo-Indian for pressure", "King's Indian for dynamic play", "Slav for a solid structure"],
                            idea: "Have a system against the Nimzo, KID, and Slav before playing 1.d4.",
                            warning: "Do not learn replies to 1.d4 without a plan against c4 and Nf3."),
        ChessOpeningCounter(id: "four-knights-counter", openingID: "four-knights", title: "Four Knights variations",
                            lines: ["Spanish Four Knights: 4.Bb5 Bb4 5.O-O O-O", "Scotch Four Knights: 4.d4 exd4 5.Nxd4", "...Bb4 pins the knight before castling"],
                            idea: "Develop symmetrically and choose the central break carefully.",
                            warning: "Trading every piece in a symmetric structure rewards patience, not autopilot."),
        ChessOpeningCounter(id: "vienna-counter", openingID: "vienna", title: "Vienna variations",
                            lines: ["Vienna Gambit: 3.f4 exf4 4.Nf3", "If Black plays ...d5, challenge the center", "...Bc5 and ...Nf6 develop before attacking"],
                            idea: "Fight for e5 with f4 but watch the king diagonal.",
                            warning: "Do not push f5 without a development lead."),
        ChessOpeningCounter(id: "danish-counter", openingID: "danish", title: "Danish Gambit responses",
                            lines: ["Accepted: 3...dxc3 4.Bc4 cxb2 5.Bxb2", "Decline with 3...d5", "Return one pawn with ...Nf6 and develop"],
                            idea: "Decide early whether to accept and develop or decline solidly.",
                            warning: "Grabbing pawns is dangerous if castling is delayed."),
        ChessOpeningCounter(id: "philidor-counter", openingID: "philidor", title: "Philidor variations",
                            lines: ["Main: 3.d4 exd4 4.Nxd4 Nf6 5.Nc3 Be7", "...Nbd7 supports e5", "...f5 only after development"],
                            idea: "Stay solid but prepare ...d5 or ...f5 at the right moment.",
                            warning: "...f5 too early leaves e6 and the king weak."),
        ChessOpeningCounter(id: "sicilian-classical-counter", openingID: "sicilian-classical", title: "Classical Sicilian lines",
                            lines: ["6.Be3 e6 7.Be2 Be7 8.O-O O-O", "Against long castling, push ...b5", "...d5 equalizes if White plays quietly"],
                            idea: "Develop naturally and choose ...e6 or ...g6 based on White's setup.",
                            warning: "...a6 is not urgent if White has not shown the attacking plan."),
        ChessOpeningCounter(id: "taimanov-counter", openingID: "sicilian-taimanov", title: "Taimanov lines",
                            lines: ["5.Nc3 a6 6.Be3 Nf6", "...Nge7 keeps the center flexible", "Against long castling, ...b5 and ...Qa5"],
                            idea: "Use ...e6 and ...a6 for flexible queenside counterplay.",
                            warning: "...Nf6 can invite e5; know where the knight goes."),
        ChessOpeningCounter(id: "kan-counter", openingID: "sicilian-kan", title: "Kan lines",
                            lines: ["5.Nc3 Qc7 6.Bd3 Nf6", "...b5 is the main counterplay", "...Bb7 develops the light bishop"],
                            idea: "Keep the center light and strike with ...b5.",
                            warning: "...h6 is a waste unless it stops a real pin."),
        ChessOpeningCounter(id: "accelerated-counter", openingID: "accelerated-dragon", title: "Accelerated Dragon lines",
                            lines: ["Maroczy: 5.c4 Nf6 6.Nc3 Bg7", "If White skips c4, aim for ...d5", "Against long castling, ...b5 and ...Rb8"],
                            idea: "Use the g6 setup but strike the center before it is blocked.",
                            warning: "...d5 can lose a pawn if the queenside is weak."),
        ChessOpeningCounter(id: "modern-counter", openingID: "modern-defense", title: "Modern lines",
                            lines: ["...Nf6, O-O, ...c6 or ...c5", "If White plays c4, prepare ...c5 or ...e5", "Avoid transposing into a bad King's Indian"],
                            idea: "Strike the center from the flank after finishing development.",
                            warning: "Fianchetto without a central break gives White a free center."),
        ChessOpeningCounter(id: "morra-counter", openingID: "smith-morra", title: "Morra Gambit responses",
                            lines: ["Accepted: 4...dxc3 5.Nxc3 d6 6.Bc4", "Decline with 4...d5", "...Nf6 and ...e6 develop around the extra pawn"],
                            idea: "Accept and develop, or decline to keep a solid center.",
                            warning: "Do not spend three moves guarding the extra c-pawn."),
        ChessOpeningCounter(id: "semi-slav-counter", openingID: "semi-slav", title: "Semi-Slav variations",
                            lines: ["Moscow: 5.Bg5 h6 6.Bh4", "Anti-Moscow: 5.Bg5 h6 6.Bxf6", "After e3, ...c5 or ...dxc4"],
                            idea: "Combine the Slav solidity with e6 and prepare ...c5.",
                            warning: "Taking on c4 commits you to defending b5."),
        ChessOpeningCounter(id: "benoni-counter", openingID: "benoni", title: "Benoni lines",
                            lines: ["Modern: 4...exd5 5.cxd5 d6 6.e4 g6", "...b5 is the main break", "...Nbd7 supports the e5 square"],
                            idea: "Accept the space disadvantage and hit the center from the flank.",
                            warning: "Do not play ...e6 and ...c5 unless you are ready for d5."),
        ChessOpeningCounter(id: "benko-counter", openingID: "benko", title: "Benko Gambit lines",
                            lines: ["Accepted: 4.cxb5 a6 5.bxa6 Bxa6", "If White declines, play ...a6", "...g6 and ...Bg7 before opening the a-file"],
                            idea: "Trade the b-pawn for lasting a-file pressure.",
                            warning: "Trading too many pieces kills the gambit compensation."),
        ChessOpeningCounter(id: "dutch-counter", openingID: "dutch", title: "Dutch variations",
                            lines: ["Classical: 2.g3 Nf6 3.Bg2 e6", "Stonewall: ...d5, ...e6, ...c6", "Against Stonewall, target e6 with c4 and Nc3"],
                            idea: "Play for e4 and accept the king weakness created by f5.",
                            warning: "The f5 pawn gives attacking chances and long-term weakness."),
        ChessOpeningCounter(id: "bogo-counter", openingID: "bogo-indian", title: "Bogo-Indian lines",
                            lines: ["4.Nbd2 O-O", "4.Bd2 trades bishops and eases development", "...b6 or ...c5 after the check"],
                            idea: "Use the early bishop check to choose a structure.",
                            warning: "Checking is not a plan; still fight for the center."),
        ChessOpeningCounter(id: "old-indian-counter", openingID: "old-indian", title: "Old Indian lines",
                            lines: ["3.Nf3 Nbd7 4.Nc3 e5", "If White closes the center, ...c6 and ...b5", "Bishop to b7 or g4"],
                            idea: "Build with ...Nbd7 and ...e5 rather than sitting passively.",
                            warning: "...d6 without a follow-up gives White a free center."),
        ChessOpeningCounter(id: "tromp-counter", openingID: "trompowsky", title: "Trompowsky responses",
                            lines: ["2...e6 3.e3 c5 4.c3", "...Ne4 can be hit with f3 or Qd3", "...h6 challenges the bishop"],
                            idea: "Develop around the pin and challenge Bg5 at the right time.",
                            warning: "Do not trade Bg5 for a knight without a structural gain."),
        ChessOpeningCounter(id: "jobava-counter", openingID: "jobava-london", title: "Jobava London lines",
                            lines: ["...e6, ...c5, ...Nc6 before White attacks", "If ...Bf5, challenge with f3 and g4", "Against ...g6, watch h4 and Qd2"],
                            idea: "Hit the center before White's kingside attack arrives.",
                            warning: "Do not attack on the wing while the center is still unchallenged."),
        ChessOpeningCounter(id: "kings-gambit-counter", openingID: "kings-gambit", title: "King's Gambit responses",
                            lines: ["Accepted: 2...exf4 3.Nf3 d6", "Fischer: 3...d6 then ...g5", "Declined: 2...d5 hits the center at once"],
                            idea: "Either keep the pawn with ...d6 or punish the king weakness with ...d5.",
                            warning: "Do not allow Qh4+ before developing a knight to f3."),
        ChessOpeningCounter(id: "evans-counter", openingID: "evans-gambit", title: "Evans Gambit responses",
                            lines: ["Declined: 4...Bb6 5.b5 Na5 6.Nxe5", "Accepted: 4...Bxb4 5.c3 Ba5 6.d4", "Black's best practical result comes from declining"],
                            idea: "Decline to avoid long forced lines and catch up with ...Nf6 and ...d6.",
                            warning: "Greedy pawn grabbing leaves Black behind in development."),
        ChessOpeningCounter(id: "qga-counter", openingID: "queens-gambit-accepted", title: "QGA responses",
                            lines: ["3.Nf3 Nf6 4.e3 e6 5.Bxc4 c5", "Develop ...Bf5 or ...Bb7 before ...e6", "Use ...c5 to hit the d4 pawn"],
                            idea: "Take the pawn but develop immediately and challenge the center.",
                            warning: "Defending c4 with ...b5 wastes time and weakens the queenside."),
        ChessOpeningCounter(id: "albin-counter", openingID: "albin-countergambit", title: "Albin Countergambit responses",
                            lines: ["3.dxe5 d4 4.e3", "Black follows with ...Nc6 and ...Bg4", "White returns the pawn when development matters more"],
                            idea: "Accept the gambit and develop around the advanced d-pawn.",
                            warning: "Holding the e5 pawn can let Black's attack grow."),
        ChessOpeningCounter(id: "queens-pawn-counter", openingID: "queens-pawn-opening", title: "Queen's Pawn systems",
                            lines: ["1...d5 leads to QGD, Slav, or London setups", "1...Nf6 can become Nimzo, KID, or QID", "Decide your system by move three"],
                            idea: "Use move-order flexibility to reach your preferred structure.",
                            warning: "Flexibility becomes drift if you never choose a central plan."),
        ChessOpeningCounter(id: "st-george-counter", openingID: "st-george", title: "St George responses",
                            lines: ["White: a4 or c4 challenges the b5 pawn", "Black: ...Bb7, ...e6, ...c5 strikes the center", "GOAT Horns must break the center before White castles"],
                            idea: "Punish wing-pawn expansion with a central break.",
                            warning: "Black's ...a6 and ...b5 cannot replace development."),
        ChessOpeningCounter(id: "kings-fianchetto-counter", openingID: "kings-fianchetto", title: "King's Fianchetto responses",
                            lines: ["Can transpose to KIA, English, or Catalan", "If Black fills the center, prepare d4, c4, or e4", "The g2 bishop needs an open diagonal"],
                            idea: "Choose the resulting central structure before move five.",
                            warning: "A slow fianchetto with no counter gives Black a free center."),
        ChessOpeningCounter(id: "nimzo-larsen-counter", openingID: "nimzo-larsen", title: "Nimzo-Larsen responses",
                            lines: ["If ...e5 and ...Nc6, hit the center with d4", "...g6 and ...Bg7 pressures b2", "Watch the a1-h8 diagonal before castling"],
                            idea: "Play on the long diagonal but challenge the center quickly.",
                            warning: "b3 and Bb2 alone are too slow against a broad center."),
        ChessOpeningCounter(id: "polish-counter", openingID: "polish", title: "Polish Opening responses",
                            lines: ["If ...Bxb4, gain time with a3", "Prepare c4 before the b-pawn becomes weak", "Black can answer ...e5 or ...d5"],
                            idea: "Support the wing advance with a central break.",
                            warning: "An unsupported b4 pawn becomes a permanent target."),
        ChessOpeningCounter(id: "grob-counter", openingID: "grob", title: "Grob responses",
                            lines: ["Decline: 1...d5 2.Bg2", "Accept: 1...g5 gives White an immediate target", "Black develops quickly around the extra pawn"],
                            idea: "Do not chase the g-pawn; build the center and castle.",
                            warning: "1.g4 permanently weakens the White king."),
        ChessOpeningCounter(id: "kings-pawn-counter", openingID: "kings-pawn-opening", title: "Choose a 1.e4 defense",
                            lines: ["Sicilian for counterplay", "Ruy or Italian ideas after 1...e5", "French, Caro, or Scandinavian for structure"],
                            idea: "Have one main reply and one backup with a known middlegame plan.",
                            warning: "Switching defenses every game prevents pattern learning."),
        ChessOpeningCounter(id: "kia-counter-extra", openingID: "kings-indian-attack", title: "King's Indian Attack variations",
                            lines: ["Yugoslav: 1.Nf3 d5 2.g3 Nf6 3.Bg2", "Keres: 2...Bg4 before ...Nd7 and ...c6", "Sicilian KIA: 2...c5 3.Bg2 Nc6 4.O-O"],
                            idea: "Choose ...c6 to block the bishop or ...c5 and ...b5 for space.",
                            warning: "Without the e4 break, Black's big center can roll White over.")
    ]
}

struct ChessOpeningCounterListView: View {
    let opening: ChessOpening

    private var counters: [ChessOpeningCounter] {
        ChessLabData.openingCounters.filter { $0.openingID == opening.id }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(opening.name)
                        .font(.title3.weight(.bold))
                    Text("Researched counters and variations")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(RahhStyle.accent)
                }

                if counters.isEmpty {
                    Text("No researched counter lines are stored for this opening yet. Use the opening plan and the GM Path opening modules.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .rahhPanel()
                } else {
                    ForEach(counters) { counter in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(counter.title)
                                .font(.subheadline.weight(.bold))
                            VStack(alignment: .leading, spacing: 5) {
                                ForEach(counter.lines, id: \.self) { line in
                                    HStack(alignment: .top, spacing: 7) {
                                        Text("-")
                                            .foregroundColor(RahhStyle.accent)
                                        Text(line)
                                            .font(.caption)
                                            .foregroundColor(.primary)
                                        Spacer(minLength: 0)
                                    }
                                }
                            }
                            HStack(alignment: .top, spacing: 6) {
                                Text("IDEA")
                                    .font(.caption2.weight(.bold))
                                    .foregroundColor(RahhStyle.mint)
                                Text(counter.idea)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            HStack(alignment: .top, spacing: 6) {
                                Text("WATCH")
                                    .font(.caption2.weight(.bold))
                                    .foregroundColor(.orange)
                                Text(counter.warning)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .rahhPanel()
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Counters")
        .navigationBarTitleDisplayMode(.inline)
    }
}

enum ChessTheoryGroup: String, CaseIterable, Identifiable {
    case principles
    case opening
    case middlegame
    case defense
    case tactics
    case transition

    var id: String { rawValue }

    var title: String {
        switch self {
        case .principles: return "Principles"
        case .opening: return "Openings"
        case .middlegame: return "Middlegame"
        case .defense: return "Defense"
        case .tactics: return "Tactics"
        case .transition: return "Transition"
        }
    }

    var icon: String {
        switch self {
        case .principles: return "checkmark.seal.fill"
        case .opening: return "book"
        case .middlegame: return "arrow.branch"
        case .defense: return "shield.fill"
        case .tactics: return "target"
        case .transition: return "arrow.right.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .principles: return RahhStyle.mint
        case .opening: return .blue
        case .middlegame: return .green
        case .defense: return .orange
        case .tactics: return RahhStyle.accent
        case .transition: return .teal
        }
    }
}

struct ChessTheoryCase: Identifiable, Hashable {
    let id: String
    let group: ChessTheoryGroup
    let title: String
    let trigger: String
    let thenMove: String
    let why: String
    let source: String
}

extension ChessLabData {
    static let chessComExtras: [ChessOpening] = [
        ChessOpening(
            id: "kings-gambit",
            name: "King's Gambit",
            family: .openGames,
            moves: "1.e4 e5 2.f4",
            shape: "White offers a pawn to divert e5 and attack f7.",
            whitePlan: "3.Nf3, develop, castle, and use the f-file and Bc4 against f7.",
            blackPlan: "Accept with ...exf4 and play ...d6 with ...g5, or decline with ...d5.",
            followUps: ["Knight's Gambit: 2...exf4 3.Nf3", "Fischer Defense: 3...d6 then ...g5", "Falkbeer: 2...d5 hits the center immediately"],
            trap: "White's king can be exposed after ...Qh4+ if f4 is pushed without development."
        ),
        ChessOpening(
            id: "evans-gambit",
            name: "Evans Gambit",
            family: .openGames,
            moves: "1.e4 e5 2.Nf3 Nc6 3.Bc4 Bc5 4.b4",
            shape: "White gives a wing pawn for rapid development and an attack.",
            whitePlan: "Recapture on b4, play c3 and d4, castle, and target f7.",
            blackPlan: "Decline with 4...Bb6, develop ...Nf6 and ...d6, and castle when safe.",
            followUps: ["Declined: 4...Bb6 5.b5 Na5 6.Nxe5", "Accepted: 4...Bxb4 5.c3 Ba5 6.d4", "Black's best practical score comes from declining"],
            trap: "Accepting every pawn can leave Black far behind in development."
        ),
        ChessOpening(
            id: "queens-gambit-accepted",
            name: "Queen's Gambit Accepted",
            family: .closedGames,
            moves: "1.d4 d5 2.c4 dxc4",
            shape: "Black takes the c-pawn but should not cling to it.",
            whitePlan: "Recapture with e3 or Nf3, build a center, and use the open c-file.",
            blackPlan: "Develop ...Nf6, ...e6, ...Be7, ...Bb7 or ...Bg4, and hit d4 with ...c5.",
            followUps: ["Main: 3.Nf3 Nf6 4.e3 e6 5.Bxc4 c5", "Black's light bishop belongs on b7 or g4", "Do not defend c4 with ...b5 too early"],
            trap: "Holding the extra pawn with ...b5 can waste development."
        ),
        ChessOpening(
            id: "albin-countergambit",
            name: "Albin Countergambit",
            family: .closedGames,
            moves: "1.d4 d5 2.c4 e5",
            shape: "Black answers the gambit with a central counter-gambit.",
            whitePlan: "Take with dxe5, support the extra pawn, and return it if it blocks development.",
            blackPlan: "Push ...d4, develop ...Nc6 and ...Bg4, and attack the White king.",
            followUps: ["Main: 3.dxe5 d4 4.e3", "Black gets an advanced d-pawn but gives White material", "White should avoid holding every pawn"],
            trap: "Black's attack is dangerous only if White neglects development."
        ),
        ChessOpening(
            id: "queens-pawn-opening",
            name: "Queen's Pawn Opening",
            family: .closedGames,
            moves: "1.d4",
            shape: "A flexible central start that can transpose into many systems.",
            whitePlan: "Choose between c4, Nf3, Bf4, and g3 based on Black's setup.",
            blackPlan: "Occupy the center with ...d5 or ...Nf6 and prepare a defined structure.",
            followUps: ["1...d5 transposes to QGD, Slav, or London", "1...Nf6 can become Indian systems", "Decide the system by move three"],
            trap: "Playing 1.d4 without a plan against the Nimzo and King's Indian invites trouble."
        ),
        ChessOpening(
            id: "st-george",
            name: "St George Defense",
            family: .semiOpen,
            moves: "1.e4 a6 2.d4 b5",
            shape: "Black prepares queenside expansion immediately.",
            whitePlan: "Take the center, open lines, and punish the time spent on wing pawns.",
            blackPlan: "...Bb7, ...e6, ...c5, and use the b-pawn to gain space.",
            followUps: ["GOAT Horns setup uses ...a6 and ...b5 before normal development", "White can play a4 or c4 to challenge the wing", "Black must strike the center before White castles"],
            trap: "Wing pawns cannot replace central development."
        ),
        ChessOpening(
            id: "kings-fianchetto",
            name: "King's Fianchetto Opening",
            family: .flank,
            moves: "1.g3",
            shape: "White fianchettoes early and keeps the center flexible.",
            whitePlan: "Bg2, Nf3, O-O, then d4, c4, or e4 depending on Black.",
            blackPlan: "Occupy the center with ...d5, ...e5, or ...c5 and challenge g2.",
            followUps: ["Can transpose to KIA, English, or Catalan", "If Black takes the center, prepare an immediate break", "The g2 bishop needs an open diagonal"],
            trap: "A slow fianchetto with no central counter gives Black a free center."
        ),
        ChessOpening(
            id: "nimzo-larsen",
            name: "Nimzowitsch-Larsen Attack",
            family: .flank,
            moves: "1.b3",
            shape: "White plays for the long diagonal and avoids main theory.",
            whitePlan: "Bb2, Nf3, e3 or g3, and pressure the center from b2.",
            blackPlan: "Build a broad center and challenge the b2 bishop.",
            followUps: ["If ...e5 and ...Nc6, hit the center with d4", "...g6 and ...Bg7 pressures b2", "Watch the long diagonal before castling"],
            trap: "Playing only b3 and Bb2 without a central plan is too slow."
        ),
        ChessOpening(
            id: "polish",
            name: "Polish Opening",
            family: .flank,
            moves: "1.b4",
            shape: "White expands on the queenside immediately.",
            whitePlan: "Bb2, e3, Nf3, and challenge the center with c4 or d4.",
            blackPlan: "Take the center with ...e5 or ...d5 and target b4.",
            followUps: ["If Black plays ...Bxb4, gain time with a3", "Prepare c4 before the b-pawn becomes weak", "Do not ignore the center"],
            trap: "The b-pawn can become a target if it advances without support."
        ),
        ChessOpening(
            id: "grob",
            name: "Grob Opening",
            family: .flank,
            moves: "1.g4",
            shape: "White offers the g-pawn to attack quickly on the wing.",
            whitePlan: "Bg2, c4 or e4, and use the open g-file if Black accepts.",
            blackPlan: "Decline with ...d5 or accept and develop quickly around the extra pawn.",
            followUps: ["1...d5 2.Bg2 is the simple decline", "1...g5 gives Black a symmetric target", "White must create threats immediately"],
            trap: "1.g4 permanently weakens White's king position."
        ),
        ChessOpening(
            id: "kings-pawn-opening",
            name: "King's Pawn Opening",
            family: .openGames,
            moves: "1.e4",
            shape: "White attacks d5 and f5 and frees the bishop and queen diagonals.",
            whitePlan: "Choose one main answer to each Black reply: Sicilian, e5, French, Caro, or Scandinavian.",
            blackPlan: "Pick a defense with a clear plan instead of switching every game.",
            followUps: ["Sicilian: 1...c5 creates imbalance and hits d4", "Ruy/Italian: 1...e5 leads to open development games", "French/Caro: 1...e6 or 1...c6 prepares ...d5"],
            trap: "1.e4 is aggressive but theory-heavy; know your main line before playing it."
        ),
        ChessOpening(
            id: "kings-indian-attack",
            name: "King's Indian Attack",
            family: .flank,
            moves: "1.Nf3 d5 2.g3",
            shape: "White fianchettoes and castles quickly, then chooses the central break.",
            whitePlan: "Nf3, g3, Bg2, O-O, d3, Nbd2, e4, and attack the king.",
            blackPlan: "Choose ...c6 to blunt the bishop or ...c5 and ...b5 for queenside space.",
            followUps: ["Yugoslav: 2...Nf6 develops and claims space", "Keres: 2...Bg4 before ...Nd7 and ...c6", "Sicilian KIA: 2...c5, Bg2, O-O, then ...e5 or ...Nf6"],
            trap: "The KIA allows Black a big center; without a timely e4 break White gets squeezed."
        )
    ]

    static let theoryCases: [ChessTheoryCase] = [
        ChessTheoryCase(id: "it-gin piano", group: .opening, title: "Italian Giuoco Piano", trigger: "After 1.e4 e5 2.Nf3 Nc6 3.Bc4 Bc5", thenMove: "4.c3 d6 5.d3 Nf6 6.O-O", why: "Build a solid center, develop, and keep the d4 break available.", source: "https://www.chess.com/openings/Italian-Game"),
        ChessTheoryCase(id: "it-evans", group: .opening, title: "Evans Gambit reply", trigger: "White plays 4.b4 after ...Bc5", thenMove: "4...Bb6, then ...Nf6 and ...d6", why: "Declining is the best practical score and avoids long forced theory.", source: "https://www.chess.com/openings/Italian-Game"),
        ChessTheoryCase(id: "it-two-knights", group: .opening, title: "Two Knights counter", trigger: "Black answers 3.Bc4 with 3...Nf6", thenMove: "4.Ng5 d5 5.exd5 Na5", why: "Strike e4 immediately instead of defending passively.", source: "https://www.chess.com/openings/Italian-Game"),
        ChessTheoryCase(id: "ruy-morphy", group: .opening, title: "Ruy Morphy plan", trigger: "After 3.Bb5 a6 4.Ba4 Nf6", thenMove: "5.O-O Be7 6.Re1 b5", why: "Castle, challenge e5, and gain queenside space.", source: "https://www.chess.com/openings/Ruy-Lopez-Opening"),
        ChessTheoryCase(id: "ruy-berlin", group: .opening, title: "Berlin defense", trigger: "Black plays 3...Nf6 against Ruy Lopez", thenMove: "4.O-O Nxe4 5.d4 Nd6", why: "Trade pieces and reach a solid endgame-friendly structure.", source: "https://www.chess.com/openings/Ruy-Lopez-Opening"),
        ChessTheoryCase(id: "qg-accept", group: .opening, title: "Queen's Gambit Accepted", trigger: "Black plays 2...dxc4", thenMove: "Develop with ...Nf6, ...e6, ...Be7 and recapture later", why: "Black should not spend moves clinging to the pawn.", source: "https://www.chess.com/openings/Queens-Gambit"),
        ChessTheoryCase(id: "qg-slav", group: .opening, title: "Slav answer", trigger: "Black answers 2.c4 with 2...c6", thenMove: "4.Nc3 dxc4 5.a4 Bf5", why: "Support d5 and free the light bishop before ...e6.", source: "https://www.chess.com/openings/Queens-Gambit"),
        ChessTheoryCase(id: "qg-declined", group: .opening, title: "QGD break", trigger: "Black declines with 2...e6", thenMove: "Prepare ...c5 or ...e5 after ...Be7 and O-O", why: "A passive wall without a break gives White a free attack.", source: "https://www.chess.com/openings/Queens-Gambit"),
        ChessTheoryCase(id: "qg-albin", group: .opening, title: "Albin Countergambit", trigger: "Black plays 2...e5 after 1.d4 d5 2.c4", thenMove: "3.dxe5 d4 4.e3", why: "White takes the pawn but must develop around the advanced d-pawn.", source: "https://www.chess.com/openings/Queens-Gambit"),
        ChessTheoryCase(id: "kg-accept", group: .opening, title: "King's Gambit Accepted", trigger: "White plays 2.f4 and Black takes on f4", thenMove: "3.Nf3, then develop and pressure f7", why: "Nf3 stops ...Qh4+ and starts kingside development.", source: "https://www.chess.com/openings/Kings-Gambit"),
        ChessTheoryCase(id: "kg-fischer", group: .opening, title: "Fischer Defense", trigger: "White plays 3.Nf3 in the King's Gambit", thenMove: "3...d6 and prepare ...g5", why: "Keep the f4 pawn or build pressure on the kingside.", source: "https://www.chess.com/openings/Kings-Gambit"),
        ChessTheoryCase(id: "kg-falkbeer", group: .opening, title: "Falkbeer Countergambit", trigger: "Black declines 2.f4 with 2...d5", thenMove: "Open the center and target White's exposed king", why: "The f2-f4 move weakens the king, so strike the center at once.", source: "https://www.chess.com/openings/Kings-Gambit"),
        ChessTheoryCase(id: "najdorf-english", group: .opening, title: "Najdorf vs English Attack", trigger: "White plays 6.Be3 and Qd2", thenMove: "...e6, ...b5, ...Nbd7, ...Rc8", why: "Race on the queenside while White storms the kingside.", source: "https://www.chess.com/openings/Sicilian-Defense-Najdorf-Variation"),
        ChessTheoryCase(id: "dragon-yugoslav", group: .opening, title: "Dragon Yugoslav", trigger: "White castles long with Be3 f3 Qd2", thenMove: "...Nxd4, ...Rc8, ...b5", why: "Counterattack on the c-file and queenside.", source: "https://www.chess.com/openings/Sicilian-Defense-Dragon-Variation"),
        ChessTheoryCase(id: "french-advance", group: .opening, title: "French Advance", trigger: "White plays 3.e5", thenMove: "...c5 4.c3 Nc6 5.Nf3 Qb6", why: "Attack the d4 base of the pawn chain.", source: "https://www.chess.com/openings/French-Defense"),
        ChessTheoryCase(id: "caro-classical", group: .opening, title: "Caro Classical", trigger: "White plays 3.Nc3", thenMove: "3...dxe4 4.Nxe4 Bf5", why: "Free the light bishop before playing ...e6.", source: "https://www.chess.com/openings/Caro-Kann-Defense"),
        ChessTheoryCase(id: "kid-center", group: .opening, title: "King's Indian strike", trigger: "White builds a broad center with e4 and c4", thenMove: "...e5 or ...c5, then ...f5", why: "Attack the center from the flank before it becomes stable.", source: "https://www.chess.com/openings/Kings-Indian-Defense"),
        ChessTheoryCase(id: "london-break", group: .opening, title: "London central break", trigger: "White sets up Bf4, e3, c3, Nbd2", thenMove: "Black plays ...e6, ...Bd6, ...b6 and challenges e4", why: "Do not let White play Ne5, f3, e4 uninterrupted.", source: "https://www.chess.com/openings/London-System"),

        ChessTheoryCase(id: "mg-iqp", group: .middlegame, title: "IQP attack", trigger: "You have an isolated queen pawn and open files", thenMove: "Use the space for an attack before trading pieces", why: "The pawn is a long-term target, so the attack must come first.", source: "built from middlegamePlans/iqp"),
        ChessTheoryCase(id: "mg-hanging", group: .middlegame, title: "Hanging pawns", trigger: "You own adjacent c- and d-pawns", thenMove: "Push one pawn at a time with piece support", why: "One break creates a passer; pushing both leaves targets.", source: "built from middlegamePlans/hanging-pawns"),
        ChessTheoryCase(id: "mg-minority", group: .middlegame, title: "Minority attack", trigger: "You have fewer queenside pawns and more central space", thenMove: "b4-b5 to create a weak c6 pawn", why: "Fix and attack a target in the enemy majority.", source: "built from middlegamePlans/minority-attack"),
        ChessTheoryCase(id: "mg-opposite", group: .middlegame, title: "Opposite-side castling", trigger: "Kings are on opposite wings", thenMove: "Count pawn tempi before choosing a wing", why: "The faster pawn break usually wins the race.", source: "built from middlegamePlans/opposite-side-castling"),
        ChessTheoryCase(id: "mg-king-center", group: .middlegame, title: "King in the center", trigger: "The enemy king has not castled", thenMove: "Open the center with a pawn break and bring rooks", why: "Open lines punish a king stuck in the center.", source: "built from middlegamePlans/king-in-center"),
        ChessTheoryCase(id: "mg-storm", group: .middlegame, title: "Pawn storm timing", trigger: "You want to push h4 or g4 against a castled king", thenMove: "Stabilize the center first, then advance with piece support", why: "A pawn storm without central control loses to a counterattack.", source: "built from middlegamePlans/kingside-pawn-storm"),
        ChessTheoryCase(id: "mg-bad-bishop", group: .middlegame, title: "Bad bishop", trigger: "Your bishop is blocked by your own pawns", thenMove: "Move pawns to the opposite color or trade the bishop", why: "A passive bishop limits the whole position.", source: "built from middlegamePlans/bad-bishop"),
        ChessTheoryCase(id: "mg-cramped", group: .middlegame, title: "Cramped position", trigger: "Your pieces have no good squares", thenMove: "Find one freeing pawn break and trade a pair of pieces", why: "Passive waiting moves slowly lose in a cramped position.", source: "built from middlegamePlans/cramped-position"),
        ChessTheoryCase(id: "mg-worst", group: .middlegame, title: "Worst piece", trigger: "No tactic is available", thenMove: "Improve the piece with the fewest useful squares", why: "Positional play is usually just fixing the weakest piece.", source: "built from middlegamePlans/worst-piece"),
        ChessTheoryCase(id: "mg-outpost", group: .middlegame, title: "Knight outpost", trigger: "A defended fourth- or fifth-rank square cannot be hit by a pawn", thenMove: "Put a knight there and support it with a pawn", why: "The knight dominates squares the opponent cannot challenge.", source: "built from middlegamePlans/knight-outpost"),
        ChessTheoryCase(id: "mg-bishop-pair", group: .middlegame, title: "Bishop pair", trigger: "You own both bishops", thenMove: "Open lines and avoid needless trades", why: "Two bishops need open diagonals to matter.", source: "built from middlegamePlans/bishop-pair"),
        ChessTheoryCase(id: "mg-rook-file", group: .middlegame, title: "Rook on open file", trigger: "A file is open or semi-open", thenMove: "Occupy it, double, then invade the seventh rank", why: "Rooks become active only on files that lead somewhere.", source: "built from middlegamePlans/rook-seventh"),
        ChessTheoryCase(id: "mg-prophylaxis", group: .middlegame, title: "Prophylaxis", trigger: "You can name the opponent's natural plan", thenMove: "Stop that plan before improving your own position", why: "A quiet defensive move can be the strongest move.", source: "built from middlegamePlans/prophylaxis-opponent-plan"),
        ChessTheoryCase(id: "mg-up-material", group: .middlegame, title: "Convert material", trigger: "You are up a piece or pawn", thenMove: "Trade pieces, not pawns, and neutralize activity", why: "Fewer pieces make extra material easier to use.", source: "built from middlegamePlans/material-conversion"),
        ChessTheoryCase(id: "mg-passer", group: .middlegame, title: "Passed pawn", trigger: "An advanced passer is blocked", thenMove: "Escort it with a rook behind or blockade it if defending", why: "Passers grow stronger as pieces disappear, but must be supported.", source: "built from endgameCases/rook-behind-passer"),
        ChessTheoryCase(id: "mg-two-weak", group: .middlegame, title: "Two weaknesses", trigger: "The opponent defends one target easily", thenMove: "Fix one weakness and open a second front", why: "Two targets stretch the defense until something falls.", source: "built from endgameCases/two-weaknesses"),

        ChessTheoryCase(id: "df-king-attack", group: .defense, title: "Defend a king attack", trigger: "The opponent has a pawn storm against your king", thenMove: "Trade queens or the key attacking knight, then counter in the center", why: "Reduce attackers instead of only moving the king.", source: "built from middlegamePlans/defend-under-attack"),
        ChessTheoryCase(id: "df-center-counter", group: .defense, title: "Center counter", trigger: "The opponent attacks on a wing", thenMove: "Strike the center with ...c5, ...d5, or ...e5", why: "Wing attacks are hardest to sustain when the center opens.", source: "built from middlegamePlans/defend-by-counterattack"),
        ChessTheoryCase(id: "df-seventh", group: .defense, title: "Rook on seventh", trigger: "An enemy rook invades your seventh rank", thenMove: "Challenge it with a rook or cut the file", why: "An unchallenged rook on the seventh cuts off the king.", source: "built from middlegamePlans/rook-seventh"),
        ChessTheoryCase(id: "df-outpost", group: .defense, title: "Enemy knight outpost", trigger: "An enemy knight sits on a protected outpost", thenMove: "Trade that knight or attack its support pawn", why: "Outposts are dangerous only while their support remains.", source: "built from middlegamePlans/knight-outpost"),
        ChessTheoryCase(id: "df-blockade", group: .defense, title: "Blockade a passer", trigger: "An enemy passed pawn is advancing", thenMove: "Put a knight or king directly in front and attack its base", why: "Stop the pawn before it controls key squares.", source: "built from middlegamePlans/blockade"),
        ChessTheoryCase(id: "df-pin", group: .defense, title: "Break a pin", trigger: "One of your pieces is pinned", thenMove: "Add a defender, break the pin with a check, or move the king", why: "A pin that cannot be exploited is only pressure, not a loss.", source: "built from chessPgn grade helpers"),
        ChessTheoryCase(id: "df-sacrifice", group: .defense, title: "Check a sacrifice", trigger: "The opponent sacrifices on your king", thenMove: "Count attackers, defenders, and escape squares before accepting", why: "Most sacrifices fail to a cool count, but accepting blindly loses.", source: "built from middlegamePlans/attack-calculation"),
        ChessTheoryCase(id: "df-fortress", group: .defense, title: "Hold a fortress", trigger: "You are material down but have a protected set of squares", thenMove: "Keep the same setup and avoid pawn moves", why: "One pawn move can open a second route into the fortress.", source: "built from endgameCases/fortress-bishop-pawns"),

        ChessTheoryCase(id: "tc-checks", group: .tactics, title: "Forcing moves first", trigger: "It is your turn and the position is sharp", thenMove: "List all checks, captures, and threats before quiet moves", why: "Forcing moves narrow the calculation tree.", source: "built from GM Path/forcing-moves"),
        ChessTheoryCase(id: "tc-fork", group: .tactics, title: "Fork search", trigger: "Two enemy pieces share a square pattern", thenMove: "Play the knight or queen fork with check if possible", why: "A check plus attack wins material with tempo.", source: "built from GM Path/forks"),
        ChessTheoryCase(id: "tc-pin", group: .tactics, title: "Exploit a pin", trigger: "An enemy piece cannot move without exposing something valuable", thenMove: "Attack the pinned piece with a pawn or another piece", why: "The pinned piece cannot run, so pressure pays.", source: "built from GM Path/pins-skewers"),
        ChessTheoryCase(id: "tc-discovered", group: .tactics, title: "Discovered attack", trigger: "A friendly piece blocks your rook or bishop", thenMove: "Move the blocker with check or a threat", why: "The moving piece gains tempo while the hidden piece attacks.", source: "built from GM Path/discovered"),
        ChessTheoryCase(id: "tc-deflection", group: .tactics, title: "Deflection", trigger: "One defender holds two important squares", thenMove: "Remove it with a capture or sacrifice", why: "The position collapses once the overloaded defender leaves.", source: "built from GM Path/deflection"),
        ChessTheoryCase(id: "tc-intermezzo", group: .tactics, title: "Intermezzo", trigger: "You are about to recapture automatically", thenMove: "Pause and look for a check or stronger capture first", why: "An in-between move can change the whole exchange.", source: "built from GM Path/intermezzo"),
        ChessTheoryCase(id: "tc-mating-net", group: .tactics, title: "Mating net", trigger: "The enemy king has limited flight squares", thenMove: "Take away flight squares before delivering check", why: "The quiet restricting move is often the real mating move.", source: "built from GM Path/mating-nets"),
        ChessTheoryCase(id: "tc-blunder", group: .tactics, title: "Blunder check", trigger: "You are about to make your final move choice", thenMove: "Scan checks, captures, threats, and loose pieces once more", why: "A fixed final scan removes simple one-move losses.", source: "built from GM Path/blunder-check"),

        ChessTheoryCase(id: "tr-up-piece", group: .transition, title: "Up a piece", trigger: "You are up material but the opponent has activity", thenMove: "Trade the active pieces and keep your pawns", why: "Activity disappears when pieces come off.", source: "built from middlegamePlans/material-conversion"),
        ChessTheoryCase(id: "tr-queen", group: .transition, title: "Queen ending", trigger: "Queens remain and both kings are exposed", thenMove: "Keep a pawn shield and trade queens only if the pawn ending wins", why: "Perpetual checks are always near in queen endings.", source: "built from endgameCases/queen-king-safety"),
        ChessTheoryCase(id: "tr-pawn", group: .transition, title: "Pawn ending", trigger: "Only kings and pawns remain", thenMove: "Take the opposition and activate the king before pushing", why: "Pawn endings are decided by king position and tempo.", source: "built from endgameCases/opposition"),
        ChessTheoryCase(id: "tr-rook", group: .transition, title: "Rook ending", trigger: "Only rooks and pawns remain", thenMove: "Activate your rook and put it behind the passer", why: "A passive rook loses most rook endings.", source: "built from endgameCases/rook-behind-passer"),
        ChessTheoryCase(id: "tr-short-time", group: .transition, title: "Short on time", trigger: "The clock is low and the position is balanced", thenMove: "Simplify to a familiar structure and avoid needless complications", why: "Time pressure rewards plans you already know.", source: "built from GM Path/time-management"),
        ChessTheoryCase(id: "tr-return-material", group: .transition, title: "Return material", trigger: "Extra material is holding back your development", thenMove: "Return it to finish development or stop an attack", why: "Material you cannot use is not an advantage.", source: "built from GM Path/model-games"),

        ChessTheoryCase(id: "pr-center", group: .principles, title: "Fight for the center", trigger: "You are choosing your first moves and no pieces are developed", thenMove: "Play e4, d4, c4, ...d5, or ...e5 and support the pawn", why: "Central pawns open diagonals and give pieces useful squares.", source: "https://www.chess.com/lessons/opening-principles"),
        ChessTheoryCase(id: "pr-develop", group: .principles, title: "Develop pieces, not pawns", trigger: "Your pieces are still on their starting squares", thenMove: "Bring out knights and bishops before pushing more pawns", why: "Pieces need squares before pawn advances can be supported.", source: "https://www.chess.com/lessons/opening-principles"),
        ChessTheoryCase(id: "pr-castle", group: .principles, title: "Castle early", trigger: "Your king is in the center after a few moves", thenMove: "Castle by move seven and connect the rooks", why: "The king is safer behind pawns and the rook joins the game.", source: "https://www.chess.com/lessons/opening-principles"),
        ChessTheoryCase(id: "pr-once", group: .principles, title: "Do not move one piece twice", trigger: "You want to move the same knight or bishop again", thenMove: "Develop a different piece unless the move is forced", why: "Repeating piece moves wastes tempo and delays castling.", source: "https://www.chess.com/lessons/opening-principles"),
        ChessTheoryCase(id: "pr-knights-first", group: .principles, title: "Knights before bishops", trigger: "You are choosing which piece to develop", thenMove: "Develop knights toward the center, then bishops to open diagonals", why: "Knights have fewer useful squares once pawns are fixed.", source: "https://www.chess.com/lessons/opening-principles"),
        ChessTheoryCase(id: "pr-plan", group: .principles, title: "Play with a plan", trigger: "You are about to make a move because it looks natural", thenMove: "Name the pawn break, outpost, or file your move supports", why: "A move without a plan cannot be improved later.", source: "https://www.chess.com/lessons/opening-principles"),
        ChessTheoryCase(id: "pr-threats", group: .principles, title: "Ask what the opponent threatens", trigger: "The opponent has developed a piece toward your position", thenMove: "Identify the threat before choosing your move", why: "Most opening losses come from ignoring a simple threat.", source: "https://www.chess.com/lessons/opening-principles"),
        ChessTheoryCase(id: "pr-pawn-weak", group: .principles, title: "Avoid needless pawn weakness", trigger: "You want to push a pawn that covers your king", thenMove: "Push only if it gains space or prepares development", why: "Opening pawns cannot move back and create permanent holes.", source: "https://www.chess.com/lessons/opening-principles"),

        ChessTheoryCase(id: "op-kings-pawn", group: .opening, title: "1.e4 choice", trigger: "White opens with the King's Pawn", thenMove: "Pick Sicilian, 1...e5, French, Caro-Kann, or Scandinavian now", why: "1.e4 attacks d5 and f5 and leads to tactical, open games.", source: "https://www.chess.com/openings/Kings-Pawn-Opening"),
        ChessTheoryCase(id: "op-sicilian", group: .opening, title: "Sicilian imbalance", trigger: "Black answers 1.e4 with 1...c5", thenMove: "Control d4 with a wing pawn and open the queen's diagonal", why: "The c-pawn fights for the center and creates an unbalanced position.", source: "https://www.chess.com/openings/Sicilian-Defense"),
        ChessTheoryCase(id: "op-scotch", group: .opening, title: "Scotch center", trigger: "White plays 3.d4 after 1.e4 e5 2.Nf3 Nc6", thenMove: "3...exd4 4.Nxd4 Nf6 5.Nc3 Bb4", why: "Open the center and develop with tempo instead of holding the pawn.", source: "https://www.chess.com/openings/Scotch-Game"),
        ChessTheoryCase(id: "op-vienna", group: .opening, title: "Vienna f4", trigger: "White plays 2.Nc3 and prepares f4", thenMove: "3.f4 exf4 4.Nf3 or answer ...d5 to hit the center", why: "Fight for e5 but watch the king diagonal a7-g1.", source: "https://www.chess.com/openings/Vienna-Game"),
        ChessTheoryCase(id: "op-scandi", group: .opening, title: "Scandinavian queen", trigger: "Black takes on d5 with the queen", thenMove: "3.Nc3 Qa5 4.d4 Nf6 5.Nf3 c6", why: "Support d5 with c6 and develop before moving the queen again.", source: "https://www.chess.com/openings/Scandinavian-Defense"),
        ChessTheoryCase(id: "op-alekhine", group: .opening, title: "Alekhine undermining", trigger: "White advances e5 and chases the knight", thenMove: "Hit e5 with ...Nc6 or ...d6 instead of running forever", why: "An overextended pawn chain becomes a target.", source: "https://www.chess.com/openings/Alekhines-Defense"),
        ChessTheoryCase(id: "op-pirc", group: .opening, title: "Pirc flexibility", trigger: "White builds a big center against ...g6 and ...d6", thenMove: "Prepare ...e5 or ...c5 after ...Nf6 and O-O", why: "Strike the center from the flank only when developed.", source: "https://www.chess.com/openings/Pirc-Defense-2.d4-Nf6"),
        ChessTheoryCase(id: "op-queens-gambit", group: .opening, title: "Queen's Gambit choice", trigger: "White plays 1.d4 d5 2.c4", thenMove: "Accept, play the Slav with ...c6, or decline with ...e6", why: "Each choice gives a different pawn structure and bishop plan.", source: "https://www.chess.com/openings/Queens-Gambit"),
        ChessTheoryCase(id: "op-nimzo", group: .opening, title: "Nimzo pin", trigger: "Black pins the c3 knight with ...Bb4", thenMove: "Decide early how to deal with the doubled c-pawns", why: "Giving up the bishop pair requires a clear structural plan.", source: "https://www.chess.com/openings/Nimzo-Indian-Defense"),
        ChessTheoryCase(id: "op-qid", group: .opening, title: "Queen's Indian pressure", trigger: "Black fianchettoes the light bishop on b7", thenMove: "Pressure d5 with ...Bb7 and prepare ...c5 or ...e5", why: "The long diagonal must be opened for the bishop to matter.", source: "https://www.chess.com/openings/Queens-Indian-Defense"),
        ChessTheoryCase(id: "op-catalan", group: .opening, title: "Catalan long diagonal", trigger: "White combines d4, c4, and g3 with Bg2", thenMove: "Take on c4 and hold it, or castle and challenge the center", why: "The g2 bishop is strong only while the center stays controlled.", source: "https://www.chess.com/openings/Catalan-Opening"),
        ChessTheoryCase(id: "op-bogo", group: .opening, title: "Bogo-Indian check", trigger: "Black checks with ...Bb4 early", thenMove: "Choose Nbd2 or Bd2, then fight for the center", why: "The check is a move-order tool, not a complete plan.", source: "https://www.chess.com/openings/Bogo-Indian-Defense"),
        ChessTheoryCase(id: "op-grunfeld", group: .opening, title: "Grünfeld center strike", trigger: "White builds a broad d4-e4 center", thenMove: "...Nxd5 and ...Bg7 attack the center before it consolidates", why: "The Grünfeld punishes an overextended pawn center.", source: "https://www.chess.com/openings/Grunfeld-Defense"),
        ChessTheoryCase(id: "op-dutch", group: .opening, title: "Dutch f5", trigger: "Black plays ...f5", thenMove: "Play for ...e5 or ...c5 and accept the king weakness", why: "The f5 pawn creates attacking chances and long-term weaknesses.", source: "https://www.chess.com/openings/Dutch-Defense"),
        ChessTheoryCase(id: "op-trompowsky", group: .opening, title: "Trompowsky pin", trigger: "White plays Bg5 before Nc3", thenMove: "...e6, ...c5, then ...h6 to ask the bishop", why: "Develop around the pin and only trade when the structure helps.", source: "https://www.chess.com/openings/Trompowsky-Attack"),
        ChessTheoryCase(id: "op-benko", group: .opening, title: "Benko a-file", trigger: "Black gives the b-pawn with ...b5", thenMove: "Accept with cxb5, then Black plays ...a6 and opens the a-file", why: "Black trades a pawn for lasting queenside pressure.", source: "https://www.chess.com/openings/Benko-Gambit"),
        ChessTheoryCase(id: "op-benoni", group: .opening, title: "Benoni flank break", trigger: "White has a wide center against ...c5", thenMove: "Accept the space deficit and strike with ...b5", why: "Flank pawns undermine a center that cannot easily advance.", source: "https://www.chess.com/openings/Benoni-Defense-Modern-Variation-4.Nc3-exd5-5.cxd5-d6"),
        ChessTheoryCase(id: "op-reti", group: .opening, title: "Réti flexibility", trigger: "White starts with Nf3 and c4", thenMove: "Choose the resulting Slav, English, or KIA structure by move five", why: "Flexibility matters only when it becomes a concrete plan.", source: "https://www.chess.com/openings/Reti-Opening"),
        ChessTheoryCase(id: "op-english", group: .opening, title: "English reversed Sicilian", trigger: "White opens with 1.c4", thenMove: "1...e5 gives reversed Sicilian plans; 1...c5 is symmetric", why: "The c-pawn changes the usual Sicilian tempi and structures.", source: "https://www.chess.com/openings/English-Opening"),
        ChessTheoryCase(id: "op-bird", group: .opening, title: "Bird weakening", trigger: "White plays 1.f4", thenMove: "Try From's Gambit 1...e5 or build ...d5 and ...Nf6", why: "The f4 pawn attacks e5 but weakens the king diagonal.", source: "https://www.chess.com/openings/Birds-Opening"),
        ChessTheoryCase(id: "op-kia", group: .opening, title: "KIA e4 break", trigger: "White has Nf3, g3, Bg2, and castled", thenMove: "Prepare d3, Nbd2, and e4 before Black takes the center", why: "The reversed King's Indian needs a central break to attack.", source: "https://www.chess.com/openings/Kings-Indian-Attack"),
        ChessTheoryCase(id: "op-kings-fianchetto", group: .opening, title: "Fianchetto with a center", trigger: "White plays 1.g3", thenMove: "Bg2, O-O, then d4, c4, or e4 according to Black", why: "A fianchetto without central counterplay gives Black a free center.", source: "https://www.chess.com/openings/Kings-Fianchetto-Opening"),
        ChessTheoryCase(id: "op-nimzo-larsen", group: .opening, title: "b3 long diagonal", trigger: "White plays 1.b3 and Bb2", thenMove: "Challenge with ...e5 or ...g6 and ...Bg7", why: "Pressure on the long diagonal must be met with a center plan.", source: "https://www.chess.com/openings/Nimzowitsch-Larsen-Attack"),
        ChessTheoryCase(id: "op-polish", group: .opening, title: "Polish wing support", trigger: "White plays 1.b4", thenMove: "Take the center with ...e5 or ...d5 and target b4", why: "Wing pawns need central support or become weak.", source: "https://www.chess.com/openings/Polish-Opening"),
        ChessTheoryCase(id: "op-grob", group: .opening, title: "Grob answer", trigger: "White plays 1.g4", thenMove: "Decline with ...d5 or accept and develop quickly", why: "The g4 pawn weakens White's king and cannot take back.", source: "https://www.chess.com/openings/Grob-Opening"),
        ChessTheoryCase(id: "op-french-tarrasch", group: .opening, title: "French Tarrasch", trigger: "White plays 3.Nd2", thenMove: "Develop ...Nf6, ...c5, and avoid a premature ...Bb4", why: "Nd2 avoids the pin and keeps a safe central wedge.", source: "https://www.chess.com/openings/French-Defense"),
        ChessTheoryCase(id: "op-french-winawer", group: .opening, title: "French Winawer", trigger: "White plays 3.Nc3 and Black answers ...Bb4", thenMove: "Trade bishop for knight, then choose a clear pawn structure", why: "The pin creates immediate imbalance and tactical play.", source: "https://www.chess.com/openings/French-Defense"),
        ChessTheoryCase(id: "op-ruy-exchange", group: .opening, title: "Ruy Exchange", trigger: "White plays Bxc6", thenMove: "Black takes the bishop pair and targets the d-pawn", why: "Doubled c-pawns are compensated by two bishops.", source: "https://www.chess.com/openings/Ruy-Lopez-Opening"),
        ChessTheoryCase(id: "op-ruy-marshall", group: .opening, title: "Marshall Attack", trigger: "Black plays ...d5 after castling in the Ruy", thenMove: "White returns the pawn and develops before grabbing", why: "A gambit against the king must be met by calm development.", source: "https://www.chess.com/openings/Ruy-Lopez-Opening"),
        ChessTheoryCase(id: "op-caro-advance", group: .opening, title: "Caro Advance break", trigger: "White plays 3.e5", thenMove: "...Bf5, ...e6, then ...c5 against the pawn chain base", why: "Free the light bishop before locking the structure.", source: "https://www.chess.com/openings/Caro-Kann-Defense"),

        ChessTheoryCase(id: "mg-iqp-detail", group: .middlegame, title: "IQP pawn break", trigger: "Your isolated queen pawn sits on d4 with open lines", thenMove: "Attack before trading; use d5 only at the right moment", why: "The IQP gives space but becomes weak in a simplified ending.", source: "built from middlegamePlans/iqp"),
        ChessTheoryCase(id: "mg-hanging-detail", group: .middlegame, title: "Hanging pawn timing", trigger: "Your c- and d-pawns stand side by side", thenMove: "Push one pawn with piece support and trade the other if needed", why: "A single break creates a passer; both pawns can become targets.", source: "built from middlegamePlans/hanging-pawns"),
        ChessTheoryCase(id: "mg-minority-detail", group: .middlegame, title: "Minority attack follow-up", trigger: "You created a weak c6 pawn with b4-b5", thenMove: "Fix it, blockade it, then attack it with pieces", why: "The pawn break is only the first stage of the plan.", source: "built from middlegamePlans/minority-attack"),
        ChessTheoryCase(id: "mg-backward", group: .middlegame, title: "Backward pawn", trigger: "A pawn cannot be defended by a pawn and sits behind its neighbors", thenMove: "Trade its defender or push it after supporting the square in front", why: "A backward pawn is a permanent target if the file opens.", source: "built from middlegamePlans/pawn-structure"),
        ChessTheoryCase(id: "mg-doubled", group: .middlegame, title: "Doubled pawns", trigger: "Two pawns occupy the same file", thenMove: "Use the open file for rooks or break one pawn to create a passer", why: "Doubled pawns are weak only when they cannot create activity.", source: "built from middlegamePlans/pawn-structure"),
        ChessTheoryCase(id: "mg-pawn-islands", group: .middlegame, title: "Pawn islands", trigger: "Your pawns are split into several isolated groups", thenMove: "Trade pieces and target one island with king and rook", why: "Fewer pawn islands mean fewer weaknesses to defend.", source: "built from endgameCases/two-weaknesses"),
        ChessTheoryCase(id: "mg-fianchetto-weak", group: .middlegame, title: "Attack a fianchetto", trigger: "The enemy bishop sits on g7 or b7 behind pawns", thenMove: "Trade the bishop or push h4/h5 to weaken the pawn shield", why: "The fianchetto king needs those pawns; remove the defender.", source: "built from middlegamePlans/kingside-pawn-storm"),
        ChessTheoryCase(id: "mg-opposite-bishops", group: .middlegame, title: "Opposite-color bishops", trigger: "Each side has a bishop on different color squares", thenMove: "Aim for positions where your bishop's pawns stand on its color", why: "Only one side can attack the pawns that matter.", source: "built from middlegamePlans/bishop-pair"),
        ChessTheoryCase(id: "mg-same-bishops", group: .middlegame, title: "Same-color bishops", trigger: "Both bishops move on the same color", thenMove: "Improve the king and create a second weakness", why: "Material alone rarely wins these positions.", source: "built from endgameCases/same-color-bishops"),
        ChessTheoryCase(id: "mg-knight-vs-bishop", group: .middlegame, title: "Knight versus bishop", trigger: "The pawn structure is locked or open", thenMove: "Keep the knight in blocked positions and the bishop in open ones", why: "The pawn structure decides which minor piece is better.", source: "built from endgameCases/bishop-vs-knight-open"),
        ChessTheoryCase(id: "mg-rook-lift", group: .middlegame, title: "Rook lift", trigger: "An open file is useless and the king needs attackers", thenMove: "Rf1-f3-f5 or Re1-e3-g3 with a clear target", why: "Rooks join an attack horizontally when files are closed.", source: "built from middlegamePlans/rook-seventh"),
        ChessTheoryCase(id: "mg-queen-invasion", group: .middlegame, title: "Queen invasion square", trigger: "A square inside the enemy position is undefended", thenMove: "Bring the queen there after forcing the defender to move", why: "An active queen creates threats that force passive defense.", source: "built from middlegamePlans/queen-activity"),
        ChessTheoryCase(id: "mg-trade-sequence", group: .middlegame, title: "Choose the trade", trigger: "Several captures are available", thenMove: "Trade the opponent's active piece, not your own best piece", why: "The right trade improves the remaining position for you.", source: "built from middlegamePlans/material-conversion"),
        ChessTheoryCase(id: "mg-weak-square", group: .middlegame, title: "Attack the weakest square", trigger: "The enemy king has one weak square or pawn", thenMove: "Bring more pieces to that square than the defender can match", why: "Local superiority beats a broad but unfocused attack.", source: "built from middlegamePlans/attack-calculation"),
        ChessTheoryCase(id: "mg-overprotect", group: .middlegame, title: "Overprotect the strong point", trigger: "You own a key outpost or advanced pawn", thenMove: "Defend it twice before advancing or attacking elsewhere", why: "A defended strong point restricts the opponent and supports the attack.", source: "built from middlegamePlans/knight-outpost"),
        ChessTheoryCase(id: "mg-centralize", group: .middlegame, title: "Centralize the king safely", trigger: "Pieces are off and the center is calm", thenMove: "Walk the king toward the center while watching checks", why: "An active king becomes a defending and attacking piece.", source: "built from endgameCases/activate-king"),
        ChessTheoryCase(id: "mg-tempo", group: .middlegame, title: "Spend tempi well", trigger: "You can make a forcing move or a quiet improving move", thenMove: "Choose the move that improves the worst piece or creates a threat", why: "Tempo gained by a useless check is tempo wasted.", source: "built from GM Path/forcing-moves"),
        ChessTheoryCase(id: "mg-initiative", group: .middlegame, title: "Keep the initiative", trigger: "The opponent must respond to every threat", thenMove: "Continue with the next threat instead of trading immediately", why: "The side that asks the questions controls the position.", source: "built from GM Path/model-games"),
        ChessTheoryCase(id: "mg-resistance", group: .middlegame, title: "Defend actively", trigger: "You are worse but can trade a pair of pieces", thenMove: "Trade the attacker or create a counterpawn break", why: "Passive waiting in a bad position gives no chances.", source: "built from middlegamePlans/defend-by-counterattack"),
        ChessTheoryCase(id: "mg-calc-branch", group: .middlegame, title: "Limit calculation branches", trigger: "A forcing line has several candidate replies", thenMove: "Calculate the most forcing reply first, then the quiet defense", why: "Ordering candidate moves prevents missed resources.", source: "built from GM Path/forcing-moves"),
        ChessTheoryCase(id: "mg-final-scan", group: .middlegame, title: "Final blunder scan", trigger: "You have chosen a candidate move", thenMove: "Check opponent checks, captures, and threats one last time", why: "A fixed final scan catches most one-move mistakes.", source: "built from GM Path/blunder-check")
    ]
}

enum ChessColor: String, CaseIterable {
    case white
    case black

    var opposite: ChessColor { self == .white ? .black : .white }
    var pawnDirection: Int { self == .white ? 1 : -1 }
    var homeRank: Int { self == .white ? 1 : 6 }
    var promotionRank: Int { self == .white ? 7 : 0 }
    var title: String { self == .white ? "White" : "Black" }
}

enum ChessKind: String, CaseIterable {
    case pawn
    case knight
    case bishop
    case rook
    case queen
    case king

    func glyph(for color: ChessColor) -> String {
        switch (self, color) {
        case (.king, .white): return "♔"
        case (.queen, .white): return "♕"
        case (.rook, .white): return "♖"
        case (.bishop, .white): return "♗"
        case (.knight, .white): return "♘"
        case (.pawn, .white): return "♙"
        case (.king, .black): return "♚"
        case (.queen, .black): return "♛"
        case (.rook, .black): return "♜"
        case (.bishop, .black): return "♝"
        case (.knight, .black): return "♞"
        case (.pawn, .black): return "♟"
        }
    }

    var sanLetter: String {
        switch self {
        case .pawn: return ""
        case .knight: return "N"
        case .bishop: return "B"
        case .rook: return "R"
        case .queen: return "Q"
        case .king: return "K"
        }
    }

    static func fromSAN(_ text: String) -> ChessKind? {
        switch text.uppercased() {
        case "N": return .knight
        case "B": return .bishop
        case "R": return .rook
        case "Q": return .queen
        case "K": return .king
        default: return nil
        }
    }
}

struct ChessPiece: Equatable, Hashable {
    let color: ChessColor
    let kind: ChessKind
}

struct ChessSquare: Equatable, Hashable {
    let file: Int
    let rank: Int

    var notation: String {
        let letter = Character(UnicodeScalar(97 + file)!)
        return "\(letter)\(rank + 1)"
    }

    static func parse(_ text: String) -> ChessSquare? {
        let bytes = Array(text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased().utf8)
        guard bytes.count == 2 else { return nil }
        guard bytes[0] >= 97 && bytes[0] <= 104 else { return nil }
        guard bytes[1] >= 49 && bytes[1] <= 56 else { return nil }
        return ChessSquare(file: Int(bytes[0] - 97), rank: Int(bytes[1] - 49))
    }
}

struct ChessMove: Equatable, Hashable {
    let from: ChessSquare
    let to: ChessSquare
    var promotion: ChessKind?
    var isCastle: Bool = false
    var isEnPassant: Bool = false
}

struct ChessPosition: Equatable {
    var pieces: [ChessSquare: ChessPiece] = [:]
    var turn: ChessColor = .white
    var castling: Set<Character> = ["K", "Q", "k", "q"]
    var enPassant: ChessSquare? = nil

    static func start() -> ChessPosition {
        var position = ChessPosition()
        let back: [ChessKind] = [.rook, .knight, .bishop, .queen, .king, .bishop, .knight, .rook]
        for file in 0..<8 {
            position.pieces[ChessSquare(file: file, rank: 0)] = ChessPiece(color: .white, kind: back[file])
            position.pieces[ChessSquare(file: file, rank: 1)] = ChessPiece(color: .white, kind: .pawn)
            position.pieces[ChessSquare(file: file, rank: 6)] = ChessPiece(color: .black, kind: .pawn)
            position.pieces[ChessSquare(file: file, rank: 7)] = ChessPiece(color: .black, kind: back[file])
        }
        return position
    }

    func piece(at square: ChessSquare) -> ChessPiece? { pieces[square] }

    func kingSquare(for color: ChessColor) -> ChessSquare? {
        pieces.first(where: { $0.value.color == color && $0.value.kind == .king })?.key
    }

    func inCheck(_ color: ChessColor) -> Bool {
        guard let king = kingSquare(for: color) else { return false }
        return isSquareAttacked(king, by: color.opposite)
    }

    var status: String {
        let available = legalMoves(for: turn)
        if available.isEmpty { return inCheck(turn) ? "Checkmate" : "Stalemate" }
        if inCheck(turn) { return "\(turn.title) is in check" }
        return "\(turn.title) to move"
    }

    private func valid(_ file: Int, _ rank: Int) -> Bool {
        file >= 0 && file < 8 && rank >= 0 && rank < 8
    }

    mutating func apply(_ move: ChessMove) {
        guard var moving = pieces.removeValue(forKey: move.from) else { return }

        if move.isEnPassant {
            let captured = ChessSquare(file: move.to.file, rank: move.from.rank)
            pieces.removeValue(forKey: captured)
        }

        if let promotion = move.promotion {
            moving = ChessPiece(color: moving.color, kind: promotion)
        }

        if move.isCastle {
            let rank = move.from.rank
            if move.to.file == 6 {
                let rookFrom = ChessSquare(file: 7, rank: rank)
                let rookTo = ChessSquare(file: 5, rank: rank)
                if let rook = pieces.removeValue(forKey: rookFrom) { pieces[rookTo] = rook }
            } else if move.to.file == 2 {
                let rookFrom = ChessSquare(file: 0, rank: rank)
                let rookTo = ChessSquare(file: 3, rank: rank)
                if let rook = pieces.removeValue(forKey: rookFrom) { pieces[rookTo] = rook }
            }
        }

        pieces[move.to] = moving

        if moving.kind == .king {
            if moving.color == .white {
                castling.remove("K")
                castling.remove("Q")
            } else {
                castling.remove("k")
                castling.remove("q")
            }
        }
        for right in cornerRights(for: move.from) + cornerRights(for: move.to) {
            castling.remove(right)
        }

        if moving.kind == .pawn && abs(move.to.rank - move.from.rank) == 2 {
            enPassant = ChessSquare(file: move.from.file, rank: (move.from.rank + move.to.rank) / 2)
        } else {
            enPassant = nil
        }

        turn = turn.opposite
    }

    private func cornerRights(for square: ChessSquare) -> [Character] {
        if square.file == 7 && square.rank == 0 { return ["K"] }
        if square.file == 0 && square.rank == 0 { return ["Q"] }
        if square.file == 7 && square.rank == 7 { return ["k"] }
        if square.file == 0 && square.rank == 7 { return ["q"] }
        return []
    }

    func isSquareAttacked(_ target: ChessSquare, by color: ChessColor) -> Bool {
        let pawnRank = target.rank - color.pawnDirection
        for fileOffset in [-1, 1] {
            let source = ChessSquare(file: target.file + fileOffset, rank: pawnRank)
            if valid(source.file, source.rank),
               let piece = pieces[source], piece.color == color, piece.kind == .pawn {
                return true
            }
        }

        let knightOffsets = [(1, 2), (2, 1), (-1, 2), (-2, 1), (1, -2), (2, -1), (-1, -2), (-2, -1)]
        for offset in knightOffsets {
            let source = ChessSquare(file: target.file + offset.0, rank: target.rank + offset.1)
            if valid(source.file, source.rank),
               let piece = pieces[source], piece.color == color, piece.kind == .knight {
                return true
            }
        }

        for fileOffset in -1...1 {
            for rankOffset in -1...1 {
                guard fileOffset != 0 || rankOffset != 0 else { continue }
                let source = ChessSquare(file: target.file + fileOffset, rank: target.rank + rankOffset)
                if valid(source.file, source.rank),
                   let piece = pieces[source], piece.color == color, piece.kind == .king {
                    return true
                }
            }
        }

        let diagonal = [(1, 1), (1, -1), (-1, 1), (-1, -1)]
        let orthogonal = [(1, 0), (-1, 0), (0, 1), (0, -1)]
        for direction in diagonal {
            if slider(from: target, direction: direction, by: color, kinds: [.bishop, .queen]) { return true }
        }
        for direction in orthogonal {
            if slider(from: target, direction: direction, by: color, kinds: [.rook, .queen]) { return true }
        }
        return false
    }

    private func slider(from target: ChessSquare, direction: (Int, Int), by color: ChessColor, kinds: [ChessKind]) -> Bool {
        var file = target.file + direction.0
        var rank = target.rank + direction.1
        while valid(file, rank) {
            let square = ChessSquare(file: file, rank: rank)
            if let piece = pieces[square] {
                return piece.color == color && kinds.contains(piece.kind)
            }
            file += direction.0
            rank += direction.1
        }
        return false
    }

    func legalMoves(for color: ChessColor) -> [ChessMove] {
        pseudoMoves(for: color).filter { move in
            var after = self
            after.apply(move)
            return !after.inCheck(color)
        }
    }

    func legalMoves(from square: ChessSquare) -> [ChessMove] {
        guard let piece = pieces[square] else { return [] }
        return legalMoves(for: piece.color).filter { $0.from == square }
    }

    private func pseudoMoves(for color: ChessColor) -> [ChessMove] {
        var result: [ChessMove] = []
        for (square, piece) in pieces where piece.color == color {
            switch piece.kind {
            case .pawn:
                result.append(contentsOf: pawnMoves(from: square, color: color))
            case .knight:
                for offset in [(1, 2), (2, 1), (-1, 2), (-2, 1), (1, -2), (2, -1), (-1, -2), (-2, -1)] {
                    let target = ChessSquare(file: square.file + offset.0, rank: square.rank + offset.1)
                    if valid(target.file, target.rank), pieces[target]?.color != color {
                        result.append(ChessMove(from: square, to: target))
                    }
                }
            case .king:
                for fileOffset in -1...1 {
                    for rankOffset in -1...1 {
                        guard fileOffset != 0 || rankOffset != 0 else { continue }
                        let target = ChessSquare(file: square.file + fileOffset, rank: square.rank + rankOffset)
                        if valid(target.file, target.rank), pieces[target]?.color != color {
                            result.append(ChessMove(from: square, to: target))
                        }
                    }
                }
                result.append(contentsOf: castlingMoves(from: square, color: color))
            case .bishop:
                result.append(contentsOf: slidingMoves(from: square, color: color, directions: [(1, 1), (1, -1), (-1, 1), (-1, -1)]))
            case .rook:
                result.append(contentsOf: slidingMoves(from: square, color: color, directions: [(1, 0), (-1, 0), (0, 1), (0, -1)]))
            case .queen:
                result.append(contentsOf: slidingMoves(from: square, color: color, directions: [(1, 1), (1, -1), (-1, 1), (-1, -1), (1, 0), (-1, 0), (0, 1), (0, -1)]))
            }
        }
        return result
    }

    private func pawnMoves(from square: ChessSquare, color: ChessColor) -> [ChessMove] {
        var result: [ChessMove] = []
        let direction = color.pawnDirection

        func appendPawnMove(to target: ChessSquare, enPassant: Bool = false) {
            if target.rank == color.promotionRank {
                for promotion in [ChessKind.queen, .rook, .bishop, .knight] {
                    result.append(ChessMove(from: square, to: target, promotion: promotion, isEnPassant: enPassant))
                }
            } else {
                result.append(ChessMove(from: square, to: target, isEnPassant: enPassant))
            }
        }

        let one = ChessSquare(file: square.file, rank: square.rank + direction)
        if valid(one.file, one.rank), pieces[one] == nil {
            appendPawnMove(to: one)
            let two = ChessSquare(file: square.file, rank: square.rank + direction * 2)
            if square.rank == color.homeRank, valid(two.file, two.rank), pieces[two] == nil {
                appendPawnMove(to: two)
            }
        }

        for fileOffset in [-1, 1] {
            let target = ChessSquare(file: square.file + fileOffset, rank: square.rank + direction)
            guard valid(target.file, target.rank) else { continue }
            if let victim = pieces[target], victim.color != color {
                appendPawnMove(to: target)
            } else if self.enPassant == target, pieces[target] == nil {
                appendPawnMove(to: target, enPassant: true)
            }
        }
        return result
    }

    private func slidingMoves(from square: ChessSquare, color: ChessColor, directions: [(Int, Int)]) -> [ChessMove] {
        var result: [ChessMove] = []
        for direction in directions {
            var file = square.file + direction.0
            var rank = square.rank + direction.1
            while valid(file, rank) {
                let target = ChessSquare(file: file, rank: rank)
                if let blocker = pieces[target] {
                    if blocker.color != color { result.append(ChessMove(from: square, to: target)) }
                    break
                }
                result.append(ChessMove(from: square, to: target))
                file += direction.0
                rank += direction.1
            }
        }
        return result
    }

    private func castlingMoves(from square: ChessSquare, color: ChessColor) -> [ChessMove] {
        guard square.file == 4, square.rank == (color == .white ? 0 : 7) else { return [] }
        guard !inCheck(color) else { return [] }
        var result: [ChessMove] = []
        let kingSideRight: Character = color == .white ? "K" : "k"
        let queenSideRight: Character = color == .white ? "Q" : "q"
        let rookRank = square.rank

        if castling.contains(kingSideRight),
           pieces[ChessSquare(file: 7, rank: rookRank)]?.color == color,
           pieces[ChessSquare(file: 7, rank: rookRank)]?.kind == .rook,
           pieces[ChessSquare(file: 5, rank: rookRank)] == nil,
           pieces[ChessSquare(file: 6, rank: rookRank)] == nil,
           !isSquareAttacked(ChessSquare(file: 5, rank: rookRank), by: color.opposite),
           !isSquareAttacked(ChessSquare(file: 6, rank: rookRank), by: color.opposite) {
            result.append(ChessMove(from: square, to: ChessSquare(file: 6, rank: rookRank), isCastle: true))
        }

        if castling.contains(queenSideRight),
           pieces[ChessSquare(file: 0, rank: rookRank)]?.color == color,
           pieces[ChessSquare(file: 0, rank: rookRank)]?.kind == .rook,
           pieces[ChessSquare(file: 1, rank: rookRank)] == nil,
           pieces[ChessSquare(file: 2, rank: rookRank)] == nil,
           pieces[ChessSquare(file: 3, rank: rookRank)] == nil,
           !isSquareAttacked(ChessSquare(file: 3, rank: rookRank), by: color.opposite),
           !isSquareAttacked(ChessSquare(file: 2, rank: rookRank), by: color.opposite) {
            result.append(ChessMove(from: square, to: ChessSquare(file: 2, rank: rookRank), isCastle: true))
        }
        return result
    }

    func san(for move: ChessMove) -> String {
        guard let piece = pieces[move.from] else { return "" }
        var base = ""

        if move.isCastle {
            base = move.to.file == 6 ? "O-O" : "O-O-O"
        } else {
            base = piece.kind.sanLetter
            let capture = pieces[move.to] != nil || move.isEnPassant
            if piece.kind == .pawn, capture {
                base.append(Character(UnicodeScalar(97 + move.from.file)!))
            } else if piece.kind != .pawn {
                let rivals = legalMoves(for: piece.color).filter { candidate in
                    candidate.to == move.to
                        && candidate.promotion == move.promotion
                        && pieces[candidate.from]?.kind == piece.kind
                }
                if rivals.count > 1 {
                    let sameFile = rivals.filter { $0.from.file == move.from.file }.count > 1
                    let sameRank = rivals.filter { $0.from.rank == move.from.rank }.count > 1
                    if !sameFile {
                        base.append(Character(UnicodeScalar(97 + move.from.file)!))
                    } else if !sameRank {
                        base.append(String(move.from.rank + 1))
                    } else {
                        base.append(move.from.notation)
                    }
                }
            }
            if capture { base.append("x") }
            base.append(move.to.notation)
            if let promotion = move.promotion { base.append("=\(promotion.sanLetter)") }
        }

        var after = self
        after.apply(move)
        if after.inCheck(after.turn) {
            base.append(after.legalMoves(for: after.turn).isEmpty ? "#" : "+")
        }
        return base
    }
}

enum ChessSequenceEngine {
    static func clean(_ raw: String) -> String {
        var text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if let range = text.range(of: "...") {
            text = String(text[range.upperBound...])
        } else if let dot = text.lastIndex(of: ".") {
            let prefix = String(text[..<dot])
            if !prefix.isEmpty, prefix.allSatisfy({ $0.isNumber }) {
                text = String(text[text.index(after: dot)...])
            }
        }
        text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        while let last = text.last, "+#!?".contains(last) {
            text.removeLast()
        }
        return text
    }

    static func destinationBytes(in text: String) -> Range<Int>? {
        let bytes = Array(text.utf8)
        guard bytes.count >= 2 else { return nil }
        for index in stride(from: bytes.count - 2, through: 0, by: -1) {
            if bytes[index] >= 97 && bytes[index] <= 104,
               bytes[index + 1] >= 49 && bytes[index + 1] <= 56 {
                return index..<(index + 2)
            }
        }
        return nil
    }

    static func looksLikeSAN(_ raw: String) -> Bool {
        let text = clean(raw)
        guard !text.isEmpty else { return false }
        if text.contains("O-O") || text.contains("0-0") { return true }
        guard destinationBytes(in: text) != nil else { return false }
        let allowed = "abcdefghNBRQKOx=12345678"
        return text.utf8.allSatisfy { byte in
            let scalar = UnicodeScalar(byte)
            return allowed.contains(Character(scalar))
        }
    }

    static func parseLine(_ text: String) -> [String] {
        let normalized = text.replacingOccurrences(of: ",", with: " ")
        return normalized
            .split(whereSeparator: { $0.isWhitespace })
            .map(String.init)
            .filter { looksLikeSAN($0) }
    }

    static func build(_ moves: [String]) -> (tokens: [String], positions: [ChessPosition]) {
        var positions = [ChessPosition.start()]
        var tokens: [String] = []
        for raw in moves {
            var next = positions[positions.count - 1]
            if apply(raw, to: &next) {
                positions.append(next)
                tokens.append(clean(raw))
            }
        }
        return (tokens, positions)
    }

    static func apply(_ raw: String, to position: inout ChessPosition) -> Bool {
        let text = clean(raw)
        guard !text.isEmpty else { return false }

        if text.contains("O-O-O") || text.contains("0-0-0") {
            guard let move = position.legalMoves(for: position.turn).first(where: { $0.isCastle && $0.to.file == 2 }) else { return false }
            position.apply(move)
            return true
        }
        if text.contains("O-O") || text.contains("0-0") {
            guard let move = position.legalMoves(for: position.turn).first(where: { $0.isCastle && $0.to.file == 6 }) else { return false }
            position.apply(move)
            return true
        }

        let bytes = Array(text.utf8)
        guard let destRange = destinationBytes(in: text) else { return false }
        let destination = ChessSquare(
            file: Int(bytes[destRange.lowerBound] - 97),
            rank: Int(bytes[destRange.lowerBound + 1] - 49)
        )

        let firstByte = bytes[0]
        let isPieceLetter = firstByte >= 65 && firstByte <= 90
        let pieceKind: ChessKind? = isPieceLetter ? ChessKind.fromSAN(String(UnicodeScalar(firstByte))) : nil
        let startIndex = pieceKind == nil ? 0 : 1
        let isCapture = bytes.contains(120)
        let hintBytes = Array(bytes[startIndex..<destRange.lowerBound].filter { $0 != 120 })
        let hint = String(decoding: hintBytes, as: UTF8.self)

        var promotion: ChessKind? = nil
        if let equal = bytes.firstIndex(of: 61), equal + 1 < bytes.count {
            promotion = ChessKind.fromSAN(String(UnicodeScalar(bytes[equal + 1])))
        }

        let candidates = position.legalMoves(for: position.turn).filter { move in
            guard move.to == destination else { return false }
            guard position.pieces[move.from]?.kind == (pieceKind ?? .pawn) else { return false }
            if isCapture {
                guard position.pieces[destination] != nil || move.isEnPassant else { return false }
            }
            if let required = promotion {
                guard move.promotion == required else { return false }
            }
            if hint.count == 1, let byte = hint.utf8.first {
                if byte >= 97 && byte <= 104 {
                    guard move.from.file == Int(byte - 97) else { return false }
                } else if byte >= 49 && byte <= 56 {
                    guard move.from.rank == Int(byte - 49) else { return false }
                }
            }
            return true
        }

        guard let move = candidates.first else { return false }
        position.apply(move)
        return true
    }
}

struct ChessSequencePreset: Identifiable, Hashable {
    let id: String
    let title: String
    let moves: String
    let source: String
    let note: String
}

extension ChessLabData {
    static let boardSequences: [ChessSequencePreset] = [
        ChessSequencePreset(id: "free-play", title: "Free play", moves: "", source: "https://www.chess.com/learn-how-to-play-chess", note: "Start from the initial position. Tap a piece, then a highlighted square."),
        ChessSequencePreset(id: "italian-giuoco", title: "Italian - Giuoco Piano", moves: "e4 e5 Nf3 Nc6 Bc4 Bc5 c3 d6 d3 Nf6 O-O", source: "https://www.chess.com/openings/Italian-Game", note: "Develop, castle, and keep the d4 break available."),
        ChessSequencePreset(id: "ruy-morphy", title: "Ruy Lopez - Morphy", moves: "e4 e5 Nf3 Nc6 Bb5 a6 Ba4 Nf6 O-O Be7 Re1 b5", source: "https://www.chess.com/openings/Ruy-Lopez-Opening", note: "Pressure e5, castle, and gain queenside space."),
        ChessSequencePreset(id: "ruy-berlin", title: "Ruy Lopez - Berlin", moves: "e4 e5 Nf3 Nc6 Bb5 Nf6 O-O Nxe4 d4 Nd6", source: "https://www.chess.com/openings/Ruy-Lopez-Opening", note: "Trade queens early and reach a solid endgame structure."),
        ChessSequencePreset(id: "sicilian-najdorf", title: "Sicilian - Najdorf", moves: "e4 c5 Nf3 d6 d4 cxd4 Nxd4 Nf6 Nc3 a6", source: "https://www.chess.com/openings/Sicilian-Defense-Najdorf-Variation", note: "Asymmetric counterplay with ...a6 and a later ...b5."),
        ChessSequencePreset(id: "sicilian-dragon", title: "Sicilian - Dragon", moves: "e4 c5 Nf3 d6 d4 cxd4 Nxd4 Nf6 Nc3 g6", source: "https://www.chess.com/openings/Sicilian-Defense-Dragon-Variation", note: "Fianchetto the king bishop and counter on the c-file."),
        ChessSequencePreset(id: "french-advance", title: "French - Advance", moves: "e4 e6 d4 d5 e5 c5 c3 Nc6 Nf3 Qb6", source: "https://www.chess.com/openings/French-Defense", note: "Black attacks the d4 pawn-chain base with ...c5."),
        ChessSequencePreset(id: "caro-classical", title: "Caro-Kann - Classical", moves: "e4 c6 d4 d5 Nc3 dxe4 Nxe4 Bf5", source: "https://www.chess.com/openings/Caro-Kann-Defense", note: "Free the light bishop before playing ...e6."),
        ChessSequencePreset(id: "queens-gambit", title: "Queen's Gambit Declined", moves: "d4 d5 c4 e6 Nc3 Nf6 Bg5 Be7 e3 O-O", source: "https://www.chess.com/openings/Queens-Gambit", note: "Build a solid wall and prepare ...c5 or ...e5."),
        ChessSequencePreset(id: "slav", title: "Slav Defense", moves: "d4 d5 c4 c6 Nc3 dxc4 a4 Bf5 e3 e6", source: "https://www.chess.com/openings/Slav-Defense", note: "Support d5 and develop the light bishop outside the chain."),
        ChessSequencePreset(id: "qga", title: "Queen's Gambit Accepted", moves: "d4 d5 c4 dxc4 Nf3 Nf6 e3 e6 Bxc4 c5", source: "https://www.chess.com/openings/Queens-Gambit", note: "Take the pawn but develop immediately."),
        ChessSequencePreset(id: "nimzo", title: "Nimzo-Indian", moves: "d4 Nf6 c4 e6 Nc3 Bb4 e3 O-O Bd3 d5", source: "https://www.chess.com/openings/Nimzo-Indian-Defense", note: "Pin the knight and challenge the center with ...d5."),
        ChessSequencePreset(id: "kings-indian", title: "King's Indian", moves: "d4 Nf6 c4 g6 Nc3 Bg7 e4 d6 Nf3 O-O", source: "https://www.chess.com/openings/Kings-Indian-Defense", note: "Let White build the big center, then strike with ...e5 or ...c5."),
        ChessSequencePreset(id: "london", title: "London System", moves: "d4 d5 Bf4 Nf6 e3 e6 Nf3 Bd6 Nbd2 O-O", source: "https://www.chess.com/openings/London-System", note: "A setup that must still challenge e4 and the center."),
        ChessSequencePreset(id: "english", title: "English Opening", moves: "c4 e5 Nc3 Nf6 g3 d5 cxd5 Nxd5 Bg2", source: "https://www.chess.com/openings/English-Opening", note: "Reversed Sicilian plans with the c-pawn already advanced."),
        ChessSequencePreset(id: "reti", title: "Réti Opening", moves: "Nf3 d5 c4 c6 g3 Nf6 Bg2 e6 O-O", source: "https://www.chess.com/openings/Reti-Opening", note: "Choose the resulting Slav, English, or KIA structure."),
        ChessSequencePreset(id: "kings-gambit", title: "King's Gambit", moves: "e4 e5 f4 exf4 Nf3 d6", source: "https://www.chess.com/openings/Kings-Gambit", note: "White offers a pawn to divert e5 and target f7."),
        ChessSequencePreset(id: "kia", title: "King's Indian Attack", moves: "Nf3 d5 g3 Nf6 Bg2 e6 O-O Be7 d3 O-O Nbd2 c5 e4", source: "https://www.chess.com/openings/Kings-Indian-Attack", note: "Fianchetto, castle, then prepare the e4 break."),
        ChessSequencePreset(id: "scandinavian", title: "Scandinavian Defense", moves: "e4 d5 exd5 Qxd5 Nc3 Qa5 d4 Nf6 Nf3 c6", source: "https://www.chess.com/openings/Scandinavian-Defense", note: "Support d5 with c6 and develop the bishop to f5."),
        ChessSequencePreset(id: "evans", title: "Evans Gambit", moves: "e4 e5 Nf3 Nc6 Bc4 Bc5 b4 Bb6 b5 Na5", source: "https://www.chess.com/openings/Italian-Game", note: "Declining is the practical choice; develop with ...Nf6 and ...d6."),
        ChessSequencePreset(id: "albin", title: "Albin Countergambit", moves: "d4 d5 c4 e5 dxe5 d4 e3", source: "https://www.chess.com/openings/Queens-Gambit", note: "Black answers the gambit with a central counter-gambit."),
        ChessSequencePreset(id: "benko", title: "Benko Gambit", moves: "d4 Nf6 c4 c5 d5 b5 cxb5 a6", source: "https://www.chess.com/openings/Benko-Gambit", note: "Trade the b-pawn for lasting a-file pressure."),
        ChessSequencePreset(id: "polish", title: "Polish Opening", moves: "b4 e5 Bb2 e4", source: "https://www.chess.com/openings/Polish-Opening", note: "Black answers the wing pawn with the center."),
        ChessSequencePreset(id: "nimzo-larsen", title: "Nimzo-Larsen Attack", moves: "b3 d5 Bb2 Nf6 e3 g6", source: "https://www.chess.com/openings/Nimzowitsch-Larsen-Attack", note: "Pressure the long diagonal while Black builds a center."),
        ChessSequencePreset(id: "grob", title: "Grob Opening", moves: "g4 d5 Bg2 e5", source: "https://www.chess.com/openings/Grob-Opening", note: "The g-pawn attacks the wing but weakens the king."),
        ChessSequencePreset(id: "pawn-endgame", title: "Opposition drill", moves: "e4 e5 Ke2 Ke7 Ke3 Ke6 Kd3 Kd6 Kd4", source: "https://www.chess.com/endgames", note: "Walk the king into the opposition before advancing the pawn."),
        ChessSequencePreset(id: "four-knights", title: "Four Knights Game", moves: "e4 e5 Nf3 Nc6 Nc3 Nf6 Bb5 Bb4 O-O O-O", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "vienna", title: "Vienna Game", moves: "e4 e5 Nc3 Nf6 f4 d5 exd5 Nxd5 Nxd5 Qxd5 Qf3", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "danish", title: "Danish Gambit", moves: "e4 e5 d4 exd4 c3 dxc3 Bc4 cxb2 Bxb2 Nc6 Nf3", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "philidor", title: "Philidor Defense", moves: "e4 e5 Nf3 d6 d4 Nd7 Bc4 c6 O-O Be7 Nc3 Ngf6", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "sicilian-classical", title: "Sicilian Classical", moves: "e4 c5 Nf3 d6 d4 cxd4 Nxd4 Nf6 Nc3 Nc6 Bb5 a6 Ba4 e5", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "sicilian-taimanov", title: "Sicilian Taimanov", moves: "e4 c5 Nf3 e6 d4 cxd4 Nxd4 Nc6 Nc3 Qc7 Be3 a6", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "sicilian-kan", title: "Sicilian Kan", moves: "e4 c5 Nf3 e6 d4 cxd4 Nxd4 a6 Nc3 Qc7 Be2 b5", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "accelerated-dragon", title: "Accelerated Dragon", moves: "e4 c5 Nf3 Nc6 d4 cxd4 Nxd4 g6 Nc3 Bg7 Be3 Nf6", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "modern-defense", title: "Modern Defense", moves: "e4 g6 d4 Bg7 Nf3 d6 Nc3 Nf6 Be2 O-O", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "smith-morra", title: "Smith-Morra Gambit", moves: "e4 c5 Nf3 Nc6 d4 cxd4 c3 dxc3 Nxc3 d6 Bc4 e6 O-O", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "semi-slav", title: "Semi-Slav Defense", moves: "d4 d5 c4 e6 Nc3 c6 Nf3 Nf6 e3 Bd6 Bd3 O-O O-O", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "benoni", title: "Benoni Defense", moves: "d4 Nf6 c4 e6 Nf3 c5 d5 exd5 cxd5 d6 Nc3 g6 g3 Bg7", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "dutch", title: "Dutch Defense", moves: "d4 f5 c4 Nf6 Nc3 e6 Nf3 Be7 e3 O-O Bd3 d6 O-O", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "bogo-indian", title: "Bogo-Indian Defense", moves: "d4 Nf6 c4 e6 Nf3 Bb4+ Nbd2 O-O e3 c5", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "old-indian", title: "Old Indian Defense", moves: "d4 Nf6 c4 d6 Nc3 e5 d5 a5 Nf3 Na6 e4", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "trompowsky", title: "Trompowsky Attack", moves: "d4 Nf6 Bg5 e6 e3 c5 c3 Qb6 Qc2 Nc6 Nd2", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "jobava-london", title: "Jobava London", moves: "d4 d5 Nc3 Nf6 Bf4 e6 e3 Bd6 Nf3 O-O Bd3 c5", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "italian", title: "Italian Game", moves: "e4 e5 Nf3 Nc6 Bc4 Bc5 c3 d6 d3 Nf6 O-O", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "ruy-lopez", title: "Ruy Lopez", moves: "e4 e5 Nf3 Nc6 Bb5 a6 Ba4 Nf6 O-O Be7 Re1 b5", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "scotch", title: "Scotch Game", moves: "e4 e5 Nf3 Nc6 d4 exd4 Nxd4 Nf6 Nc3 Bb4", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "petroff", title: "Petroff Defense", moves: "e4 e5 Nf3 Nf6 Nxe5 d6 Nf3 Nxe4 d4 d5 Bd3 Be7 O-O", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "sicilian-sveshnikov", title: "Sicilian Sveshnikov", moves: "e4 c5 Nf3 Nc6 d4 cxd4 Nxd4 Nf6 Nc3 e5 Ndb5 d6 Bg5 a6 Na3", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "french", title: "French Defense", moves: "e4 e6 d4 d5 Nc3 Bb4 e5 c5 a3 Bxc3+ bxc3 Ne7", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "caro-kann", title: "Caro-Kann Defense", moves: "e4 c6 d4 d5 Nc3 dxe4 Nxe4 Bf5 Ng3 Bg6 h4 h5", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "pirc", title: "Pirc Defense", moves: "e4 d6 d4 Nf6 Nc3 g6 Be3 Bg7 Qd2 O-O O-O-O c6", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "alekhine", title: "Alekhine Defense", moves: "e4 Nf6 e5 Nd5 d4 d6 Nf3 e6 Bd3 Be7 O-O", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "nimzo-indian", title: "Nimzo-Indian Defense", moves: "d4 Nf6 c4 e6 Nc3 Bb4 e3 O-O Bd3 d5 Nf3 c5", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "queens-indian", title: "Queen's Indian Defense", moves: "d4 Nf6 c4 e6 Nf3 b6 g3 Bb7 Bg2 Be7 O-O O-O Nc3 d5", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "qgd", title: "Queen's Gambit Declined", moves: "d4 d5 c4 e6 Nc3 Nf6 Bg5 Be7 e3 O-O Nf3 h6 Bh4 b6", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "grunfeld", title: "Grünfeld Defense", moves: "d4 Nf6 c4 g6 Nc3 d5 cxd5 Nxd5 e4 Nxc3 bxc3 Bg7", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "colle", title: "Colle System", moves: "d4 d5 Nf3 Nf6 e3 e6 c3 Bd6 Nbd2 O-O Bd3 c5 O-O", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "catalan", title: "Catalan", moves: "d4 Nf6 c4 e6 Nf3 d5 g3 dxc4 Bg2 Nc6 O-O Be7", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "birds", title: "Bird's Opening", moves: "f4 d5 Nf3 Nf6 e3 g6 b3 Bg7 Bb2 O-O Be2 c5", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "black-e4-answers", title: "Black Answers to 1.e4", moves: "e4 c5 Nf3 d6 d4 cxd4 Nxd4 Nf6 Nc3 a6", source: "https://www.chess.com/lessons/opening-principles", note: "Recognition line: this trains the Sicilian branch; other first answers are listed in the opening card."),
        ChessSequencePreset(id: "black-d4-answers", title: "Black Answers to 1.d4", moves: "d4 d5 c4 e6 Nc3 Nf6", source: "https://www.chess.com/lessons/opening-principles", note: "Recognition line: this trains the Queen's Gambit branch; other first answers are listed in the opening card."),
        ChessSequencePreset(id: "evans-gambit", title: "Evans Gambit", moves: "e4 e5 Nf3 Nc6 Bc4 Bc5 b4 Bb6 b5 Na5", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "queens-gambit-accepted", title: "Queen's Gambit Accepted", moves: "d4 d5 c4 dxc4 Nf3 Nf6 e3 e6 Bxc4 c5", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "albin-countergambit", title: "Albin Countergambit", moves: "d4 d5 c4 e5 dxe5 d4 e3", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "queens-pawn-opening", title: "Queen's Pawn Opening", moves: "d4 d5 Nf3 Nf6 e3 e6 Bd3 c5 c3", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "st-george", title: "St George Defense", moves: "e4 a6 d4 b5 Nf3 Bb7 Bd3 e6 O-O Nf6 c3 Bd6 Nbd2 O-O", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "kings-fianchetto", title: "King's Fianchetto Opening", moves: "g3 d5 Bg2 Nf6 Nf3 e6 O-O Be7 d3 O-O Nbd2 c5", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "kings-pawn-opening", title: "King's Pawn Opening", moves: "e4 c5 Nf3 d6 d4 cxd4 Nxd4 Nf6 Nc3 a6", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory."),
        ChessSequencePreset(id: "kings-indian-attack", title: "King's Indian Attack", moves: "Nf3 d5 g3 Nf6 Bg2 e6 O-O Be7 d3 O-O Nbd2 c5 e4", source: "https://www.chess.com/openings", note: "Recognition line: hide the move list and play each move from memory.")
    ]
}

struct ChessBoardView: View {
    let position: ChessPosition
    var interactiveColor: ChessColor? = nil
    var isEnabled: Bool = true
    let onMove: (ChessMove, String) -> Void

    @State private var selected: ChessSquare? = nil
    @State private var promotionFrom: ChessSquare? = nil
    @State private var promotionTo: ChessSquare? = nil

    private var legalTargets: [ChessSquare] {
        guard let selected = selected else { return [] }
        return position.legalMoves(from: selected).map { $0.to }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geometry in
                let side = geometry.size.width
                VStack(spacing: 0) {
                    ForEach(0..<8, id: \.self) { row in
                        HStack(spacing: 0) {
                            ForEach(0..<8, id: \.self) { column in
                                let square = ChessSquare(file: column, rank: 7 - row)
                                squareView(square: square, side: side, row: row, column: column)
                            }
                        }
                    }
                }
                .frame(width: side, height: side)
                .clipShape(RoundedRectangle(cornerRadius: 4))
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.primary.opacity(0.35), lineWidth: 1))
            }
            .aspectRatio(1, contentMode: .fit)

            if promotionFrom != nil {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Choose promotion")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(RahhStyle.accent)
                    HStack(spacing: 6) {
                        ForEach([ChessKind.queen, .rook, .bishop, .knight], id: \.self) { kind in
                            Button(action: { selectPromotion(kind) }) {
                                VStack(spacing: 2) {
                                    Text(kind.glyph(for: position.turn))
                                        .font(.title3)
                                    Text(kind.sanLetter.isEmpty ? "Q" : kind.sanLetter)
                                        .font(.caption2.weight(.bold))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 6)
                                .background(Color(.tertiarySystemBackground))
                                .cornerRadius(5)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            HStack {
                Label(position.status, systemImage: "circle.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.primary)
                Spacer(minLength: 0)
                if let selected = selected {
                    Text("\(selected.notation) selected")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
    }

    private func squareView(square: ChessSquare, side: CGFloat, row: Int, column: Int) -> some View {
        let light = (row + column) % 2 == 0
        let isSelected = selected == square
        let isTarget = legalTargets.contains(square)
        return ZStack {
            Rectangle()
                .fill(light ? Color(red: 0.88, green: 0.81, blue: 0.66) : Color(red: 0.36, green: 0.45, blue: 0.30))
            if isSelected {
                Rectangle()
                    .fill(Color.yellow.opacity(0.42))
            }
            if isTarget {
                Circle()
                    .fill(Color.green.opacity(0.55))
                    .frame(width: side / 11, height: side / 11)
            }
            if let piece = position.pieces[square] {
                Text(piece.kind.glyph(for: piece.color))
                    .font(.system(size: max(15, side / 8 * 0.70)))
                    .foregroundColor(piece.color == .white ? .white : .black)
                    .shadow(color: piece.color == .white ? Color.black.opacity(0.9) : Color.clear, radius: 0.7, x: 0, y: 0.7)
            }
            if column == 0 {
                Text("\(square.rank + 1)")
                    .font(.system(size: max(8, side / 24)))
                    .foregroundColor(light ? Color.black.opacity(0.55) : Color.white.opacity(0.75))
                    .padding(2)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
            if row == 7 {
                Text(Character(UnicodeScalar(97 + square.file)!).uppercased())
                    .font(.system(size: max(8, side / 24)))
                    .foregroundColor(light ? Color.black.opacity(0.55) : Color.white.opacity(0.75))
                    .padding(2)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            }
        }
        .frame(width: side / 8, height: side / 8)
        .contentShape(Rectangle())
        .onTapGesture { tap(square) }
    }

    private func tap(_ square: ChessSquare) {
        guard isEnabled, promotionFrom == nil else { return }

        if let from = selected {
            if from == square {
                selected = nil
                return
            }
            let moves = position.legalMoves(from: from).filter { $0.to == square }
            if !moves.isEmpty {
                if moves.count > 1, moves.allSatisfy({ $0.promotion != nil }) {
                    promotionFrom = from
                    promotionTo = square
                } else if let move = moves.first(where: { $0.promotion == nil }) ?? moves.first {
                    onMove(move, position.san(for: move))
                }
                selected = nil
                return
            }
        }

        if let piece = position.pieces[square],
           piece.color == position.turn,
           interactiveColor == nil || piece.color == interactiveColor {
            selected = square
        } else {
            selected = nil
        }
    }

    private func selectPromotion(_ kind: ChessKind) {
        guard let from = promotionFrom, let to = promotionTo else { return }
        let move = ChessMove(from: from, to: to, promotion: kind)
        onMove(move, position.san(for: move))
        promotionFrom = nil
        promotionTo = nil
        selected = nil
    }
}

struct ChessSequenceBoardView: View {
    let title: String
    let initialMoves: [String]
    let source: String
    let note: String

    @State private var tokens: [String]
    @State private var positions: [ChessPosition]
    @State private var index: Int

    init(title: String, initialMoves: [String], source: String, note: String) {
        self.title = title
        self.initialMoves = initialMoves
        self.source = source
        self.note = note
        let built = ChessSequenceEngine.build(initialMoves)
        _tokens = State(initialValue: built.tokens)
        _positions = State(initialValue: built.positions)
        _index = State(initialValue: built.positions.count - 1)
    }

    private var currentPosition: ChessPosition {
        positions[min(max(index, 0), positions.count - 1)]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.subheadline.weight(.bold))
                    Text(note)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                Spacer(minLength: 0)
            }

            ChessBoardView(position: currentPosition) { move, san in
                extendLine(with: move, san: san)
            }

            HStack(spacing: 6) {
                Button(action: { index = 0 }) { Image(systemName: "backward.end.fill") }
                Button(action: { if index > 0 { index -= 1 } }) { Image(systemName: "chevron.left") }
                Button(action: { if index < positions.count - 1 { index += 1 } }) { Image(systemName: "chevron.right") }
                Button(action: { index = positions.count - 1 }) { Image(systemName: "forward.end.fill") }
                Spacer(minLength: 0)
                Text("\(index)/\(max(0, positions.count - 1))")
                    .font(.caption2.monospaced())
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.borderless)
            .font(.caption)
            .foregroundColor(RahhStyle.accent)

            if !tokens.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 5) {
                        ForEach(tokens.indices, id: \.self) { moveIndex in
                            Button(action: { index = moveIndex + 1 }) {
                                Text(tokens[moveIndex])
                                    .font(.caption.monospaced().weight(index == moveIndex + 1 ? .bold : .regular))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 5)
                                    .background(index == moveIndex + 1 ? RahhStyle.accent.opacity(0.22) : Color(.tertiarySystemBackground))
                                    .foregroundColor(index == moveIndex + 1 ? RahhStyle.accent : .primary)
                                    .cornerRadius(4)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            HStack(alignment: .top, spacing: 6) {
                Text("SOURCE")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(.blue)
                if let url = URL(string: source) {
                    Link(source.replacingOccurrences(of: "https://www.", with: ""), destination: url)
                        .font(.caption2)
                        .foregroundColor(.blue)
                        .lineLimit(1)
                } else {
                    Text(source)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .rahhPanel()
    }

    private func extendLine(with move: ChessMove, san: String) {
        let keptPositions = Array(positions.prefix(index + 1))
        let keptTokens = Array(tokens.prefix(index))
        var next = keptPositions[keptPositions.count - 1]
        next.apply(move)
        positions = keptPositions + [next]
        tokens = keptTokens + [san]
        index = positions.count - 1
    }
}

struct ChessTheoryDetailView: View {
    let rule: ChessTheoryCase

    private var matchingPreset: ChessSequencePreset? {
        if let exact = ChessLabData.boardSequences.first(where: { $0.id == rule.id }) {
            return exact
        }
        guard let page = URL(string: rule.source)?.lastPathComponent, !page.isEmpty else { return nil }
        return ChessLabData.boardSequences.first { preset in
            guard let presetPage = URL(string: preset.source)?.lastPathComponent else { return false }
            return presetPage == page
        }
    }

    private func playableMoves(in raw: String) -> [String]? {
        let parsed = ChessSequenceEngine.parseLine(raw)
        let built = ChessSequenceEngine.build(parsed)
        return built.tokens.isEmpty ? nil : built.tokens
    }

    private var initialMoves: [String] {
        if let preset = matchingPreset, let moves = playableMoves(in: preset.moves) {
            return moves
        }
        if let moves = playableMoves(in: rule.thenMove) { return moves }
        if let moves = playableMoves(in: rule.trigger) { return moves }
        return ["e4", "e5", "Nf3", "Nc6", "Bc4", "Bc5", "c3", "d6", "d3", "Nf6", "O-O"]
    }

    private var presetNote: String {
        if let preset = matchingPreset {
            return preset.note
        }
        if playableMoves(in: rule.thenMove) != nil {
            return "Sequence read from the THEN move. Jump through it, then play any legal move from the current position."
        }
        if playableMoves(in: rule.trigger) != nil {
            return "Sequence read from the IF position. Jump through it, then play any legal move from the current position."
        }
        return "This rule is positional, so a legal Italian setup is loaded. Use the board to test the idea, then extend the line yourself."
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Image(systemName: rule.group.icon)
                            .foregroundColor(rule.group.color)
                        Text(rule.group.title)
                            .font(.caption2.weight(.bold))
                            .foregroundColor(rule.group.color)
                    }
                    Text(rule.title)
                        .font(.title3.weight(.bold))
                    ruleLine(label: "IF", color: .orange, text: rule.trigger)
                    ruleLine(label: "THEN", color: RahhStyle.mint, text: rule.thenMove)
                    ruleLine(label: "WHY", color: RahhStyle.accent, text: rule.why)
                }

                ChessSequenceBoardView(
                    title: "\(rule.title) - sequence board",
                    initialMoves: initialMoves,
                    source: rule.source,
                    note: presetNote
                )
            }
            .padding()
        }
        .navigationTitle(rule.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func ruleLine(label: String, color: Color, text: String) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Text(label)
                .font(.caption2.weight(.bold))
                .foregroundColor(color)
            Text(text)
                .font(.caption)
                .foregroundColor(.secondary)
            Spacer(minLength: 0)
        }
    }
}

struct ChessOpeningRecognitionView: View {
    let opening: ChessOpening

    @State private var tokens: [String]
    @State private var positions: [ChessPosition]
    @State private var index: Int
    @State private var message: String
    @State private var revealAll: Bool = false

    private let source: String

    init(opening: ChessOpening) {
        self.opening = opening
        let preset = ChessLabData.boardSequences.first { $0.id == opening.id }
        let rawMoves = preset?.moves ?? opening.moves
        let built = ChessSequenceEngine.build(ChessSequenceEngine.parseLine(rawMoves))
        _tokens = State(initialValue: built.tokens)
        _positions = State(initialValue: built.positions)
        _index = State(initialValue: 0)
        _message = State(initialValue: "Play the first move on the board. The move list is hidden.")
        source = preset?.source ?? "https://www.chess.com/openings"
    }

    private var currentPosition: ChessPosition {
        positions[min(max(index, 0), positions.count - 1)]
    }

    private var expectedMove: String? {
        index < tokens.count ? tokens[index] : nil
    }

    private var complete: Bool { index >= tokens.count }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Label("Sequence recognition", systemImage: "brain.head.profile")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(RahhStyle.mint)
                    Text(opening.name)
                        .font(.title3.weight(.bold))
                    Text("Look at the position and play the next move from memory. The line is checked against this opening's sequence.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                HStack {
                    Text("Progress \(index)/\(tokens.count)")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(.secondary)
                    Spacer(minLength: 0)
                    if complete {
                        Label("Complete", systemImage: "checkmark.seal.fill")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(RahhStyle.mint)
                    }
                }

                ChessBoardView(position: currentPosition) { _, san in
                    submit(san)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Move line")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(RahhStyle.accent)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            ForEach(tokens.indices, id: \.self) { moveIndex in
                                let label = moveLabel(moveIndex)
                                Text(revealAll || moveIndex < index ? label : "?")
                                    .font(.caption.monospaced().weight(moveIndex == index ? .bold : .regular))
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 5)
                                    .background(moveIndex == index ? RahhStyle.mint.opacity(0.20) : Color(.tertiarySystemBackground))
                                    .foregroundColor(moveIndex == index ? RahhStyle.mint : .primary)
                                    .cornerRadius(4)
                            }
                        }
                    }
                }

                HStack(spacing: 8) {
                    Button(action: revealNext) {
                        Label("Hint", systemImage: "lightbulb.fill")
                            .font(.caption.weight(.bold))
                    }
                    .buttonStyle(.borderless)
                    Button(action: { revealAll.toggle() }) {
                        Label(revealAll ? "Hide line" : "Show line", systemImage: revealAll ? "eye.slash" : "eye.fill")
                            .font(.caption.weight(.bold))
                    }
                    .buttonStyle(.borderless)
                    Button(action: restart) {
                        Label("Restart", systemImage: "arrow.counterclockwise")
                            .font(.caption.weight(.bold))
                    }
                    .buttonStyle(.borderless)
                }
                .foregroundColor(RahhStyle.accent)

                Text(message)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .rahhPanel()

                HStack(alignment: .top, spacing: 6) {
                    Text("SRC")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(.blue)
                    if let url = URL(string: source) {
                        Link(source.replacingOccurrences(of: "https://www.", with: ""), destination: url)
                            .font(.caption2)
                            .foregroundColor(.blue)
                            .lineLimit(1)
                    } else {
                        Text(source)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Recognition")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func moveLabel(_ moveIndex: Int) -> String {
        let number = moveIndex / 2 + 1
        return moveIndex % 2 == 0 ? "\(number). \(tokens[moveIndex])" : "\(number)... \(tokens[moveIndex])"
    }

    private func normalized(_ san: String) -> String {
        san.replacingOccurrences(of: "+", with: "")
            .replacingOccurrences(of: "#", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func submit(_ san: String) {
        guard let expected = expectedMove else {
            message = "Sequence complete. Restart to practice again."
            return
        }
        if normalized(san) == normalized(expected) {
            index += 1
            message = complete ? "Correct. Sequence complete." : "Correct. Play the next move."
        } else {
            message = "That is legal, but not the opening line. Try again or tap Hint."
        }
    }

    private func revealNext() {
        guard let expected = expectedMove else {
            message = "Sequence complete. Restart to practice again."
            return
        }
        message = "Move \(index + 1) is \(expected)."
        index += 1
    }

    private func restart() {
        index = 0
        revealAll = false
        message = "Play the first move on the board. The move list is hidden."
    }
}

extension ChessPosition {
    static func fromFEN(_ fen: String) -> ChessPosition? {
        let parts = fen.split(separator: " ")
        guard parts.count >= 2 else { return nil }
        let rows = parts[0].split(separator: "/")
        guard rows.count == 8 else { return nil }

        var position = ChessPosition()
        position.pieces = [:]

        for (rowIndex, row) in rows.enumerated() {
            let rank = 7 - rowIndex
            var file = 0
            for character in row {
                let text = String(character)
                if let empty = character.wholeNumberValue, empty >= 1, empty <= 8 {
                    file += empty
                    continue
                }
                guard file < 8 else { return nil }
                let color: ChessColor = text == text.uppercased() ? .white : .black
                let kind: ChessKind
                switch text.uppercased() {
                case "K": kind = .king
                case "Q": kind = .queen
                case "R": kind = .rook
                case "B": kind = .bishop
                case "N": kind = .knight
                case "P": kind = .pawn
                default: return nil
                }
                position.pieces[ChessSquare(file: file, rank: rank)] = ChessPiece(color: color, kind: kind)
                file += 1
            }
            guard file == 8 else { return nil }
        }

        position.turn = String(parts[1]) == "b" ? .black : .white
        position.castling = []
        if parts.count > 2 {
            for character in parts[2] where "KQkq".contains(String(character)) {
                position.castling.insert(character)
            }
        }
        if parts.count > 3, let square = ChessSquare.parse(String(parts[3])) {
            position.enPassant = square
        }
        return position
    }

    var fen: String {
        func letter(_ piece: ChessPiece) -> String {
            let base: String
            switch piece.kind {
            case .king: base = "k"
            case .queen: base = "q"
            case .rook: base = "r"
            case .bishop: base = "b"
            case .knight: base = "n"
            case .pawn: base = "p"
            }
            return piece.color == .white ? base.uppercased() : base
        }

        var rows: [String] = []
        for rank in stride(from: 7, through: 0, by: -1) {
            var row = ""
            var empty = 0
            for file in 0..<8 {
                if let piece = pieces[ChessSquare(file: file, rank: rank)] {
                    if empty > 0 {
                        row += String(empty)
                        empty = 0
                    }
                    row += letter(piece)
                } else {
                    empty += 1
                }
            }
            if empty > 0 { row += String(empty) }
            rows.append(row)
        }

        let rightsText = self.castling.map { String($0) }.sorted().joined()
        return "\(rows.joined(separator: "/")) \(turn == .white ? "w" : "b") \(rightsText.isEmpty ? "-" : rightsText) \(enPassant?.notation ?? "-") 0 1"
    }
}

enum ChessMoveTag: String, CaseIterable {
    case brilliant
    case best
    case good
    case inaccuracy
    case mistake
    case blunder

    var title: String {
        switch self {
        case .brilliant: return "Brilliant"
        case .best: return "Best"
        case .good: return "Good"
        case .inaccuracy: return "Inaccuracy"
        case .mistake: return "Mistake"
        case .blunder: return "Blunder"
        }
    }

    var icon: String {
        switch self {
        case .brilliant: return "sparkles"
        case .best: return "star.fill"
        case .good: return "checkmark.circle.fill"
        case .inaccuracy: return "exclamationmark.circle"
        case .mistake: return "exclamationmark.triangle.fill"
        case .blunder: return "xmark.octagon.fill"
        }
    }

    var color: Color {
        switch self {
        case .brilliant: return .purple
        case .best: return RahhStyle.mint
        case .good: return .blue
        case .inaccuracy: return .orange
        case .mistake: return .red
        case .blunder: return .red
        }
    }
}

struct ChessHeuristic {
    static func material(_ position: ChessPosition) -> Int {
        var total = 0
        for piece in position.pieces.values {
            let value: Int
            switch piece.kind {
            case .pawn: value = 10
            case .knight, .bishop: value = 30
            case .rook: value = 50
            case .queen: value = 90
            case .king: value = 0
            }
            total += piece.color == .white ? value : -value
        }
        return total
    }

    static func mobility(_ position: ChessPosition, for color: ChessColor) -> Int {
        position.legalMoves(for: color).count
    }

    static func tag(before: ChessPosition, after: ChessPosition, mover: ChessColor) -> ChessMoveTag {
        let sign = mover == .white ? 1 : -1
        let swing = (material(after) - material(before)) * sign
        let beforeMobility = mobility(before, for: mover)
        let afterMobility = mobility(after, for: mover.opposite)
        let givesCheck = after.inCheck(mover.opposite)
        let isMate = givesCheck && after.legalMoves(for: mover.opposite).isEmpty

        if isMate || swing >= 30 { return .brilliant }
        if swing >= 10 { return .best }
        if swing <= -30 { return .blunder }
        if swing <= -10 { return .mistake }
        if swing < 0 { return .inaccuracy }
        if givesCheck && afterMobility >= beforeMobility / 2 { return .best }
        if afterMobility < beforeMobility / 3 { return .inaccuracy }
        return .good
    }
}

struct ChessPlayView: View {
    @EnvironmentObject private var store: ChessSaveStore
    @State private var positions: [ChessPosition] = [ChessPosition.start()]
    @State private var sans: [String] = []
    @State private var tags: [ChessMoveTag] = []
    @State private var whiteClock: Int = 600
    @State private var blackClock: Int = 600
    @State private var clockHistory: [(Int, Int)] = []
    @State private var clockRunning: Bool = false
    @State private var pgnImport: String = ""
    @State private var message = "White to move. Tap a piece to begin."

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var position: ChessPosition {
        positions[positions.count - 1]
    }

    private var pgn: String {
        var parts: [String] = []
        for (offset, san) in sans.enumerated() {
            if offset % 2 == 0 {
                parts.append("\(offset / 2 + 1). \(san)")
            } else {
                parts.append(san)
            }
        }
        return parts.joined(separator: " ")
    }

    private var annotatedPGN: String {
        guard !sans.isEmpty else { return pgn }
        var parts: [String] = []
        for (offset, san) in sans.enumerated() {
            let annotation = "{\(tags.indices.contains(offset) ? tags[offset].title : "Good")}"
            if offset % 2 == 0 {
                parts.append("\(offset / 2 + 1). \(san) \(annotation)")
            } else {
                parts.append("\(san) \(annotation)")
            }
        }
        return parts.joined(separator: " ")
    }

    private var gameOver: Bool {
        position.status == "Checkmate" || position.status == "Stalemate"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Label("Play a full game", systemImage: "gamecontroller.fill")
                        .font(.headline)
                    Text("Legal moves, captures, castling, en passant, promotion, clocks, move tags, PGN import, undo, and position history are active.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(message)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(RahhStyle.mint)
                }

                clockCard

                ChessBoardView(position: position) { move, san in
                    play(move, san: san)
                }

                if !sans.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Moves")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(RahhStyle.accent)
                        Text(pgn)
                            .font(.caption.monospaced())
                            .foregroundColor(.secondary)
                            .textSelection(.enabled)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 5) {
                                ForEach(sans.indices, id: \.self) { moveIndex in
                                    let tag = tags.indices.contains(moveIndex) ? tags[moveIndex] : .good
                                    let number = moveIndex / 2 + 1
                                    let suffix = moveIndex % 2 == 0 ? "." : "..."
                                    HStack(spacing: 3) {
                                        Image(systemName: tag.icon)
                                        Text("\(number)\(suffix) \(sans[moveIndex])")
                                    }
                                    .font(.caption2.weight(.semibold))
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 5)
                                    .background(tag.color.opacity(0.14))
                                    .foregroundColor(tag.color)
                                    .cornerRadius(4)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .rahhPanel()
                }

                HStack(spacing: 8) {
                    Button(action: undo) {
                        Label("Undo", systemImage: "arrow.uturn.backward")
                            .font(.caption.weight(.bold))
                    }
                    .buttonStyle(.borderless)
                    Button(action: reset) {
                        Label("Reset", systemImage: "arrow.counterclockwise")
                            .font(.caption.weight(.bold))
                    }
                    .buttonStyle(.borderless)
                    Button(action: copyPGN) {
                        Label("Copy PGN", systemImage: "doc.on.doc")
                            .font(.caption.weight(.bold))
                    }
                    .buttonStyle(.borderless)
                    Button(action: { store.addPGN(annotatedPGN); message = "Annotated PGN saved." }) {
                        Label("Save", systemImage: "square.and.arrow.down")
                            .font(.caption.weight(.bold))
                    }
                    .buttonStyle(.borderless)
                }
                .foregroundColor(RahhStyle.accent)

                importCard

                VStack(alignment: .leading, spacing: 5) {
                    Text("Current FEN")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(RahhStyle.accent)
                    Text(position.fen)
                        .font(.caption2.monospaced())
                        .foregroundColor(.secondary)
                        .textSelection(.enabled)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .rahhPanel()
            }
            .padding()
        }
        .navigationTitle("Play Game")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if positions.count == 1 && sans.isEmpty { reset() }
        }
        .onReceive(timer) { _ in tickClock() }
    }

    private var clockCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("White")
                        .font(.caption2.weight(.bold))
                    Text(clockText(whiteClock))
                        .font(.title3.monospacedDigit().weight(.bold))
                        .foregroundColor(position.turn == .white && clockRunning ? RahhStyle.mint : .primary)
                }
                Spacer()
                Picker("Minutes", selection: Binding<Int>(
                    get: { store.state.timeControlMinutes },
                    set: { newValue in store.setTimeControl(newValue); reset() }
                )) {
                    ForEach([1, 3, 5, 10, 15, 30], id: \.self) { minute in
                        Text("\(minute)m").tag(minute)
                    }
                }
                .pickerStyle(.menu)
                .font(.caption)
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Black")
                        .font(.caption2.weight(.bold))
                    Text(clockText(blackClock))
                        .font(.title3.monospacedDigit().weight(.bold))
                        .foregroundColor(position.turn == .black && clockRunning ? RahhStyle.mint : .primary)
                }
            }

            HStack(spacing: 8) {
                Button(action: { clockRunning.toggle(); message = clockRunning ? "Clocks running." : "Clocks paused." }) {
                    Label(clockRunning ? "Pause" : "Start", systemImage: clockRunning ? "pause.fill" : "play.fill")
                        .font(.caption.weight(.bold))
                }
                .buttonStyle(.borderless)
                Button(action: { clockRunning = false; message = "Clocks reset."; reset() }) {
                    Label("Clock reset", systemImage: "clock.arrow.circlepath")
                        .font(.caption.weight(.bold))
                }
                .buttonStyle(.borderless)
                Spacer(minLength: 0)
            }
            .foregroundColor(RahhStyle.accent)
        }
        .padding(12)
        .rahhPanel()
    }

    private var importCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Import PGN")
                .font(.caption2.weight(.bold))
                .foregroundColor(RahhStyle.accent)
            TextField("Paste moves, for example 1. e4 e5 2. Nf3 Nc6", text: $pgnImport)
                .font(.caption.monospaced())
                .textFieldStyle(.roundedBorder)
            Button(action: importPGN) {
                Label("Load moves into the board", systemImage: "arrow.down.doc.fill")
                    .font(.caption.weight(.bold))
                    .frame(maxWidth: .infinity, minHeight: 36)
                    .background(RahhStyle.accent.opacity(0.16))
                    .cornerRadius(5)
            }
            .buttonStyle(.plain)
            .foregroundColor(RahhStyle.accent)
        }
        .padding(12)
        .rahhPanel()
    }

    private func clockText(_ seconds: Int) -> String {
        let safe = max(0, seconds)
        return String(format: "%02d:%02d", safe / 60, safe % 60)
    }

    private func tickClock() {
        guard clockRunning, !gameOver else { return }
        if position.turn == .white {
            if whiteClock > 0 {
                whiteClock -= 1
            } else {
                clockRunning = false
                message = "White flag. Black wins on time."
            }
        } else {
            if blackClock > 0 {
                blackClock -= 1
            } else {
                clockRunning = false
                message = "Black flag. White wins on time."
            }
        }
    }

    private func play(_ move: ChessMove, san: String) {
        guard !gameOver else {
            message = position.status
            return
        }
        let before = position
        var next = before
        next.apply(move)
        clockHistory.append((whiteClock, blackClock))
        positions.append(next)
        sans.append(san)
        tags.append(ChessHeuristic.tag(before: before, after: next, mover: before.turn))
        if before.turn == .white {
            whiteClock += store.state.timeControlMinutes > 0 ? 5 : 0
        } else {
            blackClock += store.state.timeControlMinutes > 0 ? 5 : 0
        }
        message = "\(tags[tags.count - 1].title): \(next.status)"
    }

    private func undo() {
        guard positions.count > 1 else {
            message = "No moves to undo."
            return
        }
        positions.removeLast()
        if !sans.isEmpty { sans.removeLast() }
        if !tags.isEmpty { tags.removeLast() }
        if let saved = clockHistory.popLast() {
            whiteClock = saved.0
            blackClock = saved.1
        }
        clockRunning = false
        message = "Last move removed. Clocks paused."
    }

    private func reset() {
        let seconds = max(60, store.state.timeControlMinutes * 60)
        positions = [ChessPosition.start()]
        sans = []
        tags = []
        clockHistory = []
        whiteClock = seconds
        blackClock = seconds
        clockRunning = false
        message = "Board reset. White to move."
    }

    private func copyPGN() {
        UIPasteboard.general.string = annotatedPGN.isEmpty ? "1. e4 e5 2. Nf3 Nc6" : annotatedPGN
        message = "Annotated PGN copied."
    }

    private func importPGN() {
        let moves = ChessSequenceEngine.parseLine(pgnImport)
        let built = ChessSequenceEngine.build(moves)
        guard !built.tokens.isEmpty else {
            message = "No legal moves were found in that PGN."
            return
        }
        positions = built.positions
        sans = built.tokens
        tags = []
        for index in 1..<built.positions.count {
            tags.append(ChessHeuristic.tag(
                before: built.positions[index - 1],
                after: built.positions[index],
                mover: built.positions[index - 1].turn
            ))
        }
        let seconds = max(60, store.state.timeControlMinutes * 60)
        whiteClock = seconds
        blackClock = seconds
        clockHistory = Array(repeating: (seconds, seconds), count: tags.count)
        clockRunning = false
        message = "Loaded \(sans.count) legal moves from PGN."
    }
}

struct ChessFENLabView: View {
    @State private var fenText = ChessPosition.start().fen
    @State private var position = ChessPosition.start()
    @State private var message = "Start position loaded."

    private let samples = [
        ChessPosition.start().fen,
        "8/8/8/4k3/4P3/8/8/4K3 w - - 0 1",
        "8/8/8/8/8/8/4k3/4K3 w - - 0 1",
        "r3k2r/pppppppp/8/8/8/8/PPPPPPPP/R3K2R w KQkq - 0 1"
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Label("FEN Lab", systemImage: "doc.text.magnifyingglass")
                    .font(.headline)
                Text("Paste a FEN to inspect any position. The board is read-only here; use Play Game to move pieces.")
                    .font(.caption)
                    .foregroundColor(.secondary)

                TextField("FEN", text: $fenText)
                    .font(.caption.monospaced())
                    .textFieldStyle(.roundedBorder)

                HStack(spacing: 8) {
                    Button(action: { load(fenText) }) {
                        Label("Load FEN", systemImage: "arrow.right.circle.fill")
                            .font(.caption.weight(.bold))
                    }
                    .buttonStyle(.borderless)
                    Button(action: { UIPasteboard.general.string = position.fen; message = "Current FEN copied." }) {
                        Label("Copy current", systemImage: "doc.on.doc")
                            .font(.caption.weight(.bold))
                    }
                    .buttonStyle(.borderless)
                }
                .foregroundColor(RahhStyle.accent)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(samples.indices, id: \.self) { sampleIndex in
                            Button(action: { fenText = samples[sampleIndex]; load(samples[sampleIndex]) }) {
                                Text("Sample \(sampleIndex + 1)")
                                    .font(.caption2.weight(.bold))
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 6)
                                    .background(Color(.tertiarySystemBackground))
                                    .cornerRadius(5)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                ChessBoardView(position: position) { _, _ in
                    message = "Read-only FEN board. Use Play Game to make moves."
                }

                VStack(alignment: .leading, spacing: 5) {
                    Text(message)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(RahhStyle.mint)
                    Text("Status: \(position.status)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("Legal moves: \(position.legalMoves(for: position.turn).count)")
                        .font(.caption2.monospacedDigit())
                        .foregroundColor(.secondary)
                    Text(position.fen)
                        .font(.caption2.monospaced())
                        .foregroundColor(.secondary)
                        .textSelection(.enabled)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .rahhPanel()
            }
            .padding()
        }
        .navigationTitle("FEN Lab")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func load(_ text: String) {
        guard let loaded = ChessPosition.fromFEN(text) else {
            message = "Invalid FEN. Check the six fields and the eight ranks."
            return
        }
        position = loaded
        message = "FEN loaded."
    }
}

enum ChessDrillCategory: String, CaseIterable, Identifiable {
    case all
    case boardVision
    case pieceMoves
    case openings
    case tactics
    case endings
    case notation

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "All"
        case .boardVision: return "Board Vision"
        case .pieceMoves: return "Piece Moves"
        case .openings: return "Openings"
        case .tactics: return "Tactics"
        case .endings: return "Endings"
        case .notation: return "Notation"
        }
    }
}

struct ChessDrillCard: Identifiable, Hashable {
    let id: String
    let category: String
    let prompt: String
    let answer: String
    let detail: String
    let source: String
}

struct ChessDrillLibraryView: View {
    @State private var category: ChessDrillCategory = .all
    @State private var query = ""

    private var cards: [ChessDrillCard] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return ChessDrillData.allCards.filter { card in
            if category != .all && card.category != category.rawValue { return false }
            guard !needle.isEmpty else { return true }
            return card.prompt.lowercased().contains(needle)
                || card.answer.lowercased().contains(needle)
                || card.detail.lowercased().contains(needle)
        }
        .prefix(400)
        .map { $0 }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Label("Drill Library", systemImage: "brain")
                    .font(.headline)
                Text("\(ChessDrillData.allCards.count) board-vision, movement, opening, tactic, ending, and notation cards. Search narrows the list; the first 400 matches are shown.")
                    .font(.caption)
                    .foregroundColor(.secondary)

                TextField("Search drills", text: $query)
                    .textFieldStyle(.roundedBorder)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 7) {
                        ForEach(ChessDrillCategory.allCases) { option in
                            Button(action: { category = option }) {
                                Text(option.title)
                                    .font(.caption2.weight(.bold))
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 6)
                                    .background(category == option ? RahhStyle.accent.opacity(0.22) : Color(.tertiarySystemBackground))
                                    .foregroundColor(category == option ? RahhStyle.accent : .primary)
                                    .cornerRadius(5)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Text("\(cards.count) drills shown")
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(.secondary)

                ForEach(cards) { card in
                    NavigationLink(destination: ChessDrillCardView(card: card)) {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(card.category)
                                .font(.caption2.weight(.bold))
                                .foregroundColor(RahhStyle.mint)
                            Text(card.prompt)
                                .font(.caption.weight(.semibold))
                            Text(card.answer)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .rahhPanel()
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .navigationTitle("Drills")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ChessDrillCardView: View {
    let card: ChessDrillCard
    @State private var showAnswer = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(card.category)
                    .font(.caption2.weight(.bold))
                    .foregroundColor(RahhStyle.mint)
                Text(card.prompt)
                    .font(.title3.weight(.bold))

                Button(action: { showAnswer.toggle() }) {
                    Label(showAnswer ? "Hide answer" : "Show answer", systemImage: showAnswer ? "eye.slash" : "eye.fill")
                        .font(.subheadline.weight(.bold))
                }
                .buttonStyle(.borderless)
                .foregroundColor(RahhStyle.accent)

                if showAnswer {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(card.answer)
                            .font(.headline)
                            .foregroundColor(RahhStyle.mint)
                        Text(card.detail)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        if let url = URL(string: card.source) {
                            Link(card.source.replacingOccurrences(of: "https://www.", with: ""), destination: url)
                                .font(.caption2)
                                .foregroundColor(.blue)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .rahhPanel()
                }
            }
            .padding()
        }
        .navigationTitle("Drill")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ChessDrillData {
    static let allCards: [ChessDrillCard] = {
        var cards: [ChessDrillCard] = []
        for line in ChessDrillData.allRawLines {
            let pieces = line.split(separator: "|", maxSplits: 4, omittingEmptySubsequences: false)
            guard pieces.count == 5 else { continue }
            cards.append(ChessDrillCard(
                id: "drill-\(cards.count)",
                category: String(pieces[0]),
                prompt: String(pieces[1]),
                answer: String(pieces[2]),
                detail: String(pieces[3]),
                source: String(pieces[4])
            ))
        }
        return cards
    }()
}

enum ChessVisionFilter: String, CaseIterable, Identifiable {
    case all
    case boardVision
    case pieceMoves
    case openings
    case tactics
    case endings
    case notation

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "Mixed"
        case .boardVision: return "Squares"
        case .pieceMoves: return "Moves"
        case .openings: return "Openings"
        case .tactics: return "Tactics"
        case .endings: return "Endings"
        case .notation: return "Notation"
        }
    }
}

struct ChessBoardVisionTrainerView: View {
    @EnvironmentObject private var store: ChessSaveStore
    @State private var filter: ChessVisionFilter = .all
    @State private var current: ChessDrillCard? = nil
    @State private var showAnswer = false
    @State private var score = 0
    @State private var attempts = 0
    @State private var message = "Answer from memory, then reveal the card."

    private var pool: [ChessDrillCard] {
        let cards = ChessDrillData.allCards.filter { card in
            filter == .all || card.category == filter.rawValue
        }
        return cards.isEmpty ? ChessDrillData.allCards : cards
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Label("Board vision trainer", systemImage: "eye.fill")
                        .font(.headline)
                    Text("Timed repetition without a timer: answer first, reveal second, and track attempts per card on this device.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("Score \(score)/\(attempts) · best streak \(store.state.boardVisionBest)")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(RahhStyle.mint)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(ChessVisionFilter.allCases) { option in
                            Button(action: {
                                filter = option
                                showAnswer = false
                                current = nil
                                nextCard()
                            }) {
                                Text(option.title)
                                    .font(.caption2.weight(.bold))
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 6)
                                    .background(filter == option ? RahhStyle.accent.opacity(0.20) : Color(.tertiarySystemBackground))
                                    .foregroundColor(filter == option ? RahhStyle.accent : .primary)
                                    .cornerRadius(5)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                if let card = current {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(card.category)
                            .font(.caption2.weight(.bold))
                            .foregroundColor(RahhStyle.mint)
                        Text(card.prompt)
                            .font(.title3.weight(.bold))
                        Text(message)
                            .font(.caption)
                            .foregroundColor(.secondary)

                        if showAnswer {
                            VStack(alignment: .leading, spacing: 7) {
                                Text(card.answer)
                                    .font(.headline)
                                    .foregroundColor(RahhStyle.mint)
                                Text(card.detail)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                if let url = URL(string: card.source) {
                                    Link("Source", destination: url)
                                        .font(.caption2)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .rahhPanel()
                        }

                        HStack(spacing: 8) {
                            Button(action: { reveal(card) }) {
                                Label("Reveal", systemImage: "eye.fill")
                                    .font(.caption.weight(.bold))
                            }
                            .buttonStyle(.borderless)
                            Button(action: { grade(card, correct: true) }) {
                                Label("Got it", systemImage: "checkmark.circle.fill")
                                    .font(.caption.weight(.bold))
                            }
                            .buttonStyle(.borderless)
                            Button(action: { grade(card, correct: false) }) {
                                Label("Missed", systemImage: "xmark.circle.fill")
                                    .font(.caption.weight(.bold))
                            }
                            .buttonStyle(.borderless)
                            Button(action: { nextCard() }) {
                                Label("Next", systemImage: "arrow.right.circle.fill")
                                    .font(.caption.weight(.bold))
                            }
                            .buttonStyle(.borderless)
                        }
                        .foregroundColor(RahhStyle.accent)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .rahhPanel()
                }

                Text("Drill counts are stored locally and sync only when iCloud is enabled in Saves.")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .padding()
        }
        .navigationTitle("Vision Trainer")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if current == nil { nextCard() }
        }
    }

    private func nextCard() {
        let cards = pool
        guard !cards.isEmpty else { return }
        let pick = Int.random(in: 0..<cards.count)
        current = cards[pick]
        showAnswer = false
        message = "Answer from memory, then reveal the card."
    }

    private func reveal(_ card: ChessDrillCard) {
        showAnswer = true
        message = "Compare your answer before grading."
        store.recordDrill(card.id, correct: false)
    }

    private func grade(_ card: ChessDrillCard, correct: Bool) {
        attempts += 1
        if correct { score += 1 }
        store.recordDrill(card.id, correct: correct)
        if correct {
            message = "Correct. Review count \(store.state.drillCorrect[card.id] ?? 0)."
        } else {
            message = "Saved for review. Reveal the answer and say it aloud."
            showAnswer = true
        }
    }
}

struct ChessTacticLabView: View {
    @EnvironmentObject private var store: ChessSaveStore
    @State private var theme = "all"
    @State private var index = 0
    @State private var showAnswer = false

    private let themes = [
        ("all", "All"), ("fork", "Fork"), ("pin", "Pin"), ("skewer", "Skewer"),
        ("discovered", "Discovered"), ("back rank", "Back rank"), ("deflection", "Deflection"),
        ("promotion", "Promotion"), ("mate", "Mate"), ("ENDGAME", "Endgame")
    ]

    private var cards: [ChessDrillCard] {
        let pool = ChessDrillData.allCards.filter { $0.category == "tactics" }
        guard theme != "all" else { return pool }
        return pool.filter { card in
            card.prompt.lowercased().contains(theme.lowercased())
                || card.answer.lowercased().contains(theme.lowercased())
                || card.detail.lowercased().contains(theme.lowercased())
        }
    }

    private var current: ChessDrillCard? {
        cards.indices.contains(index) ? cards[index] : cards.first
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Label("Tactic themes", systemImage: "target")
                    .font(.headline)
                Text("A motif library built from squares, alignments, and forcing patterns. Use the hidden answer mode to drill recognition, then open Puzzle Storm for timed play.")
                    .font(.caption)
                    .foregroundColor(.secondary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(themes.indices, id: \.self) { themeIndex in
                            let key = themes[themeIndex].0
                            let title = themes[themeIndex].1
                            Button(action: { theme = key; index = 0; showAnswer = false }) {
                                Text(title)
                                    .font(.caption2.weight(.bold))
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 6)
                                    .background(theme == key ? RahhStyle.accent.opacity(0.20) : Color(.tertiarySystemBackground))
                                    .foregroundColor(theme == key ? RahhStyle.accent : .primary)
                                    .cornerRadius(5)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Text("\(cards.count) cards")
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(.secondary)

                if let card = current {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(card.prompt)
                            .font(.subheadline.weight(.bold))
                        Button(action: {
                            showAnswer.toggle()
                            store.recordDrill(card.id, correct: showAnswer)
                        }) {
                            Label(showAnswer ? "Hide answer" : "Show answer", systemImage: showAnswer ? "eye.slash" : "eye.fill")
                                .font(.caption.weight(.bold))
                        }
                        .buttonStyle(.borderless)
                        .foregroundColor(RahhStyle.accent)
                        if showAnswer {
                            Text(card.answer)
                                .font(.headline)
                                .foregroundColor(RahhStyle.mint)
                            Text(card.detail)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        HStack(spacing: 8) {
                            Button(action: { index = max(0, index - 1); showAnswer = false }) {
                                Label("Previous", systemImage: "chevron.left")
                            }
                            Button(action: { index = min(cards.count - 1, index + 1); showAnswer = false }) {
                                Label("Next", systemImage: "chevron.right")
                            }
                        }
                        .font(.caption.weight(.bold))
                        .buttonStyle(.borderless)
                        .foregroundColor(RahhStyle.accent)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .rahhPanel()
                }
            }
            .padding()
        }
        .navigationTitle("Tactics")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ChessEndgameLabView: View {
    @EnvironmentObject private var store: ChessSaveStore
    @State private var index = 0
    @State private var selected = -1
    @State private var showAnswer = false

    private let themes = ["all", "king", "pawn", "rook", "bishop", "knight", "queen", "promotion", "opposition", "zugzwang"]

    @State private var theme = "all"

    private var cards: [ChessDrillCard] {
        let pool = ChessDrillData.allCards.filter { $0.category == "endings" }
        guard theme != "all" else { return pool }
        return pool.filter { card in
            card.prompt.lowercased().contains(theme)
                || card.answer.lowercased().contains(theme)
                || card.detail.lowercased().contains(theme)
        }
    }

    private var current: ChessDrillCard? {
        cards.indices.contains(index) ? cards[index] : cards.first
    }

    private var options: [String] {
        guard let card = current else { return [] }
        var result = [card.answer]
        for other in cards where other.id != card.id && other.answer != card.answer {
            if result.count >= 4 { break }
            if !result.contains(other.answer) { result.append(other.answer) }
        }
        return result
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Label("Endgame lab", systemImage: "crown")
                    .font(.headline)
                Text("Pick the plan before you reveal it. Correct badges stay on this phone and sync with iCloud when enabled.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("Badges: \(store.state.endgameBadges.count) · rules: \(ChessLabData.endgameCases.count)")
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(RahhStyle.mint)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(themes, id: \.self) { key in
                            Button(action: { theme = key; index = 0; selected = -1; showAnswer = false }) {
                                Text(key.capitalized)
                                    .font(.caption2.weight(.bold))
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 6)
                                    .background(theme == key ? Color.orange.opacity(0.20) : Color(.tertiarySystemBackground))
                                    .foregroundColor(theme == key ? .orange : .primary)
                                    .cornerRadius(5)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                if let card = current {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(card.prompt)
                            .font(.subheadline.weight(.bold))

                        ForEach(options.indices, id: \.self) { optionIndex in
                            Button(action: { selected = optionIndex }) {
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: selected == optionIndex ? "checkmark.circle.fill" : "circle")
                                    Text(options[optionIndex])
                                        .font(.caption)
                                    Spacer(minLength: 0)
                                }
                                .padding(10)
                                .background(selected == optionIndex ? RahhStyle.accent.opacity(0.12) : Color(.tertiarySystemBackground))
                                .cornerRadius(5)
                            }
                            .buttonStyle(.plain)
                        }

                        Button(action: {
                            showAnswer = true
                            if selected >= 0 && options.indices.contains(selected), options[selected] == card.answer {
                                store.badgeEndgame(card.id)
                            }
                            store.recordDrill(card.id, correct: selected >= 0 && options.indices.contains(selected) && options[selected] == card.answer)
                        }) {
                            Label("Check answer", systemImage: "checkmark.seal.fill")
                                .font(.caption.weight(.bold))
                        }
                        .buttonStyle(.borderless)
                        .foregroundColor(RahhStyle.accent)

                        if showAnswer {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(card.answer)
                                    .font(.headline)
                                    .foregroundColor(.orange)
                                Text(card.detail)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10)
                            .rahhPanel()
                        }

                        HStack(spacing: 8) {
                            Button(action: { index = max(0, index - 1); selected = -1; showAnswer = false }) {
                                Label("Previous", systemImage: "chevron.left")
                            }
                            Button(action: { index = min(cards.count - 1, index + 1); selected = -1; showAnswer = false }) {
                                Label("Next", systemImage: "chevron.right")
                            }
                        }
                        .font(.caption.weight(.bold))
                        .buttonStyle(.borderless)
                        .foregroundColor(.orange)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .rahhPanel()
                }
            }
            .padding()
        }
        .navigationTitle("Endgame Lab")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ChessOpeningRepertoireView: View {
    @EnvironmentObject private var store: ChessSaveStore
    @State private var openingID = ChessLabData.openings[0].id
    @State private var step = 0
    @State private var guess = ""
    @State private var message = "Play the next move from memory."

    private var opening: ChessOpening {
        ChessLabData.openings.first { $0.id == openingID } ?? ChessLabData.openings[0]
    }

    private var built: (tokens: [String], positions: [ChessPosition]) {
        ChessSequenceEngine.build(ChessSequenceEngine.parseLine(opening.moves))
    }

    private var hiddenRecognition: ChessSequencePreset? {
        ChessLabData.boardSequences.first { $0.id == opening.id }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Label("Repertoire recall", systemImage: "book.fill")
                    .font(.headline)
                Text("Choose an opening, hide the line, and play each move from memory. Progress is stored per opening.")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Picker("Opening", selection: $openingID) {
                    ForEach(ChessLabData.openings) { item in
                        Text(item.name).tag(item.id)
                    }
                }
                .pickerStyle(.menu)

                let line = built
                if !line.tokens.isEmpty {
                    let visibleStep = min(step, line.tokens.count - 1)
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(opening.name)
                                .font(.subheadline.weight(.bold))
                            Spacer(minLength: 0)
                            Text("\(visibleStep)/\(line.tokens.count - 1)")
                                .font(.caption2.monospacedDigit())
                                .foregroundColor(.secondary)
                        }

                        ChessBoardView(position: line.positions[visibleStep]) { _, _ in
                            message = "Use the answer field to play the hidden line."
                        }

                        if step > 0 {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 5) {
                                    ForEach(0..<min(step, line.tokens.count), id: \.self) { tokenIndex in
                                        Text(line.tokens[tokenIndex])
                                            .font(.caption2.monospaced())
                                            .padding(.horizontal, 7)
                                            .padding(.vertical, 4)
                                            .background(Color(.tertiarySystemBackground))
                                            .cornerRadius(4)
                                    }
                                }
                            }
                        }

                        TextField("Next SAN move", text: $guess)
                            .textFieldStyle(.roundedBorder)
                            .font(.caption.monospaced())

                        HStack(spacing: 8) {
                            Button(action: { checkGuess(line) }) {
                                Label("Check", systemImage: "checkmark.circle.fill")
                                    .font(.caption.weight(.bold))
                            }
                            .buttonStyle(.borderless)
                            Button(action: {
                                step = min(step + 1, line.tokens.count - 1)
                                store.markOpening(opening.id, step: step)
                                message = "Revealed: \(line.tokens[step])"
                            }) {
                                Label("Hint", systemImage: "lightbulb.fill")
                                    .font(.caption.weight(.bold))
                            }
                            .buttonStyle(.borderless)
                            Button(action: { step = 0; guess = ""; message = "Line restarted." }) {
                                Label("Restart", systemImage: "arrow.counterclockwise")
                                    .font(.caption.weight(.bold))
                            }
                            .buttonStyle(.borderless)
                        }
                        .foregroundColor(RahhStyle.accent)

                        Text(message)
                            .font(.caption.weight(.semibold))
                            .foregroundColor(RahhStyle.mint)

                        Text("Stored progress: \(store.state.openingProgress[opening.id] ?? 0) moves")
                            .font(.caption2)
                            .foregroundColor(.secondary)

                        Text(opening.whitePlan)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(opening.blackPlan)
                            .font(.caption)
                            .foregroundColor(.secondary)

                        if let preset = hiddenRecognition {
                            NavigationLink(destination: ChessOpeningRecognitionView(opening: opening)) {
                                Label("Full hidden recognition line: \(preset.title)", systemImage: "eye.slash.fill")
                                    .font(.caption.weight(.bold))
                            }
                            .buttonStyle(.plain)
                            .foregroundColor(RahhStyle.accent)
                        }
                    }
                    .padding(12)
                    .rahhPanel()
                }
            }
            .padding()
        }
        .navigationTitle("Repertoire")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            step = store.state.openingProgress[opening.id] ?? 0
        }
        .onChange(of: openingID) { newValue in
            step = store.state.openingProgress[newValue] ?? 0
            guess = ""
            message = "Play the next move from memory."
        }
    }

    private func checkGuess(_ line: (tokens: [String], positions: [ChessPosition])) {
        guard step < line.tokens.count else {
            message = "The line is complete."
            return
        }
        var test = line.positions[step]
        guard ChessSequenceEngine.apply(guess, to: &test) else {
            message = "That move is not legal in this position."
            return
        }
        let expected = line.positions[step + 1]
        if test == expected {
            message = "Correct: \(line.tokens[step])"
            step += 1
            store.markOpening(opening.id, step: step)
            guess = ""
        } else {
            message = "Legal, but not the repertoire move. Try again or use Hint."
        }
    }
}

struct ChessTheoryQuizView: View {
    @EnvironmentObject private var store: ChessSaveStore
    @State private var index = 0
    @State private var selected = -1
    @State private var showAnswer = false

    private var rules: [ChessTheoryCase] { ChessLabData.theoryCases }

    private var rule: ChessTheoryCase? {
        rules.indices.contains(index) ? rules[index] : rules.first
    }

    private var options: [String] {
        guard let rule = rule else { return [] }
        var result = [rule.thenMove]
        for other in rules where other.id != rule.id && other.thenMove != rule.thenMove {
            if result.count >= 4 { break }
            if !result.contains(other.thenMove) { result.append(other.thenMove) }
        }
        return result.shuffled()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Label("If / Then quiz", systemImage: "questionmark.circle.fill")
                    .font(.headline)
                Text("Read the trigger, choose the THEN move, then check why. Every question comes from the bundled theory library with its source link.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("Seen \(store.state.theorySeen) · correct \(store.state.theoryCorrect)")
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(RahhStyle.mint)

                if let rule = rule {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(rule.group.title)
                            .font(.caption2.weight(.bold))
                            .foregroundColor(rule.group.color)
                        Text(rule.title)
                            .font(.title3.weight(.bold))
                        Text(rule.trigger)
                            .font(.subheadline)

                        ForEach(options.indices, id: \.self) { optionIndex in
                            Button(action: { selected = optionIndex }) {
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: selected == optionIndex ? "checkmark.circle.fill" : "circle")
                                    Text(options[optionIndex])
                                        .font(.caption)
                                        .fixedSize(horizontal: false, vertical: true)
                                    Spacer(minLength: 0)
                                }
                                .padding(10)
                                .background(selected == optionIndex ? RahhStyle.accent.opacity(0.12) : Color(.tertiarySystemBackground))
                                .cornerRadius(5)
                            }
                            .buttonStyle(.plain)
                        }

                        HStack(spacing: 8) {
                            Button(action: {
                                showAnswer = true
                                let correct = selected >= 0 && options.indices.contains(selected) && options[selected] == rule.thenMove
                                store.recordTheory(seen: true, correct: correct)
                            }) {
                                Label("Check", systemImage: "checkmark.seal.fill")
                                    .font(.caption.weight(.bold))
                            }
                            .buttonStyle(.borderless)
                            Button(action: { index = (index + 1) % max(1, rules.count); selected = -1; showAnswer = false }) {
                                Label("Next rule", systemImage: "arrow.right.circle.fill")
                                    .font(.caption.weight(.bold))
                            }
                            .buttonStyle(.borderless)
                        }
                        .foregroundColor(RahhStyle.accent)

                        if showAnswer {
                            VStack(alignment: .leading, spacing: 7) {
                                Text(rule.thenMove)
                                    .font(.headline)
                                    .foregroundColor(RahhStyle.mint)
                                Text(rule.why)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                if let url = URL(string: rule.source) {
                                    Link("Source", destination: url)
                                        .font(.caption2)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .rahhPanel()
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .rahhPanel()
                }
            }
            .padding()
        }
        .navigationTitle("Theory Quiz")
        .navigationBarTitleDisplayMode(.inline)
    }
}
extension ChessDrillData {
    static let allRawLines: [String] = RahhResourceLibrary.lines(named: "chess_drill")
}

enum CubeMethod: String, CaseIterable, Identifiable {
    case beginner = "beginner"
    case keyhole = "keyhole"
    case rome8355 = "rome8355"
    case threeTrigger = "three-trigger"
    case cfop = "cfop"
    case roux = "roux"
    case zz = "zz"
    case petrus = "petrus"
    case zbFlow = "zb-flow"
    case coll = "coll"
    case oldPochmann = "old-pochmann"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .beginner: return "Beginner Layer-by-Layer"
        case .keyhole: return "Keyhole"
        case .rome8355: return "8355 Working Corner"
        case .threeTrigger: return "3-Trigger Intuitive"
        case .cfop: return "CFOP"
        case .roux: return "Roux"
        case .zz: return "ZZ"
        case .petrus: return "Petrus"
        case .zbFlow: return "ZB Flow"
        case .coll: return "COLL"
        case .oldPochmann: return "Old Pochmann"
        }
    }

    var subtitle: String {
        switch self {
        case .beginner: return "Cross, corners, middle edges, last layer."
        case .keyhole: return "Leave one bottom corner open for middle edges."
        case .rome8355: return "Sexy Move plus a working corner."
        case .threeTrigger: return "Hide the corner, line up the edge, restore the pair."
        case .cfop: return "Cross, F2L, OLL, PLL."
        case .roux: return "Two blocks, CMLL, LSE."
        case .zz: return "Orient edges first, then F2L and ZZLL."
        case .petrus: return "2x2x2, edge orientation, 2x2x3, last layer."
        case .zbFlow: return "Last pair plus edge orientation, then ZBLL."
        case .coll: return "Edge-first, corners in one case, EPLL."
        case .oldPochmann: return "One buffer, one target at a time."
        }
    }

    var icon: String {
        switch self {
        case .beginner: return "square.stack.3d.up"
        case .keyhole: return "key.fill"
        case .rome8355: return "number.circle.fill"
        case .threeTrigger: return "arrow.triangle.turn.up.right.diamond.fill"
        case .cfop: return "cube.fill"
        case .roux: return "square.grid.2x2.fill"
        case .zz: return "bolt.fill"
        case .petrus: return "pyramid.fill"
        case .zbFlow: return "wave.3.right.circle.fill"
        case .coll: return "triangle.fill"
        case .oldPochmann: return "eye.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .beginner: return .blue
        case .keyhole: return .orange
        case .rome8355: return .purple
        case .threeTrigger: return .teal
        case .cfop: return RahhStyle.accent
        case .roux: return .red
        case .zz: return .yellow
        case .petrus: return .green
        case .zbFlow: return .pink
        case .coll: return .indigo
        case .oldPochmann: return .gray
        }
    }

    var phases: [String] {
        switch self {
        case .beginner: return ["Cross", "First Layer", "Middle Edges", "OLL", "PLL"]
        case .keyhole: return ["Keyhole Setup", "Edge Drop", "Corner Drop", "Last Layer"]
        case .rome8355: return ["Working Corner", "Sexy Inserts", "Final Corner", "Last Layer"]
        case .threeTrigger: return ["Hide", "Align", "Restore", "Last Layer"]
        case .cfop: return ["Cross", "F2L", "OLL", "PLL"]
        case .roux: return ["First Block", "Second Block", "CMLL", "LSE"]
        case .zz: return ["EOLine", "F2L", "ZZLL"]
        case .petrus: return ["2x2x2", "EO", "2x2x3", "Last Layer"]
        case .zbFlow: return ["F2L minus one", "ZBLS", "ZBLL"]
        case .coll: return ["EO", "COLL", "EPLL"]
        case .oldPochmann: return ["Buffer", "Target", "Swap", "Parity"]
        }
    }

    var baseAlgorithms: [String] {
        switch self {
        case .beginner: return ["R U R' U'", "U R U' R'", "F R U R' U' F'", "R U R' U R U2 R'", "T-perm"]
        case .keyhole: return ["D' R U' R' D", "D' R' F R F' D", "D R U R' D'", "R U R' U'", "R' F R F'"]
        case .rome8355: return ["R U R' U'", "R U R'", "U' R U R'", "R' U' R U", "R U2 R'"]
        case .threeTrigger: return ["R U' R' U2 R U R'", "R U2 R' U' R U R'", "R U R' U' R U R'", "L' U' L U", "R' F R F'"]
        case .cfop: return ["R U R' U'", "R U' R'", "F R U R' U' F'", "R U R' U R U2 R'", "R U R' F' R U R' U' R' F R2 U' R'"]
        case .roux: return ["R U R' U'", "r U R' U' r' F R F'", "M2 U M2 U2 M2 U M2", "M2 U M U2 M' U M2", "R2 F R F'"]
        case .zz: return ["R U R' U'", "U R U' R'", "R' U' R", "L' U' L", "R U2 R' U' R U' R'"]
        case .petrus: return ["R U R' U'", "F R U R' U' F'", "R U R' U R U2 R'", "R' U' R U", "R U2 R' U' R U' R'"]
        case .zbFlow: return ["R U R' U'", "R U' R'", "R' U' R U", "F R U R' U' F'", "R U R' F' R U R' U' R' F R2 U' R'"]
        case .coll: return ["R U R' U R U2 R'", "R U2 R2 U' R2 U' R2 U2 R", "F R U R' U' F'", "R' F R F'", "R U R' U' R' F R F'"]
        case .oldPochmann: return ["T-perm", "J-perm", "Y-perm", "R U R' U'", "R' U' R U"]
        }
    }

    var mask: CubeMaskMode {
        switch self {
        case .beginner, .cfop: return .full
        case .keyhole, .rome8355, .threeTrigger: return .f2l
        case .roux, .zz, .petrus: return .crossOnly
        case .zbFlow, .coll: return .oll
        case .oldPochmann: return .full
        }
    }
}

enum CubeSeason: String, CaseIterable, Identifiable {
    case standard
    case summer
    case winter

    var id: String { rawValue }

    var title: String {
        switch self {
        case .standard: return "Standard"
        case .summer: return "Summer"
        case .winter: return "Winter"
        }
    }

    var icon: String {
        switch self {
        case .standard: return "circle.fill"
        case .summer: return "sun.max.fill"
        case .winter: return "snowflake"
        }
    }

    var color: Color {
        switch self {
        case .standard: return .blue
        case .summer: return .orange
        case .winter: return .cyan
        }
    }

    var focus: String {
        switch self {
        case .standard: return "Normal pace. Call the case, then turn it clean."
        case .summer: return "Fast reps. Short pauses, quick AUF, no full regrip."
        case .winter: return "Slow reps. Set up exactly, then turn one step at a time."
        }
    }

    var tempo: String {
        switch self {
        case .standard: return "6-9 TPS"
        case .summer: return "9-12 TPS"
        case .winter: return "4-7 TPS"
        }
    }

    var drillRule: String {
        switch self {
        case .standard: return "Solve it clean. Do it again with no peek."
        case .summer: return "Name the case before the cube settles. Keep your grip."
        case .winter: return "Name the cue, set up, then turn one step at a time."
        }
    }
}

struct CubeMethodCase: Identifiable, Hashable, Sendable {
    let id: String
    let method: String
    let season: String
    let phase: String
    let slot: Int
    let title: String
    let trigger: String
    let algorithm: String
    let recognition: String
    let fingertrick: String
    let why: String
    let source: String
}

enum CubeMethodData {
    static let allCases: [CubeMethodCase] = {
        var cases: [CubeMethodCase] = []
        for (offset, line) in allRawLines.enumerated() {
            let parts = line.split(separator: "|", maxSplits: 10, omittingEmptySubsequences: false)
            guard parts.count == 11 else { continue }
            let slot = Int(parts[3]) ?? offset
            cases.append(CubeMethodCase(
                id: "cube-method-\(offset)",
                method: String(parts[0]),
                season: String(parts[1]),
                phase: String(parts[2]),
                slot: slot,
                title: String(parts[4]),
                trigger: String(parts[5]),
                algorithm: String(parts[6]),
                recognition: String(parts[7]),
                fingertrick: String(parts[8]),
                why: String(parts[9]),
                source: String(parts[10])
            ))
        }
        return cases
    }()

    static func cases(method: CubeMethod, season: CubeSeason, phase: String? = nil) -> [CubeMethodCase] {
        allCases.filter { item in
            item.method == method.rawValue
                && item.season == season.rawValue
                && (phase == nil || item.phase == phase)
        }
    }

    static func lesson(for item: CubeMethodCase) -> CubeLesson {
        let method = CubeMethod(rawValue: item.method) ?? .cfop
        let season = CubeSeason(rawValue: item.season) ?? .standard
        return CubeLesson(
            id: item.id,
            title: "\(method.title) · \(item.title)",
            category: .fingertricks,
            difficulty: season == .winter ? .beginner : season == .summer ? .advanced : .intermediate,
            algorithm: item.algorithm,
            setupOverride: nil,
            maskMode: method.mask,
            startSolved: false,
            recognitionCue: item.recognition,
            whyItWorks: item.why,
            alternativeComparison: "\(method.title) · \(season.title) · \(item.fingertrick)",
            keyFingertrickFocus: item.fingertrick,
            targetTPS: season.tempo
        )
    }
}

struct CubeMethodLabView: View {
    @State private var method: CubeMethod = .cfop
    @State private var season: CubeSeason = .standard
    @State private var phase: String = CubeMethod.cfop.phases[0]
    @State private var caseIndex = 0
    @State private var showAnswer = false
    @State private var showCube = false
    @State private var message = "Say the cue before you flip the case."
    @AppStorage("cubeMethodRepsJSON") private var repsRaw: String = "{}"

    @StateObject private var controller = CubeSceneController()

    private var cases: [CubeMethodCase] {
        CubeMethodData.cases(method: method, season: season, phase: phase)
    }

    private var current: CubeMethodCase? {
        cases.indices.contains(caseIndex) ? cases[caseIndex] : cases.first
    }

    private var reps: [String: Int] {
        LessonProgress.decodeReps(repsRaw)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Label("All cube methods", systemImage: "cube.fill")
                        .font(.headline)
                    Text("Pick a method and phase. Name the case before you flip it, then check it on the cube.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Picker("Method", selection: $method) {
                    ForEach(CubeMethod.allCases) { option in
                        Text(option.title).tag(option)
                    }
                }
                .pickerStyle(.menu)
                .onChange(of: method) { newValue in
                    phase = newValue.phases[0]
                    caseIndex = 0
                    showAnswer = false
                    showCube = false
                }

                Picker("Mode", selection: $season) {
                    ForEach(CubeSeason.allCases) { option in
                        Text(option.title).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: season) { _ in
                    caseIndex = 0
                    showAnswer = false
                    showCube = false
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(method.phases, id: \.self) { option in
                            Button(action: { phase = option; caseIndex = 0; showAnswer = false; showCube = false }) {
                                Text(option)
                                    .font(.caption2.weight(.bold))
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 6)
                                    .background(phase == option ? method.color.opacity(0.20) : Color(.tertiarySystemBackground))
                                    .foregroundColor(phase == option ? method.color : .primary)
                                    .cornerRadius(5)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                HStack(spacing: 8) {
                    methodStat("Cases", "\(cases.count)", method.color)
                    methodStat("Mode", season.title, season.color)
                    methodStat("Reps", "\(current.map { reps[$0.id] ?? 0 } ?? 0)", RahhStyle.mint)
                }

                if let item = current {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(item.title)
                                .font(.subheadline.weight(.bold))
                            Spacer(minLength: 0)
                            Text("slot \(item.slot + 1)")
                                .font(.caption2.monospacedDigit())
                                .foregroundColor(.secondary)
                        }

                        Text(season.focus)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(season.drillRule)
                            .font(.caption.weight(.semibold))
                            .foregroundColor(season.color)

                        Text(item.trigger)
                            .font(.caption)
                            .foregroundColor(.primary)

                        Button(action: { showAnswer.toggle() }) {
                            Label(showAnswer ? "Hide case" : "Reveal case", systemImage: showAnswer ? "eye.slash.fill" : "eye.fill")
                                .font(.caption.weight(.bold))
                        }
                        .buttonStyle(.borderless)
                        .foregroundColor(method.color)

                        if showAnswer {
                            VStack(alignment: .leading, spacing: 7) {
                                Text(item.algorithm)
                                    .font(.subheadline.monospaced().weight(.bold))
                                    .foregroundColor(method.color)
                                    .textSelection(.enabled)
                                Text(item.recognition)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text(item.fingertrick)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text(item.why)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                if let url = URL(string: item.source) {
                                    Link("Source", destination: url)
                                        .font(.caption2)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10)
                            .rahhPanel()
                        }

                        HStack(spacing: 8) {
                            Button(action: { loadCube(item) }) {
                                Label("3D Cube", systemImage: "cube.transparent")
                                    .font(.caption.weight(.bold))
                            }
                            .buttonStyle(.borderless)
                            Button(action: { complete(item) }) {
                                Label("Did it", systemImage: "checkmark.seal.fill")
                                    .font(.caption.weight(.bold))
                            }
                            .buttonStyle(.borderless)
                            Button(action: nextCase) {
                                Label("Next", systemImage: "arrow.right.circle.fill")
                                    .font(.caption.weight(.bold))
                            }
                            .buttonStyle(.borderless)
                        }
                        .foregroundColor(method.color)

                        Text(message)
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(RahhStyle.mint)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .rahhPanel()

                    if showCube {
                        VStack(alignment: .leading, spacing: 8) {
                            Cube3DView(controller: controller)
                                .frame(height: 260)
                            HStack(spacing: 8) {
                                Button(action: { controller.stepBackward() }) {
                                    Label("Back", systemImage: "chevron.left")
                                }
                                Button(action: { controller.togglePlay() }) {
                                    Label(controller.isPlaying ? "Pause" : "Play", systemImage: controller.isPlaying ? "pause.fill" : "play.fill")
                                }
                                Button(action: { controller.stepForward() }) {
                                    Label("Step", systemImage: "chevron.right")
                                }
                            }
                            .font(.caption.weight(.bold))
                            .buttonStyle(.borderless)
                            .foregroundColor(method.color)
                        }
                        .padding(10)
                        .rahhPanel()
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Method Lab")
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { controller.stopPlayback() }
    }

    private func methodStat(_ title: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.caption.weight(.bold))
                .foregroundColor(color)
                .lineLimit(1)
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .rahhPanel()
    }

    private func loadCube(_ item: CubeMethodCase) {
        controller.loadLesson(CubeMethodData.lesson(for: item))
        showCube = true
        message = "Cube is set. Step it or hit play."
    }

    private func complete(_ item: CubeMethodCase) {
        var updated = reps
        updated[item.id, default: 0] += 1
        repsRaw = LessonProgress.encodeReps(updated)
        message = "Logged \(item.title)."
    }

    private func nextCase() {
        guard !cases.isEmpty else { return }
        caseIndex = (caseIndex + 1) % cases.count
        showAnswer = false
        showCube = false
        message = "Next one. Say the cue first."
    }
}

struct CubeAllCasesView: View {
    @State private var method: CubeMethod = .cfop
    @State private var season: CubeSeason = .standard
    @State private var query = ""

    private var cases: [CubeMethodCase] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return CubeMethodData.allCases.filter { item in
            guard item.method == method.rawValue, item.season == season.rawValue else { return false }
            guard !needle.isEmpty else { return true }
            return item.title.lowercased().contains(needle)
                || item.trigger.lowercased().contains(needle)
                || item.algorithm.lowercased().contains(needle)
                || item.phase.lowercased().contains(needle)
        }
        .prefix(500)
        .map { $0 }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Label("All cases", systemImage: "square.grid.3x3.fill")
                    .font(.headline)
                Text("Cases are grouped by method and phase. Search by move, cue, or name.")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Picker("Method", selection: $method) {
                    ForEach(CubeMethod.allCases) { option in
                        Text(option.title).tag(option)
                    }
                }
                .pickerStyle(.menu)

                Picker("Mode", selection: $season) {
                    ForEach(CubeSeason.allCases) { option in
                        Text(option.title).tag(option)
                    }
                }
                .pickerStyle(.segmented)

                TextField("Search cases, triggers, algorithms", text: $query)
                    .textFieldStyle(.roundedBorder)

                Text("\(cases.count) matches")
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(.secondary)

                LazyVStack(spacing: 10) {
                    ForEach(cases) { item in
                        NavigationLink(destination: CubeCaseDetailView(item: item)) {
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Text(item.phase)
                                        .font(.caption2.weight(.bold))
                                        .foregroundColor(method.color)
                                    Spacer(minLength: 0)
                                    Text("slot \(item.slot + 1)")
                                        .font(.caption2.monospacedDigit())
                                        .foregroundColor(.secondary)
                                }
                                Text(item.title)
                                    .font(.caption.weight(.semibold))
                                Text(item.algorithm)
                                    .font(.caption2.monospaced())
                                    .foregroundColor(.secondary)
                                    .lineLimit(1)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .rahhPanel()
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("All Cases")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct CubeCaseDetailView: View {
    let item: CubeMethodCase
    @StateObject private var controller = CubeSceneController()
    @State private var showAnswer = false

    private var method: CubeMethod { CubeMethod(rawValue: item.method) ?? .cfop }
    private var season: CubeSeason { CubeSeason(rawValue: item.season) ?? .standard }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(method.title)
                    .font(.caption2.weight(.bold))
                    .foregroundColor(method.color)
                Text(item.title)
                    .font(.title3.weight(.bold))
                Text(season.title)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(season.color)

                Text(item.trigger)
                    .font(.subheadline)

                Button(action: { showAnswer.toggle() }) {
                    Label(showAnswer ? "Hide solution" : "Show solution", systemImage: showAnswer ? "eye.slash.fill" : "eye.fill")
                        .font(.caption.weight(.bold))
                }
                .buttonStyle(.borderless)
                .foregroundColor(method.color)

                if showAnswer {
                    VStack(alignment: .leading, spacing: 7) {
                        Text(item.algorithm)
                            .font(.headline.monospaced())
                            .foregroundColor(method.color)
                            .textSelection(.enabled)
                        Text(item.recognition)
                            .font(.caption)
                        Text(item.fingertrick)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(item.why)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        if let url = URL(string: item.source) {
                            Link("Source", destination: url)
                                .font(.caption2)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .rahhPanel()
                }

                Cube3DView(controller: controller)
                    .frame(height: 260)
                HStack(spacing: 8) {
                    Button(action: { controller.stepBackward() }) {
                        Label("Back", systemImage: "chevron.left")
                    }
                    Button(action: { controller.togglePlay() }) {
                        Label(controller.isPlaying ? "Pause" : "Play", systemImage: controller.isPlaying ? "pause.fill" : "play.fill")
                    }
                    Button(action: { controller.stepForward() }) {
                        Label("Step", systemImage: "chevron.right")
                    }
                }
                .font(.caption.weight(.bold))
                .buttonStyle(.borderless)
                .foregroundColor(method.color)
            }
            .padding()
        }
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { controller.loadLesson(CubeMethodData.lesson(for: item)) }
        .onDisappear { controller.stopPlayback() }
    }
}

struct CubeSeasonPlaybookView: View {
    @State private var season: CubeSeason = .summer
    @State private var method: CubeMethod = .cfop

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Label("Season variations", systemImage: "sun.and.horizon.fill")
                    .font(.headline)
                Text("Summer is fast reps. Winter is clean setup. Both run through every method.")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Picker("Mode", selection: $season) {
                    ForEach(CubeSeason.allCases) { option in
                        Text(option.title).tag(option)
                    }
                }
                .pickerStyle(.segmented)

                VStack(alignment: .leading, spacing: 6) {
                    Text(season.focus)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(season.color)
                    Text(season.tempo)
                        .font(.caption2.monospacedDigit())
                        .foregroundColor(.secondary)
                    Text(season.drillRule)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .padding(12)
                .rahhPanel()

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(CubeMethod.allCases) { option in
                            Button(action: { method = option }) {
                                Text(option.title)
                                    .font(.caption2.weight(.bold))
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 6)
                                    .background(method == option ? option.color.opacity(0.20) : Color(.tertiarySystemBackground))
                                    .foregroundColor(method == option ? option.color : .primary)
                                    .cornerRadius(5)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text(method.title)
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(method.color)
                    Text(method.subtitle)
                        .font(.caption)
                    ForEach(method.phases, id: \.self) { phase in
                        HStack {
                            Text(phase)
                                .font(.caption.weight(.semibold))
                            Spacer(minLength: 0)
                            Text("\(CubeMethodData.cases(method: method, season: season, phase: phase).count)")
                                .font(.caption2.monospacedDigit())
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                    NavigationLink(destination: CubeMethodLabView()) {
                        Label("Open \(season.title) drills", systemImage: "arrow.right.circle.fill")
                            .font(.caption.weight(.bold))
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(method.color)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .rahhPanel()

                Text("\(CubeMethod.allCases.count) methods, \(CubeSeason.allCases.count) ways to drill each one.")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .padding()
        }
        .navigationTitle("Seasons")
        .navigationBarTitleDisplayMode(.inline)
    }
}

enum ChessSeasonStyle: String, CaseIterable, Hashable, Identifiable {
    case standard
    case summer
    case winter

    var id: String { rawValue }

    var title: String {
        switch self {
        case .standard: return "Standard"
        case .summer: return "Summer"
        case .winter: return "Winter"
        }
    }

    var icon: String {
        switch self {
        case .standard: return "circle.fill"
        case .summer: return "sun.max.fill"
        case .winter: return "snowflake"
        }
    }

    var color: Color {
        switch self {
        case .standard: return .blue
        case .summer: return .orange
        case .winter: return .cyan
        }
    }

    var focus: String {
        switch self {
        case .standard: return "Mix openings, tactics, and technique."
        case .summer: return "Take space, find the tactic, keep moving."
        case .winter: return "Scan checks and captures before you move."
        }
    }

    var tempo: String {
        switch self {
        case .standard: return "Balanced clock"
        case .summer: return "Fast decisions"
        case .winter: return "Slow verify"
        }
    }

    var drillRule: String {
        switch self {
        case .standard: return "Pick the move, then say why in one line."
        case .summer: return "Look at forcing moves first. Check a quiet move too."
        case .winter: return "Write down their checks and captures, then choose."
        }
    }

    var mistakeFilter: String {
        switch self {
        case .standard: return "All misses"
        case .summer: return "Attacks"
        case .winter: return "Blunders"
        }
    }
}

enum ChessRatingBand: String, CaseIterable, Hashable, Identifiable {
    case novice
    case club
    case intermediate
    case advanced
    case master

    var id: String { rawValue }

    var title: String {
        switch self {
        case .novice: return "Novice"
        case .club: return "Club"
        case .intermediate: return "Intermediate"
        case .advanced: return "Advanced"
        case .master: return "Master"
        }
    }

    var range: String {
        switch self {
        case .novice: return "0–599"
        case .club: return "600–999"
        case .intermediate: return "1000–1399"
        case .advanced: return "1400–1799"
        case .master: return "1800+"
        }
    }

    var color: Color {
        switch self {
        case .novice: return .gray
        case .club: return .green
        case .intermediate: return .blue
        case .advanced: return .purple
        case .master: return RahhStyle.accent
        }
    }

    var cue: String {
        switch self {
        case .novice: return "Safety and one-move threats."
        case .club: return "Tactics, development, simple plans."
        case .intermediate: return "Longer tactics and conversion."
        case .advanced: return "Prophylaxis and endgame detail."
        case .master: return "Theory, strategy, resource defense."
        }
    }
}

enum ChessSkillDomain: String, CaseIterable, Hashable, Identifiable {
    case opening
    case tactics
    case middlegame
    case endgame
    case strategy
    case vision
    case calculation
    case notation

    var id: String { rawValue }

    var title: String {
        switch self {
        case .opening: return "Openings"
        case .tactics: return "Tactics"
        case .middlegame: return "Middlegame"
        case .endgame: return "Endgames"
        case .strategy: return "Strategy"
        case .vision: return "Board Vision"
        case .calculation: return "Calculation"
        case .notation: return "Notation"
        }
    }

    var icon: String {
        switch self {
        case .opening: return "book.fill"
        case .tactics: return "scope"
        case .middlegame: return "arrow.branch"
        case .endgame: return "crown.fill"
        case .strategy: return "chessboard"
        case .vision: return "eye.fill"
        case .calculation: return "function"
        case .notation: return "text.badge.checkmark"
        }
    }

    var color: Color {
        switch self {
        case .opening: return .blue
        case .tactics: return RahhStyle.accent
        case .middlegame: return .green
        case .endgame: return .orange
        case .strategy: return .purple
        case .vision: return .teal
        case .calculation: return .pink
        case .notation: return .gray
        }
    }
}

struct ChessMasteryCard: Identifiable, Hashable, Sendable {
    let season: String
    let band: String
    let domain: String
    let slot: Int
    let prompt: String
    let answer: String
    let detail: String
    let source: String

    var id: String {
        "mastery-\(season)-\(band)-\(domain)-\(slot)"
    }
}

enum ChessMasteryData {
    static let allCards: [ChessMasteryCard] = {
        var cards: [ChessMasteryCard] = []
        for (offset, line) in allRawLines.enumerated() {
            let parts = line.split(separator: "|", maxSplits: 7, omittingEmptySubsequences: false)
            guard parts.count == 8 else { continue }
            cards.append(ChessMasteryCard(
                season: String(parts[0]),
                band: String(parts[1]),
                domain: String(parts[2]),
                slot: Int(parts[3]) ?? offset,
                prompt: String(parts[4]),
                answer: String(parts[5]),
                detail: String(parts[6]),
                source: String(parts[7])
            ))
        }
        return cards
    }()

    static func cards(season: ChessSeasonStyle, band: ChessRatingBand, domain: ChessSkillDomain? = nil) -> [ChessMasteryCard] {
        allCards.filter { card in
            card.season == season.rawValue
                && card.band == band.rawValue
                && (domain == nil || card.domain == domain?.rawValue)
        }
    }

    static func count(season: ChessSeasonStyle, band: ChessRatingBand, domain: ChessSkillDomain) -> Int {
        cards(season: season, band: band, domain: domain).count
    }
}

struct ChessMasteryLabView: View {
    @EnvironmentObject private var store: ChessSaveStore
    @State private var season: ChessSeasonStyle = .standard
    @State private var band: ChessRatingBand = .club
    @State private var domain: ChessSkillDomain = .tactics
    @State private var index = 0
    @State private var showAnswer = false
    @State private var message = "Answer first, then flip the card."

    private var pool: [ChessMasteryCard] {
        ChessMasteryData.cards(season: season, band: band, domain: domain)
    }

    private var current: ChessMasteryCard? {
        pool.indices.contains(index) ? pool[index] : pool.first
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Label("Drill lanes", systemImage: "brain")
                        .font(.headline)
                    Text("Pick a lane. Answer before you flip the card.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .rahhPanel()

                Picker("Mode", selection: $season) {
                    ForEach(ChessSeasonStyle.allCases) { item in
                        Text(item.title).tag(item)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: season) { _ in reset() }

                Picker("Band", selection: $band) {
                    ForEach(ChessRatingBand.allCases) { item in
                        Text(item.title).tag(item)
                    }
                }
                .pickerStyle(.menu)
                .onChange(of: band) { _ in reset() }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(ChessSkillDomain.allCases) { item in
                            Button(action: {
                                domain = item
                                reset()
                            }) {
                                Label(item.title, systemImage: item.icon)
                                    .font(.caption2.weight(.bold))
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 6)
                                    .background(domain == item ? item.color.opacity(0.20) : Color(.tertiarySystemBackground))
                                    .foregroundColor(domain == item ? item.color : .primary)
                                    .cornerRadius(5)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                HStack(spacing: 8) {
                    masteryStat("Mode", season.tempo, season.color)
                    masteryStat("Band", band.range, band.color)
                    masteryStat("Cards", "\(pool.count)", domain.color)
                }

                VStack(alignment: .leading, spacing: 7) {
                    Text(season.focus)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(season.color)
                    Text(season.drillRule)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Text(season.mistakeFilter)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Text(band.cue)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
                .rahhPanel()

                if let card = current {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Card \(min(index + 1, pool.count)) of \(pool.count)")
                                .font(.caption2.monospacedDigit())
                                .foregroundColor(.secondary)
                            Spacer(minLength: 0)
                            Text("\(store.state.drillCorrect[card.id] ?? 0)/\(store.state.drillReviews[card.id] ?? 0)")
                                .font(.caption2.monospacedDigit())
                                .foregroundColor(RahhStyle.mint)
                        }

                        Text(card.prompt)
                            .font(.subheadline.weight(.semibold))

                        Button(action: { showAnswer.toggle() }) {
                            Label(showAnswer ? "Hide answer" : "Reveal answer", systemImage: showAnswer ? "eye.slash.fill" : "eye.fill")
                                .font(.caption.weight(.bold))
                        }
                        .buttonStyle(.borderless)
                        .foregroundColor(domain.color)

                        if showAnswer {
                            VStack(alignment: .leading, spacing: 7) {
                                Text(card.answer)
                                    .font(.headline)
                                    .foregroundColor(domain.color)
                                Text(card.detail)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                if let url = URL(string: card.source) {
                                    Link("Reference", destination: url)
                                        .font(.caption2)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10)
                            .rahhPanel()
                        }

                        HStack(spacing: 8) {
                            Button(action: { grade(card, correct: false) }) {
                                Label("Miss", systemImage: "xmark.circle.fill")
                            }
                            Button(action: { grade(card, correct: true) }) {
                                Label("Got it", systemImage: "checkmark.seal.fill")
                            }
                            Button(action: nextCard) {
                                Label("Next", systemImage: "arrow.right.circle.fill")
                            }
                        }
                        .font(.caption.weight(.bold))
                        .buttonStyle(.borderless)
                        .foregroundColor(domain.color)

                        Text(message)
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(RahhStyle.mint)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .rahhPanel()
                } else {
                    Text("No cards match this path.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle("Drill Lanes")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func masteryStat(_ title: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.caption.weight(.bold))
                .foregroundColor(color)
                .lineLimit(1)
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .rahhPanel()
    }

    private func reset() {
        index = 0
        showAnswer = false
        message = "Answer first, then flip the card."
    }

    private func nextCard() {
        guard !pool.isEmpty else { return }
        index = (index + 1) % pool.count
        showAnswer = false
        message = "New card. Pick your move first."
    }

    private func grade(_ card: ChessMasteryCard, correct: Bool) {
        store.recordDrill(card.id, correct: correct)
        message = correct ? "Correct. Logged." : "Missed. Put it in the next review."
        nextCard()
    }
}

struct ChessSkillMatrixView: View {
    @EnvironmentObject private var store: ChessSaveStore
    @State private var season: ChessSeasonStyle = .standard
    @State private var band: ChessRatingBand = .intermediate

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Label("Skill matrix", systemImage: "grid.rectangle.fill")
                    .font(.headline)
                Text("See what you have practiced and where you keep missing.")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Picker("Mode", selection: $season) {
                    ForEach(ChessSeasonStyle.allCases) { item in
                        Text(item.title).tag(item)
                    }
                }
                .pickerStyle(.segmented)

                Picker("Band", selection: $band) {
                    ForEach(ChessRatingBand.allCases) { item in
                        Text(item.title).tag(item)
                    }
                }
                .pickerStyle(.menu)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(ChessSkillDomain.allCases) { domain in
                        VStack(alignment: .leading, spacing: 5) {
                            Label(domain.title, systemImage: domain.icon)
                                .font(.caption.weight(.bold))
                                .foregroundColor(domain.color)
                            Text("\(cardCount(for: domain)) cards")
                                .font(.caption2.monospacedDigit())
                                .foregroundColor(.secondary)
                            Text(progressText(for: domain))
                                .font(.caption2.monospacedDigit())
                                .foregroundColor(reviewCount(for: domain) == 0 ? .secondary : RahhStyle.mint)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .rahhPanel()
                    }
                }

                NavigationLink(destination: ChessMasteryLabView()) {
                    Label("Open drills", systemImage: "arrow.right.circle.fill")
                        .font(.caption.weight(.bold))
                }
                .buttonStyle(.plain)
                .foregroundColor(season.color)
            }
            .padding()
        }
        .navigationTitle("Progress")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func cardCount(for domain: ChessSkillDomain) -> Int {
        ChessMasteryData.cards(season: season, band: band, domain: domain).count
    }

    private func reviewCount(for domain: ChessSkillDomain) -> Int {
        ChessMasteryData.cards(season: season, band: band, domain: domain)
            .reduce(0) { $0 + (store.state.drillReviews[$1.id] ?? 0) }
    }

    private func progressText(for domain: ChessSkillDomain) -> String {
        let cards = ChessMasteryData.cards(season: season, band: band, domain: domain)
        let reviews = cards.reduce(0) { $0 + (store.state.drillReviews[$1.id] ?? 0) }
        guard reviews > 0 else { return "Not started" }
        let correct = cards.reduce(0) { $0 + (store.state.drillCorrect[$1.id] ?? 0) }
        return "\(correct)/\(reviews) correct"
    }
}

struct ChessSeasonLabView: View {
    @State private var season: ChessSeasonStyle = .summer
    @State private var band: ChessRatingBand = .club

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Label("Chess seasons", systemImage: "sun.and.horizon.fill")
                    .font(.headline)
                Text("Summer: find the forcing move. Winter: scan for tactics. Standard mixes them.")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Picker("Mode", selection: $season) {
                    ForEach(ChessSeasonStyle.allCases) { item in
                        Text(item.title).tag(item)
                    }
                }
                .pickerStyle(.segmented)

                Picker("Band", selection: $band) {
                    ForEach(ChessRatingBand.allCases) { item in
                        Text(item.title).tag(item)
                    }
                }
                .pickerStyle(.menu)

                VStack(alignment: .leading, spacing: 7) {
                    Text(season.focus)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(season.color)
                    HStack {
                        Text(season.tempo)
                        Spacer(minLength: 0)
                        Text(season.mistakeFilter)
                    }
                    .font(.caption2.monospacedDigit())
                    .foregroundColor(.secondary)
                    Text(season.drillRule)
                        .font(.caption)
                    Text(band.cue)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .rahhPanel()

                ForEach(ChessSkillDomain.allCases) { domain in
                    HStack {
                        Label(domain.title, systemImage: domain.icon)
                            .font(.caption.weight(.semibold))
                            .foregroundColor(domain.color)
                        Spacer(minLength: 0)
                        Text("\(ChessMasteryData.count(season: season, band: band, domain: domain))")
                            .font(.caption2.monospacedDigit())
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 3)
                }

                NavigationLink(destination: ChessMasteryLabView()) {
                    Label("Start \(season.title)", systemImage: "play.circle.fill")
                        .font(.caption.weight(.bold))
                }
                .buttonStyle(.plain)
                .foregroundColor(season.color)

                Text("\(ChessSkillDomain.allCases.count) domains, \(ChessRatingBand.allCases.count) rating bands, \(ChessSeasonStyle.allCases.count) modes.")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .padding()
        }
        .navigationTitle("Summer & Winter")
        .navigationBarTitleDisplayMode(.inline)
    }
}
extension CubeMethodData {
    static let allRawLines: [String] = RahhResourceLibrary.lines(named: "cube_methods")
}

extension ChessMasteryData {
    static let allRawLines: [String] = RahhResourceLibrary.lines(named: "chess_mastery")
}
