import Foundation

/// Top-level curriculum categories in the learning hub.
enum LessonCategory: String, CaseIterable, Codable, Hashable, Identifiable, Sendable {
    case fingertricks = "Fingertricks 3D"
    case f2lAlternatives = "F2L Alternatives"
    case cfopCrossAndF2L = "CFOP Cross & F2L"
    case oll = "2-Look OLL"
    case pll = "2-Look & Pro PLL"

    var id: String { rawValue }

    var shortTitle: String {
        switch self {
        case .fingertricks: return "Fingertricks"
        case .f2lAlternatives: return "F2L Alternatives"
        case .cfopCrossAndF2L: return "Cross & F2L"
        case .oll: return "2-Look OLL"
        case .pll: return "PLL"
        }
    }

    var subtitle: String {
        switch self {
        case .fingertricks:
            return "Home grip, double-flicks, thumb pushes & slice speed"
        case .f2lAlternatives:
            return "Fast, low-alg shortcuts instead of memorizing 41 F2L cases"
        case .cfopCrossAndF2L:
            return "Bottom cross and core intuitive F2L pair insertions"
        case .oll:
            return "Orient the entire last layer with just 10 easy algorithms"
        case .pll:
            return "Permute the last layer cleanly with 2-Look & must-know PLLs"
        }
    }

    var systemImage: String {
        switch self {
        case .fingertricks: return "hand.raised.fingers.spread.fill"
        case .f2lAlternatives: return "sparkles"
        case .cfopCrossAndF2L: return "cube.fill"
        case .oll: return "sun.max.fill"
        case .pll: return "arrow.triangle.2.circlepath"
        }
    }
}

enum DifficultyLevel: String, CaseIterable, Codable, Hashable, Sendable {
    case beginner = "Beginner"
    case alternative = "Easy Alt"
    case intermediate = "Intermediate"
    case advanced = "Speed Pro"
}

/// Complete lesson item displayed in the curriculum and interactive 3D player.
struct CubeLesson: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let category: LessonCategory
    let difficulty: DifficultyLevel
    let algorithm: String
    let setupOverride: String?
    let maskMode: CubeMaskMode
    let startSolved: Bool
    let recognitionCue: String
    let whyItWorks: String
    let alternativeComparison: String?
    let keyFingertrickFocus: String
    let targetTPS: String

    var moves: [CubeMove] {
        AlgorithmParser.parse(algorithm)
    }

    /// Moves applied to a solved cube before playing the lesson.
    var setupMoves: [CubeMove] {
        if let setupOverride {
            return AlgorithmParser.parse(setupOverride)
        }
        if startSolved {
            return []
        }
        return AlgorithmParser.invert(moves)
    }

    var moveCountHTM: Int {
        moves.filter { $0.base != .x && $0.base != .y && $0.base != .z }.count
    }
}

/// Curated speedcubing curriculum covering 3D Fingertricks, Easy F2L Alternatives, and CFOP.
enum CubeCurriculum {
    static let allLessons: [CubeLesson] = fingertrickLessons
        + f2lAlternativeLessons
        + crossAndF2LLessons
        + ollLessons
        + pllLessons

    static func lessons(in category: LessonCategory) -> [CubeLesson] {
        allLessons.filter { $0.category == category }
    }

    // MARK: - 1. Fingertricks 3D
    static let fingertrickLessons: [CubeLesson] = [
        CubeLesson(
            id: "ft-sexy-move",
            title: "Home Grip & Sexy Move",
            category: .fingertricks,
            difficulty: .beginner,
            algorithm: "(R U R' U')",
            setupOverride: nil,
            maskMode: .full,
            startSolved: true,
            recognitionCue: "The #1 speedcubing trigger: zero regrips from home grip.",
            whyItWorks: "Your right thumb stays anchored on Front-Center/DFR while your right wrist turns R/R' and your index fingers flick U/U'. Repeating it 6 times returns the cube to solved.",
            alternativeComparison: "Mastering this 4-move flow unlocks Keyhole, 8355, OLL, and T/Y-Perm speed.",
            keyFingertrickFocus: "Right wrist up -> Right index flick -> Right wrist down -> Left index flick.",
            targetTPS: "6–10 TPS"
        ),
        CubeLesson(
            id: "ft-reverse-sexy",
            title: "Reverse Sexy (F2L Insert)",
            category: .fingertricks,
            difficulty: .beginner,
            algorithm: "(U R U' R')",
            setupOverride: nil,
            maskMode: .f2l,
            startSolved: false,
            recognitionCue: "Standard 4-move front-right F2L & Keyhole insertion.",
            whyItWorks: "Flicking U first with your right index pre-loads your right wrist to open the slot with R, then your left index flicks U' cleanly before R' closes.",
            alternativeComparison: "Replaces the 8-move beginner layer-by-layer edge formula when paired with Keyhole.",
            keyFingertrickFocus: "Right index -> Right wrist -> Left index -> Right wrist.",
            targetTPS: "6–9 TPS"
        ),
        CubeLesson(
            id: "ft-u2-double-flick",
            title: "U2 Index-Middle Double Flick",
            category: .fingertricks,
            difficulty: .beginner,
            algorithm: "R U2 R' U2 R U2 R'",
            setupOverride: nil,
            maskMode: .full,
            startSolved: true,
            recognitionCue: "Eliminates slow two-step U + U pauses.",
            whyItWorks: "Hook your right index and middle fingers together behind UBR. Flick with index first, then immediately follow with middle for a crisp 180° turn.",
            alternativeComparison: "Saves ~0.25s per U2 compared to regripping or doing two separate index flicks.",
            keyFingertrickFocus: "Flick UBR with Right Index, then immediately with Right Middle.",
            targetTPS: "5–8 TPS"
        ),
        CubeLesson(
            id: "ft-sledgehammer",
            title: "Sledgehammer (Thumb F')",
            category: .fingertricks,
            difficulty: .intermediate,
            algorithm: "(R' F R F')",
            setupOverride: nil,
            maskMode: .full,
            startSolved: false,
            recognitionCue: "Used for edge orientation (EO) during F2L & OLL/PLL.",
            whyItWorks: "Rotate R' down toward you so your right thumb moves onto the URF/FRD sticker naturally, then push F' upward with your right thumb without letting go!",
            alternativeComparison: "Lets you orient bad F2L edges without rotating the cube (no y/y' needed).",
            keyFingertrickFocus: "Right wrist down -> Right index F -> Right wrist up -> Right thumb push F'.",
            targetTPS: "5–8 TPS"
        ),
        CubeLesson(
            id: "ft-hedgeslammer",
            title: "Hedgeslammer (Left/Right Flow)",
            category: .fingertricks,
            difficulty: .intermediate,
            algorithm: "(F R' F' R)",
            setupOverride: nil,
            maskMode: .full,
            startSolved: false,
            recognitionCue: "Inverse of Sledgehammer—great for left/front inserts.",
            whyItWorks: "Push F down with your right index (or left thumb up on DFL), roll R' down, push F' up with your right thumb, and return R.",
            alternativeComparison: "Pairs seamlessly with Keyhole to insert flipped front-right edges in 4 moves.",
            keyFingertrickFocus: "Right index F -> Wrist R' -> Right thumb F' -> Wrist R.",
            targetTPS: "5–7 TPS"
        ),
        CubeLesson(
            id: "ft-d-ring-push",
            title: "D / D' Ring Finger Push",
            category: .fingertricks,
            difficulty: .intermediate,
            algorithm: "R2 D R' U2 R D' R' U2 R'",
            setupOverride: nil,
            maskMode: .oll,
            startSolved: false,
            recognitionCue: "Essential for Keyhole alignment, Headlights OLL, and A-Perms.",
            whyItWorks: "Keep both thumbs on the front face; tuck your left ring finger behind DBL to push D, and your right ring finger behind DBR to push D'.",
            alternativeComparison: "Keyhole relies on fast D/D' ring pushes so you never rotate the whole cube.",
            keyFingertrickFocus: "Left ring pushes DBL -> Right ring pushes DBR.",
            targetTPS: "4–7 TPS"
        ),
        CubeLesson(
            id: "ft-m-slice-flicks",
            title: "M' & M2 Slice Ring-Middle Flick",
            category: .fingertricks,
            difficulty: .advanced,
            algorithm: "M2 U M2 U2 M2 U M2",
            setupOverride: nil,
            maskMode: .full,
            startSolved: false,
            recognitionCue: "H-Perm drill for mastering effortless M-slice speed.",
            whyItWorks: "Pinch the L and R layers between your thumbs and middle/index fingers. Push the BD bottom-back sticker forward with your ring finger, then middle finger for M2.",
            alternativeComparison: "2x faster than awkward R/L slice workarounds for H-Perm, Z-Perm, and Roux LSE.",
            keyFingertrickFocus: "Left/Right Ring -> Middle double flick on BD edge.",
            targetTPS: "6–9 TPS"
        ),
        CubeLesson(
            id: "ft-left-mirror",
            title: "Left-Hand Symmetry Trigger",
            category: .fingertricks,
            difficulty: .beginner,
            algorithm: "(L' U' L U)",
            setupOverride: nil,
            maskMode: .full,
            startSolved: true,
            recognitionCue: "Left-hand mirror of Sexy Move for left-slot F2L.",
            whyItWorks: "Training your left wrist and left index finger prevents slow cube rotations (y/y2) whenever a pair belongs in the front-left slot.",
            alternativeComparison: "Avoids y rotations completely for left-slot F2L and Keyhole.",
            keyFingertrickFocus: "Left wrist up -> Left index flick U' -> Left wrist down -> Right index U.",
            targetTPS: "5–8 TPS"
        )
    ]

    // MARK: - 2. Easy Alternatives to F2L
    static let f2lAlternativeLessons: [CubeLesson] = [
        CubeLesson(
            id: "alt-keyhole-edge",
            title: "Keyhole: 4-Move Edge Insert",
            category: .f2lAlternatives,
            difficulty: .alternative,
            algorithm: "D' (R U' R') D",
            setupOverride: nil,
            maskMode: .f2l,
            startSolved: false,
            recognitionCue: "Leave 1 Cross corner unsolved as your 'keyhole', then drop edges fast!",
            whyItWorks: "With an unsolved bottom corner (the keyhole) aligned under the FR slot using D', R U' R' drops the FR middle edge straight in without disturbing the 3 solved corners!",
            alternativeComparison: "Replaces the 8-move beginner edge alg (U R U' R' U' F' U F) AND skips memorizing 41 F2L cases. Cuts F2L move count by ~35% immediately.",
            keyFingertrickFocus: "Right ring flicks D' -> Right wrist R -> Left index U' -> Wrist R' -> Left ring D.",
            targetTPS: "5–8 TPS"
        ),
        CubeLesson(
            id: "alt-keyhole-flipped",
            title: "Keyhole: Flipped Edge Sledge",
            category: .f2lAlternatives,
            difficulty: .alternative,
            algorithm: "D' (R' F R F') D",
            setupOverride: nil,
            maskMode: .f2l,
            startSolved: false,
            recognitionCue: "When the keyhole edge needs its front color matched (flipped orientation).",
            whyItWorks: "Instead of doing a y rotation, align the keyhole with D', perform Sledgehammer (R' F R F'), and align back with D.",
            alternativeComparison: "Zero cube rotations, zero F2L pair lookup—handles all 'flipped edge' Keyhole inserts.",
            keyFingertrickFocus: "Right ring D' -> Sledgehammer with thumb F' -> Left ring D.",
            targetTPS: "5–7 TPS"
        ),
        CubeLesson(
            id: "alt-keyhole-corner",
            title: "Keyhole: Corner Drop (Edge Solved)",
            category: .f2lAlternatives,
            difficulty: .alternative,
            algorithm: "D (R U R') D'",
            setupOverride: nil,
            maskMode: .f2l,
            startSolved: false,
            recognitionCue: "Reverse Keyhole: use an open edge slot to drop in bottom corners!",
            whyItWorks: "Before inserting your last middle edge, rotate D so an unsolved corner spot sits under an open edge slot, drop the corner with R U R', and restore D'.",
            alternativeComparison: "Great when an easy edge is already solved or you want full F2L flexibility with beginner intuition.",
            keyFingertrickFocus: "Left ring D -> Wrist R + Index U + Wrist R' -> Right ring D'.",
            targetTPS: "5–8 TPS"
        ),
        CubeLesson(
            id: "alt-8355-working-corner",
            title: "8355 Working-Corner Method",
            category: .f2lAlternatives,
            difficulty: .alternative,
            algorithm: "(R U R' U') U' (R U R')",
            setupOverride: nil,
            maskMode: .f2l,
            startSolved: false,
            recognitionCue: "Solve 3 corners + 3 edges using ONLY Sexy Move variants.",
            whyItWorks: "Like Keyhole, 8355 keeps one 'working corner' free. After dropping edges in 3–4 moves, you finish the final corner + last layer edges with simple 4-move commutators!",
            alternativeComparison: "Lowest memorization alternative to full CFOP: needs almost zero algorithms while averaging sub-25s.",
            keyFingertrickFocus: "Flow straight from Sexy Move into the 3-move R U R' insert.",
            targetTPS: "5–8 TPS"
        ),
        CubeLesson(
            id: "alt-3trig-hide-pair",
            title: "3-Trigger Intuitive: Hide & Pair",
            category: .f2lAlternatives,
            difficulty: .alternative,
            algorithm: "(R U' R') U2 (R U R')",
            setupOverride: nil,
            maskMode: .f2l,
            startSolved: false,
            recognitionCue: "Same color on Top for corner & edge -> hide corner, swing edge, pair!",
            whyItWorks: "Hide the corner in back/bottom with R U' R' (or R U2 R'), align the edge, then bring them back up paired together.",
            alternativeComparison: "Replaces ~16 separate CFOP F2L algorithms with one visual rule: 'Hide corner, move edge, restore.'",
            keyFingertrickFocus: "No regrip: R wrist -> U' left index -> U2 double-flick -> R U R'.",
            targetTPS: "5–8 TPS"
        ),
        CubeLesson(
            id: "alt-3trig-white-up",
            title: "3-Trigger Intuitive: White-On-Top Fix",
            category: .f2lAlternatives,
            difficulty: .alternative,
            algorithm: "(R U2 R') U' (R U R')",
            setupOverride: nil,
            maskMode: .f2l,
            startSolved: false,
            recognitionCue: "Corner has bottom (White) facing UP -> line edge up first, then R U2 R'.",
            whyItWorks: "Match the edge's side sticker to its center, turn the edge away with R U2 R' so the corner flips onto the edge as a solved pair, then insert!",
            alternativeComparison: "Much faster than doing 3x Sexy Move (12 moves) and way easier than memorizing 8 separate White-up F2L cases.",
            keyFingertrickFocus: "U2 double-flick seamlessly during R U2 R'.",
            targetTPS: "5–8 TPS"
        ),
        CubeLesson(
            id: "alt-2gen-no-rotate",
            title: "2-Gen <R, U> No-Rotation F2L",
            category: .f2lAlternatives,
            difficulty: .intermediate,
            algorithm: "(R U' R' U) (R U' R')",
            setupOverride: nil,
            maskMode: .f2l,
            startSolved: false,
            recognitionCue: "Pair corner & edge in Front-Right using strictly R and U moves.",
            whyItWorks: "Whenever the edge is properly oriented (front/top matches front/right), you never need F moves or y cube rotations—only R and U!",
            alternativeComparison: "2-gen <R, U> inserts reach 8+ TPS easily and avoid the pause of rotating the cube.",
            keyFingertrickFocus: "Stay locked in home grip: right wrist + alternating right/left index.",
            targetTPS: "6–9 TPS"
        ),
        CubeLesson(
            id: "alt-lbl-comparison",
            title: "LBL Edge Insert (Why F2L/Keyhole Wins)",
            category: .f2lAlternatives,
            difficulty: .beginner,
            algorithm: "(U R U' R') (U' F' U F)",
            setupOverride: nil,
            maskMode: .f2l,
            startSolved: false,
            recognitionCue: "Classic beginner middle-layer edge insert (8 moves + regrip).",
            whyItWorks: "It kicks out the solved corner while pairing it with the edge, then re-inserts both—taking 8 moves per edge after corners are already done.",
            alternativeComparison: "Compare this 8-move + F-regrip sequence to Keyhole's 5-move D' (R U' R') D or Intuitive F2L's 4-move (U R U' R')!",
            keyFingertrickFocus: "Notice the awkward U' -> F' transition that Keyhole completely eliminates.",
            targetTPS: "4–6 TPS"
        )
    ]

    // MARK: - 3. CFOP Cross & Core F2L
    static let crossAndF2LLessons: [CubeLesson] = [
        CubeLesson(
            id: "cfop-cross-flip",
            title: "Cross: Flipped Edge Fix",
            category: .cfopCrossAndF2L,
            difficulty: .beginner,
            algorithm: "F R' D' R F2",
            setupOverride: nil,
            maskMode: .crossOnly,
            startSolved: false,
            recognitionCue: "Front bottom cross edge is in place, but flipped upside down.",
            whyItWorks: "Swing it to the side with F, tuck it down cleanly with R' D' R while preserving adjacent cross edges, then finish with F2.",
            alternativeComparison: "Standard 5-move fix for a bad cross edge without ruining the other 3 cross edges.",
            keyFingertrickFocus: "Right index F -> Wrist R' -> Right ring D' -> Wrist R -> Double F2.",
            targetTPS: "4–6 TPS"
        ),
        CubeLesson(
            id: "cfop-f2l-basic-right",
            title: "F2L Case 1: Basic Right Insert",
            category: .cfopCrossAndF2L,
            difficulty: .beginner,
            algorithm: "U R U' R'",
            setupOverride: nil,
            maskMode: .f2l,
            startSolved: false,
            recognitionCue: "Corner & edge are split in U with opposite colors on top (White facing Front).",
            whyItWorks: "U moves the corner aside while opening the path, R lifts the slot to pick up the edge, U' pairs them, and R' drops the pair into Front-Right.",
            alternativeComparison: "Fundamental building block of every F2L solve.",
            keyFingertrickFocus: "Right index U -> Wrist R -> Left index U' -> Wrist R'.",
            targetTPS: "7–10 TPS"
        ),
        CubeLesson(
            id: "cfop-f2l-back-insert",
            title: "F2L Back-Right Slot (No Rotation)",
            category: .cfopCrossAndF2L,
            difficulty: .intermediate,
            algorithm: "U' R' U R",
            setupOverride: nil,
            maskMode: .f2l,
            startSolved: false,
            recognitionCue: "Insert a pair directly into Back-Right without rotating the cube.",
            whyItWorks: "Inserting into back slots first keeps front slots open so lookahead is dramatically easier—all pieces stay visible in front!",
            alternativeComparison: "Beats doing y2 + front insert by ~0.6s per slot.",
            keyFingertrickFocus: "Left index U' -> Wrist R' -> Right index U -> Wrist R.",
            targetTPS: "7–10 TPS"
        ),
        CubeLesson(
            id: "cfop-f2l-split-pair",
            title: "F2L: Both in Slot (Mis-paired)",
            category: .cfopCrossAndF2L,
            difficulty: .intermediate,
            algorithm: "(R U' R' U) (R U2 R') U (R U' R')",
            setupOverride: nil,
            maskMode: .f2l,
            startSolved: false,
            recognitionCue: "Corner & edge sit together in the FR slot, but the edge is flipped or mismatched.",
            whyItWorks: "Extract and split them cleanly with R U' R' U R U2 R', then drop the solved pair straight back into FR.",
            alternativeComparison: "Purely 2-gen <R, U>—zero rotations, high TPS.",
            keyFingertrickFocus: "Stay in home grip and nail the U2 double-flick.",
            targetTPS: "6–9 TPS"
        )
    ]

    // MARK: - 4. 2-Look OLL (10 Easy Algorithms)
    static let ollLessons: [CubeLesson] = [
        CubeLesson(
            id: "oll-eo-line",
            title: "OLL EO: Line (FRURUF)",
            category: .oll,
            difficulty: .beginner,
            algorithm: "F (R U R' U') F'",
            setupOverride: nil,
            maskMode: .oll,
            startSolved: false,
            recognitionCue: "Horizontal yellow bar across the middle (3 stickers in a line).",
            whyItWorks: "Hold the yellow bar horizontally. F sets up the top edges, Sexy Move (R U R' U') flips two edges, and F' restores the F2L pair.",
            alternativeComparison: "Only 6 moves—the simplest OLL step in CFOP.",
            keyFingertrickFocus: "Right index F -> Sexy Move -> Right thumb push F'.",
            targetTPS: "7–10 TPS"
        ),
        CubeLesson(
            id: "oll-eo-lshape",
            title: "OLL EO: L-Shape (Wide f)",
            category: .oll,
            difficulty: .beginner,
            algorithm: "f (R U R' U') f'",
            setupOverride: nil,
            maskMode: .oll,
            startSolved: false,
            recognitionCue: "Small yellow L shape pointing to Front and Right (or back-left).",
            whyItWorks: "Place the L shape in front-right (edges at UF and UR), then do wide f (F+S), Sexy Move, and wide f'.",
            alternativeComparison: "Much faster than doing F (R U R' U')2 F' from back-left.",
            keyFingertrickFocus: "Wide f with right index, wide f' with right thumb.",
            targetTPS: "6–9 TPS"
        ),
        CubeLesson(
            id: "oll-eo-dot",
            title: "OLL EO: Dot Case (No Top Edges)",
            category: .oll,
            difficulty: .beginner,
            algorithm: "F (R U R' U') F' f (R U R' U') f'",
            setupOverride: nil,
            maskMode: .oll,
            startSolved: false,
            recognitionCue: "Only the Yellow center is facing up (0 yellow edges oriented).",
            whyItWorks: "Combines Line OLL + Wide L-Shape OLL back-to-back to orient all 4 top edges at once.",
            alternativeComparison: "Zero extra memorization—just chain the two EO triggers you already know!",
            keyFingertrickFocus: "Use right thumb for F' straight into wide f with right index.",
            targetTPS: "5–8 TPS"
        ),
        CubeLesson(
            id: "oll-sune",
            title: "OLL 27: Sune",
            category: .oll,
            difficulty: .beginner,
            algorithm: "R U R' U R U2 R'",
            setupOverride: nil,
            maskMode: .oll,
            startSolved: false,
            recognitionCue: "Yellow cross + 1 solved corner at Front-Left; Front-Right sticker faces Front.",
            whyItWorks: "Takes the FR F2L pair out with R U R', pushes it around with U R U2, and drops it back with R'.",
            alternativeComparison: "Pure <R, U> 7-move classic—most famous OLL in speedcubing.",
            keyFingertrickFocus: "Right index U -> Right index U -> Right index+middle U2.",
            targetTPS: "8–12 TPS"
        ),
        CubeLesson(
            id: "oll-antisune",
            title: "OLL 26: Anti-Sune",
            category: .oll,
            difficulty: .beginner,
            algorithm: "R U2 R' U' R U' R'",
            setupOverride: nil,
            maskMode: .oll,
            startSolved: false,
            recognitionCue: "Yellow cross + 1 solved corner at Back-Right; Front-Right sticker faces Right.",
            whyItWorks: "Exact inverse of Sune! You don't even need a left-handed mirror if you prefer <R, U> right-hand speed.",
            alternativeComparison: "Keeps everything in your dominant right hand.",
            keyFingertrickFocus: "Pre-grip thumb on Front for R -> U2 double-flick -> Left index U'.",
            targetTPS: "8–11 TPS"
        ),
        CubeLesson(
            id: "oll-h",
            title: "OLL 21: H (Double Sune)",
            category: .oll,
            difficulty: .beginner,
            algorithm: "R U R' U R U' R' U R U2 R'",
            setupOverride: nil,
            maskMode: .oll,
            startSolved: false,
            recognitionCue: "Yellow cross + 0 corners oriented; headlights on BOTH Front & Back.",
            whyItWorks: "Sune + Anti-Sune cancel into a pure 2-gen <R, U> rhythm.",
            alternativeComparison: "Easy to learn because it's just Sexy Move + R U2 R' with an extra R U' R' U.",
            keyFingertrickFocus: "Alternating right and left index U/U' flicks, ending with U2 double-flick.",
            targetTPS: "7–10 TPS"
        ),
        CubeLesson(
            id: "oll-pi",
            title: "OLL 22: Pi",
            category: .oll,
            difficulty: .intermediate,
            algorithm: "R U2 R2 U' R2 U' R2 U2 R",
            setupOverride: nil,
            maskMode: .oll,
            startSolved: false,
            recognitionCue: "Yellow cross + 0 corners; headlights on Left, opposite stickers on Front/Back.",
            whyItWorks: "Strictly <R, U> using R2 double-turns and U2 double-flicks—zero regrips if you start with thumb on bottom!",
            alternativeComparison: "Fastest Pi alg for speedcubing; flows continuously.",
            keyFingertrickFocus: "Start with right thumb on DFR so R2 leaves your thumb on Front.",
            targetTPS: "7–10 TPS"
        ),
        CubeLesson(
            id: "oll-u-headlights",
            title: "OLL 23: Headlights (U)",
            category: .oll,
            difficulty: .intermediate,
            algorithm: "R2 D R' U2 R D' R' U2 R'",
            setupOverride: nil,
            maskMode: .oll,
            startSolved: false,
            recognitionCue: "Two back corners solved; two front corners have yellow headlights facing Front.",
            whyItWorks: "Uses D/D' ring-finger pushes to swap corner twist orientation cleanly in 9 moves.",
            alternativeComparison: "Notice how D/D' ring fingertricks make this sub-0.8s.",
            keyFingertrickFocus: "Left ring D -> U2 double-flick -> Right ring D' -> U2 double-flick.",
            targetTPS: "6–9 TPS"
        ),
        CubeLesson(
            id: "oll-t-chameleon",
            title: "OLL 24: Chameleon (T)",
            category: .oll,
            difficulty: .intermediate,
            algorithm: "r U R' U' r' F R F'",
            setupOverride: nil,
            maskMode: .oll,
            startSolved: false,
            recognitionCue: "Two right corners solved; left corners point Front and Back.",
            whyItWorks: "Fat Sexy Move (r U R' U') followed by Fat Sledgehammer (r' F R F')!",
            alternativeComparison: "Takes 10 seconds to memorize because it's just Sexy + Sledgehammer with wide r/r'.",
            keyFingertrickFocus: "Wide r -> U -> R' -> U' -> wide r' -> right index F -> R -> right thumb F'.",
            targetTPS: "7–10 TPS"
        ),
        CubeLesson(
            id: "oll-l-bowtie",
            title: "OLL 25: Bowtie (L)",
            category: .oll,
            difficulty: .intermediate,
            algorithm: "F' r U R' U' r' F R",
            setupOverride: nil,
            maskMode: .oll,
            startSolved: false,
            recognitionCue: "Two diagonal corners solved; front-right yellow sticker faces Front.",
            whyItWorks: "A cyclic shift of Chameleon! Move the last R to the front as F' and you get Bowtie.",
            alternativeComparison: "Reuse the exact same muscle memory as Chameleon.",
            keyFingertrickFocus: "Right thumb push F' (or left index pull) right into wide r U R' U'.",
            targetTPS: "6–9 TPS"
        )
    ]

    // MARK: - 5. 2-Look & Pro PLL
    static let pllLessons: [CubeLesson] = [
        CubeLesson(
            id: "pll-t-perm",
            title: "T-Perm (Adjacent Corners)",
            category: .pll,
            difficulty: .beginner,
            algorithm: "(R U R' U') R' F R2 U' R' U' (R U R') F'",
            setupOverride: nil,
            maskMode: .full,
            startSolved: false,
            recognitionCue: "Headlights on Left, matching blocks on Front-Left & Back-Left.",
            whyItWorks: "Starts with Sexy Move, pulls R' F R2 U' R' U', then finishes with R U R' F'. Handles all adjacent-corner swaps in 2-Look PLL!",
            alternativeComparison: "Single most important PLL to master—also teaches fast F' thumb flicks.",
            keyFingertrickFocus: "Sexy Move -> right index F -> R2 -> left index U' -> right thumb F'.",
            targetTPS: "7–11 TPS"
        ),
        CubeLesson(
            id: "pll-y-perm",
            title: "Y-Perm (Diagonal Corners)",
            category: .pll,
            difficulty: .beginner,
            algorithm: "F R U' R' U' R U R' F' (R U R' U') (R' F R F')",
            setupOverride: nil,
            maskMode: .full,
            startSolved: false,
            recognitionCue: "No headlights anywhere; solved corner block at Front-Left.",
            whyItWorks: "It's literally two OLL triggers combined (Modified OLL 37 + Sexy Move + Sledgehammer)!",
            alternativeComparison: "Handles every no-headlights case in 2-Look PLL.",
            keyFingertrickFocus: "Right index F -> flow through Sexy Move -> right thumb F' at the end.",
            targetTPS: "6–9 TPS"
        ),
        CubeLesson(
            id: "pll-ua-perm",
            title: "Ua-Perm (3-Edge Counter-Clockwise)",
            category: .pll,
            difficulty: .beginner,
            algorithm: "R U' R U R U R U' R' U' R2",
            setupOverride: nil,
            maskMode: .full,
            startSolved: false,
            recognitionCue: "Solved bar on Back; Front edge needs to go Right (CCW 3-cycle).",
            whyItWorks: "Pure 2-gen <R, U> edge cycle—no M slices required if you're still learning M-slice flicks!",
            alternativeComparison: "Beginner-friendly 2-gen alternative to M-slice Ua (M2 U M U2 M' U M2).",
            keyFingertrickFocus: "Keep home grip locked and alternate right/left index U/U'.",
            targetTPS: "7–11 TPS"
        ),
        CubeLesson(
            id: "pll-ub-perm",
            title: "Ub-Perm (3-Edge Clockwise)",
            category: .pll,
            difficulty: .beginner,
            algorithm: "R2 U R U R' U' R' U' R' U R'",
            setupOverride: nil,
            maskMode: .full,
            startSolved: false,
            recognitionCue: "Solved bar on Back; Front edge needs to go Left (CW 3-cycle).",
            whyItWorks: "Exact inverse of the 2-gen Ua-Perm.",
            alternativeComparison: "Pairs directly with Ua-Perm using only R and U.",
            keyFingertrickFocus: "Smooth R2 start with thumb on bottom so your wrist stays relaxed.",
            targetTPS: "7–11 TPS"
        ),
        CubeLesson(
            id: "pll-h-perm",
            title: "H-Perm (Opposite Edge Swap)",
            category: .pll,
            difficulty: .beginner,
            algorithm: "M2 U M2 U2 M2 U M2",
            setupOverride: nil,
            maskMode: .full,
            startSolved: false,
            recognitionCue: "All 4 corners solved; Front-Back & Left-Right edges swap straight across.",
            whyItWorks: "Only 7 moves using M2 and U/U2—often one of the fastest PLLs in any solve!",
            alternativeComparison: "Dramatically faster than 2-gen edge swaps.",
            keyFingertrickFocus: "Ring + middle double-flick on BD for M2, paired with U2 double-flick.",
            targetTPS: "8–12 TPS"
        ),
        CubeLesson(
            id: "pll-z-perm",
            title: "Z-Perm (Adjacent Edge Pairs)",
            category: .pll,
            difficulty: .intermediate,
            algorithm: "M' U M2 U M2 U M' U2 M2",
            setupOverride: nil,
            maskMode: .full,
            startSolved: false,
            recognitionCue: "Checkerboard on Front-Right and Left-Back adjacent edge pairs.",
            whyItWorks: "Uses M' single flicks and M2 double flicks with U turns in between.",
            alternativeComparison: "Much faster than running Ua + U + Ua in 3-look.",
            keyFingertrickFocus: "Left ring M' -> Right index U -> Ring+middle M2.",
            targetTPS: "7–10 TPS"
        ),
        CubeLesson(
            id: "pll-jb-perm",
            title: "Jb-Perm (Bonus Speed PLL)",
            category: .pll,
            difficulty: .advanced,
            algorithm: "(R U R' F') (R U R' U') R' F R2 U' R' U'",
            setupOverride: nil,
            maskMode: .full,
            startSolved: false,
            recognitionCue: "Full solved bar on Left; adjacent 2x1 block on Front-Right.",
            whyItWorks: "Same structure as T-Perm, just shifted! One of the fastest full PLLs in CFOP.",
            alternativeComparison: "Great first algorithm when upgrading from 2-Look PLL to Full PLL.",
            keyFingertrickFocus: "Right thumb F' on move 4, then flow straight into T-Perm ending.",
            targetTPS: "8–12 TPS"
        ),
        CubeLesson(
            id: "pll-aa-perm",
            title: "Aa-Perm (D2 Ring Finger Drill)",
            category: .pll,
            difficulty: .advanced,
            algorithm: "x (R' U R') D2 (R U' R') D2 R2 x'",
            setupOverride: nil,
            maskMode: .full,
            startSolved: false,
            recognitionCue: "2x2 corner-edge block at Front-Left; headlights on Back.",
            whyItWorks: "9-move commutator using x rotation and D2 double-flicks.",
            alternativeComparison: "Teaches D2 ring-pinky double flicks for high-speed solves.",
            keyFingertrickFocus: "Right ring + pinky double flick on DBR for D2.",
            targetTPS: "7–10 TPS"
        )
    ]
}
