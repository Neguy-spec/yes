import Foundation

/// Hand involved in executing a fingertrick.
enum FingerHand: String, Codable, Hashable, Sendable {
    case right = "Right Hand"
    case left = "Left Hand"
    case both = "Both / Regrip"
}

/// Specific finger or motion used to execute a move cleanly.
enum FingerType: String, Codable, Hashable, Sendable {
    case index = "Index"
    case middle = "Middle"
    case ring = "Ring"
    case thumb = "Thumb"
    case wrist = "Wrist"
    case regrip = "Regrip"
}

/// 3D sticker anchor and push direction used to visualize a fingertrick on the 3D cube.
struct FingerIndicatorSpec: Hashable, Sendable {
    /// Grid position of the cubie whose sticker the finger touches.
    let cubieX: Int
    let cubieY: Int
    let cubieZ: Int
    /// Face normal pointing out of the sticker being pushed.
    let faceNormalX: Double
    let faceNormalY: Double
    let faceNormalZ: Double
    /// Push direction vector in cube-space.
    let pushDirX: Double
    let pushDirY: Double
    let pushDirZ: Double
}

/// Coaching guidance for how to fingertrick a specific move.
struct FingertrickAdvice: Hashable, Sendable {
    let hand: FingerHand
    let finger: FingerType
    let summary: String
    let tip: String
    let indicator: FingerIndicatorSpec?
}

/// Rotation axis in standard cube coordinates (+X = Right, +Y = Up, +Z = Front).
enum CubeAxis: String, Codable, Hashable, Sendable {
    case x
    case y
    case z
}

/// Base WCA face, slice, wide layer, or whole-cube rotation.
enum CubeMoveBase: String, CaseIterable, Codable, Hashable, Sendable {
    case R, L, U, D, F, B
    case M, E, S
    case r, l, u, d, f, b
    case x, y, z

    /// Rotation axis in right-handed cube space (+X Right, +Y Up, +Z Front).
    var axis: CubeAxis {
        switch self {
        case .R, .L, .M, .r, .l, .x: return .x
        case .U, .D, .E, .u, .d, .y: return .y
        case .F, .B, .S, .f, .b, .z: return .z
        }
    }

    /// Sign of a clockwise (+1 quarter turn) rotation about the positive axis.
    /// Using right-hand rule around +X (right), +Y (up), +Z (front):
    /// Clockwise R (looking from +X toward origin) is -pi/2 around +X -> sign = -1.
    var clockwiseAxisSign: Int {
        switch self {
        case .R, .r, .x, .U, .u, .y, .F, .f, .z:
            return -1
        case .L, .l, .M, .D, .d, .E, .B, .b, .S:
            // L follows left face CW (+X), M follows L, D follows down face CW (+Y),
            // E follows D, B follows back face CW (+Z), S follows F -> wait: S follows F!
            return self == .S ? -1 : 1
        }
    }

    /// Which layer coordinates along `axis` rotate for this move.
    func matchesLayer(_ coord: Int) -> Bool {
        switch self {
        case .R, .U, .F: return coord == 1
        case .L, .D, .B: return coord == -1
        case .M, .E, .S: return coord == 0
        case .r, .u, .f: return coord >= 0
        case .l, .d, .b: return coord <= 0
        case .x, .y, .z: return true
        }
    }
}

/// Turn amount for a single move.
enum MoveModifier: String, Codable, Hashable, Sendable {
    case single = ""
    case prime = "'"
    case double = "2"

    var quarterTurns: Int {
        switch self {
        case .single: return 1
        case .prime: return -1
        case .double: return 2
        }
    }

    var inverted: MoveModifier {
        switch self {
        case .single: return .prime
        case .prime: return .single
        case .double: return .double
        }
    }
}

/// A single parsed move with optional trigger group id for UI visualization.
struct CubeMove: Identifiable, Hashable, Sendable {
    let id: UUID
    let base: CubeMoveBase
    let modifier: MoveModifier
    let triggerGroup: Int?

    init(
        id: UUID = UUID(),
        base: CubeMoveBase,
        modifier: MoveModifier = .single,
        triggerGroup: Int? = nil
    ) {
        self.id = id
        self.base = base
        self.modifier = modifier
        self.triggerGroup = triggerGroup
    }

    var notation: String {
        base.rawValue + modifier.rawValue
    }

    var inverted: CubeMove {
        CubeMove(base: base, modifier: modifier.inverted, triggerGroup: triggerGroup)
    }

    /// Signed right-handed rotation angle in radians around `base.axis`.
    var angleRadians: Double {
        let turns = Double(base.clockwiseAxisSign * modifier.quarterTurns)
        return turns * (.pi / 2.0)
    }

    /// Actionable speedcubing fingertrick cue for this move.
    var fingertrick: FingertrickAdvice {
        switch (base, modifier) {
        case (.R, .single):
            return FingertrickAdvice(
                hand: .right, finger: .wrist,
                summary: "Right wrist roll up (away)",
                tip: "Keep thumb on Front and middle/ring on Back-Right; turn from the wrist without shifting your grip.",
                indicator: FingerIndicatorSpec(cubieX: 1, cubieY: 0, cubieZ: 1, faceNormalX: 0, faceNormalY: 0, faceNormalZ: 1, pushDirX: 0, pushDirY: 1, pushDirZ: 0)
            )
        case (.R, .prime):
            return FingertrickAdvice(
                hand: .right, finger: .wrist,
                summary: "Right wrist roll down (toward you)",
                tip: "Pull the right face back toward home grip; keep your left hand steady on the left layers.",
                indicator: FingerIndicatorSpec(cubieX: 1, cubieY: 0, cubieZ: 1, faceNormalX: 0, faceNormalY: 0, faceNormalZ: 1, pushDirX: 0, pushDirY: -1, pushDirZ: 0)
            )
        case (.R, .double):
            return FingertrickAdvice(
                hand: .right, finger: .wrist,
                summary: "Full 180° right wrist turn",
                tip: "Pre-position your right thumb on DFR or UFR so you end cleanly back in home grip.",
                indicator: FingerIndicatorSpec(cubieX: 1, cubieY: 0, cubieZ: 1, faceNormalX: 0, faceNormalY: 0, faceNormalZ: 1, pushDirX: 0, pushDirY: 1, pushDirZ: 0)
            )
        case (.U, .single):
            return FingertrickAdvice(
                hand: .right, finger: .index,
                summary: "Right index flick on UBR",
                tip: "Hook the tip of your right index finger behind UBR and flick it forward/left.",
                indicator: FingerIndicatorSpec(cubieX: 1, cubieY: 1, cubieZ: -1, faceNormalX: 0, faceNormalY: 0, faceNormalZ: -1, pushDirX: -1, pushDirY: 0, pushDirZ: 0)
            )
        case (.U, .prime):
            return FingertrickAdvice(
                hand: .left, finger: .index,
                summary: "Left index flick on UBL",
                tip: "Hook your left index behind UBL and flick forward/right—never push U' with your right thumb if left index is free.",
                indicator: FingerIndicatorSpec(cubieX: -1, cubieY: 1, cubieZ: -1, faceNormalX: 0, faceNormalY: 0, faceNormalZ: -1, pushDirX: 1, pushDirY: 0, pushDirZ: 0)
            )
        case (.U, .double):
            return FingertrickAdvice(
                hand: .right, finger: .middle,
                summary: "Double flick: Index then Middle on UBR",
                tip: "Flick UBR with right index, immediately followed by right middle for a seamless U2 without regripping.",
                indicator: FingerIndicatorSpec(cubieX: 1, cubieY: 1, cubieZ: -1, faceNormalX: 0, faceNormalY: 0, faceNormalZ: -1, pushDirX: -1, pushDirY: 0, pushDirZ: 0)
            )
        case (.F, .single):
            return FingertrickAdvice(
                hand: .right, finger: .index,
                summary: "Right index push down on URF",
                tip: "Use right index to press URF down clockwise (or left thumb up on DLF during regripless triggers).",
                indicator: FingerIndicatorSpec(cubieX: 1, cubieY: 1, cubieZ: 1, faceNormalX: 0, faceNormalY: 1, faceNormalZ: 0, pushDirX: 0, pushDirY: -1, pushDirZ: 0)
            )
        case (.F, .prime):
            return FingertrickAdvice(
                hand: .right, finger: .thumb,
                summary: "Right thumb push up on FRD (or left index)",
                tip: "In R' F R F' (sledgehammer), push F' upward with your right thumb on DRF—no regrip!",
                indicator: FingerIndicatorSpec(cubieX: 1, cubieY: -1, cubieZ: 1, faceNormalX: 0, faceNormalY: 0, faceNormalZ: 1, pushDirX: 0, pushDirY: 1, pushDirZ: 0)
            )
        case (.F, .double):
            return FingertrickAdvice(
                hand: .right, finger: .index,
                summary: "Right index + middle double push on F",
                tip: "Execute two crisp index-middle pushes on UFR/FR without shifting your left hand.",
                indicator: FingerIndicatorSpec(cubieX: 1, cubieY: 1, cubieZ: 1, faceNormalX: 0, faceNormalY: 1, faceNormalZ: 0, pushDirX: 0, pushDirY: -1, pushDirZ: 0)
            )
        case (.L, .single):
            return FingertrickAdvice(
                hand: .left, finger: .wrist,
                summary: "Left wrist roll down (toward you)",
                tip: "Left thumb on Front, left middle/ring on Back-Left; turn clockwise from the left wrist.",
                indicator: FingerIndicatorSpec(cubieX: -1, cubieY: 0, cubieZ: 1, faceNormalX: 0, faceNormalY: 0, faceNormalZ: 1, pushDirX: 0, pushDirY: -1, pushDirZ: 0)
            )
        case (.L, .prime):
            return FingertrickAdvice(
                hand: .left, finger: .wrist,
                summary: "Left wrist roll up (away)",
                tip: "Mirror of R: roll the left face upward from home grip.",
                indicator: FingerIndicatorSpec(cubieX: -1, cubieY: 0, cubieZ: 1, faceNormalX: 0, faceNormalY: 0, faceNormalZ: 1, pushDirX: 0, pushDirY: 1, pushDirZ: 0)
            )
        case (.L, .double):
            return FingertrickAdvice(
                hand: .left, finger: .wrist,
                summary: "Full 180° left wrist turn",
                tip: "Rotate smoothly 180° while your right hand stabilizes the cube.",
                indicator: FingerIndicatorSpec(cubieX: -1, cubieY: 0, cubieZ: 1, faceNormalX: 0, faceNormalY: 0, faceNormalZ: 1, pushDirX: 0, pushDirY: -1, pushDirZ: 0)
            )
        case (.D, .single):
            return FingertrickAdvice(
                hand: .left, finger: .ring,
                summary: "Left ring push on DBL toward right",
                tip: "Keep your thumbs on Front; tuck left ring behind DBL and push to the right.",
                indicator: FingerIndicatorSpec(cubieX: -1, cubieY: -1, cubieZ: -1, faceNormalX: 0, faceNormalY: 0, faceNormalZ: -1, pushDirX: 1, pushDirY: 0, pushDirZ: 0)
            )
        case (.D, .prime):
            return FingertrickAdvice(
                hand: .right, finger: .ring,
                summary: "Right ring push on DBR toward left",
                tip: "Flick DBR toward the left with your right ring finger; essential for A-perm and Keyhole.",
                indicator: FingerIndicatorSpec(cubieX: 1, cubieY: -1, cubieZ: -1, faceNormalX: 0, faceNormalY: 0, faceNormalZ: -1, pushDirX: -1, pushDirY: 0, pushDirZ: 0)
            )
        case (.D, .double):
            return FingertrickAdvice(
                hand: .right, finger: .ring,
                summary: "Double ring flick on DBR",
                tip: "Flick with right ring then pinky (or left ring) so the D layer spins 180° smoothly.",
                indicator: FingerIndicatorSpec(cubieX: 1, cubieY: -1, cubieZ: -1, faceNormalX: 0, faceNormalY: 0, faceNormalZ: -1, pushDirX: -1, pushDirY: 0, pushDirZ: 0)
            )
        case (.B, .single):
            return FingertrickAdvice(
                hand: .right, finger: .ring,
                summary: "Right ring/index pull down on UBR",
                tip: "Use right ring on DBR or right index on UBR to turn B without rotating the whole cube.",
                indicator: FingerIndicatorSpec(cubieX: 1, cubieY: 1, cubieZ: -1, faceNormalX: 1, faceNormalY: 0, faceNormalZ: 0, pushDirX: 0, pushDirY: -1, pushDirZ: 0)
            )
        case (.B, .prime):
            return FingertrickAdvice(
                hand: .left, finger: .ring,
                summary: "Left ring pull or right index push up on UBR",
                tip: "In many algorithms, push UBR upward with your right index or pull DBL with left ring.",
                indicator: FingerIndicatorSpec(cubieX: -1, cubieY: -1, cubieZ: -1, faceNormalX: -1, faceNormalY: 0, faceNormalZ: 0, pushDirX: 0, pushDirY: 1, pushDirZ: 0)
            )
        case (.B, .double):
            return FingertrickAdvice(
                hand: .right, finger: .ring,
                summary: "180° back turn with ring/middle",
                tip: "Pinch the front layers with your thumbs while flicking B twice.",
                indicator: FingerIndicatorSpec(cubieX: 1, cubieY: 1, cubieZ: -1, faceNormalX: 1, faceNormalY: 0, faceNormalZ: 0, pushDirX: 0, pushDirY: -1, pushDirZ: 0)
            )
        case (.M, .prime):
            return FingertrickAdvice(
                hand: .left, finger: .ring,
                summary: "Ring push forward on BD edge",
                tip: "Hold L and R firmly with thumbs & middle fingers; push the BD sticker forward/up toward F with your ring finger.",
                indicator: FingerIndicatorSpec(cubieX: 0, cubieY: -1, cubieZ: -1, faceNormalX: 0, faceNormalY: 0, faceNormalZ: -1, pushDirX: 0, pushDirY: 1, pushDirZ: 0)
            )
        case (.M, .single):
            return FingertrickAdvice(
                hand: .right, finger: .ring,
                summary: "Push UF edge down or BD down",
                tip: "Push the top-back UB edge forward with index or pull DB down.",
                indicator: FingerIndicatorSpec(cubieX: 0, cubieY: 1, cubieZ: -1, faceNormalX: 0, faceNormalY: 1, faceNormalZ: 0, pushDirX: 0, pushDirY: 0, pushDirZ: 1)
            )
        case (.M, .double):
            return FingertrickAdvice(
                hand: .both, finger: .ring,
                summary: "Ring + Middle double flick on BD (M2)",
                tip: "Ring finger pushes BD forward, followed instantly by middle finger—the hallmark of H-perm and Z-perm!",
                indicator: FingerIndicatorSpec(cubieX: 0, cubieY: -1, cubieZ: -1, faceNormalX: 0, faceNormalY: 0, faceNormalZ: -1, pushDirX: 0, pushDirY: 1, pushDirZ: 0)
            )
        case (.r, .single):
            return FingertrickAdvice(
                hand: .right, finger: .wrist,
                summary: "Wide R (R + M') wrist roll up",
                tip: "Grip both right and middle slices together using your right hand and roll upward.",
                indicator: FingerIndicatorSpec(cubieX: 0, cubieY: 0, cubieZ: 1, faceNormalX: 0, faceNormalY: 0, faceNormalZ: 1, pushDirX: 0, pushDirY: 1, pushDirZ: 0)
            )
        case (.r, .prime):
            return FingertrickAdvice(
                hand: .right, finger: .wrist,
                summary: "Wide R' (R' + M) wrist roll down",
                tip: "Roll both right and middle slices back together cleanly.",
                indicator: FingerIndicatorSpec(cubieX: 0, cubieY: 0, cubieZ: 1, faceNormalX: 0, faceNormalY: 0, faceNormalZ: 1, pushDirX: 0, pushDirY: -1, pushDirZ: 0)
            )
        case (.u, .single):
            return FingertrickAdvice(
                hand: .right, finger: .index,
                summary: "Wide U (U + E') right index flick",
                tip: "Grip D-layer with thumbs and flick top two layers together with your right index.",
                indicator: FingerIndicatorSpec(cubieX: 1, cubieY: 0, cubieZ: -1, faceNormalX: 0, faceNormalY: 0, faceNormalZ: -1, pushDirX: -1, pushDirY: 0, pushDirZ: 0)
            )
        case (.u, .prime):
            return FingertrickAdvice(
                hand: .left, finger: .index,
                summary: "Wide U' (U' + E) left index flick",
                tip: "Hold D-layer steady and flick top two layers with your left index finger.",
                indicator: FingerIndicatorSpec(cubieX: -1, cubieY: 0, cubieZ: -1, faceNormalX: 0, faceNormalY: 0, faceNormalZ: -1, pushDirX: 1, pushDirY: 0, pushDirZ: 0)
            )
        case (.f, .single):
            return FingertrickAdvice(
                hand: .right, finger: .index,
                summary: "Wide f (F + S) index push",
                tip: "Press front two layers clockwise with right index (used in wide-sune OLL!).",
                indicator: FingerIndicatorSpec(cubieX: 1, cubieY: 1, cubieZ: 0, faceNormalX: 0, faceNormalY: 1, faceNormalZ: 0, pushDirX: 0, pushDirY: -1, pushDirZ: 0)
            )
        case (.f, .prime):
            return FingertrickAdvice(
                hand: .right, finger: .thumb,
                summary: "Wide f' (F' + S') thumb push",
                tip: "Lift front two layers counter-clockwise with right thumb.",
                indicator: FingerIndicatorSpec(cubieX: 1, cubieY: -1, cubieZ: 0, faceNormalX: 0, faceNormalY: 0, faceNormalZ: 1, pushDirX: 0, pushDirY: 1, pushDirZ: 0)
            )
        case (.x, _), (.y, _), (.z, _):
            return FingertrickAdvice(
                hand: .both, finger: .regrip,
                summary: "Whole-cube \(base.rawValue)\(modifier.rawValue) rotation",
                tip: "Minimize cube rotations during F2L when possible—use Keyhole or back-slot inserts instead of y/y2!",
                indicator: nil
            )
        default:
            return FingertrickAdvice(
                hand: .both, finger: .wrist,
                summary: "Execute \(base.rawValue)\(modifier.rawValue) smoothly",
                tip: "Stay relaxed in home grip and avoid releasing both thumbs at the same time.",
                indicator: nil
            )
        }
    }
}

/// Parses standard WCA/CFOP algorithm strings (including trigger parentheses & Rw/Uw notation).
enum AlgorithmParser {
    static func parse(_ notation: String) -> [CubeMove] {
        var result: [CubeMove] = []
        var groupCounter = 0
        var activeGroup: Int? = nil

        // Normalize wide notations like Rw -> r, Uw -> u, etc.
        let cleaned = notation
            .replacingOccurrences(of: "Rw", with: "r")
            .replacingOccurrences(of: "Lw", with: "l")
            .replacingOccurrences(of: "Uw", with: "u")
            .replacingOccurrences(of: "Dw", with: "d")
            .replacingOccurrences(of: "Fw", with: "f")
            .replacingOccurrences(of: "Bw", with: "b")
            .replacingOccurrences(of: "’", with: "'")

        let chars = Array(cleaned)
        var i = 0
        while i < chars.count {
            let ch = chars[i]
            if ch == "(" {
                groupCounter += 1
                activeGroup = groupCounter
                i += 1
                continue
            }
            if ch == ")" {
                activeGroup = nil
                i += 1
                continue
            }
            if ch.isWhitespace {
                i += 1
                continue
            }
            let s = String(ch)
            if let base = CubeMoveBase(rawValue: s) {
                var modifier: MoveModifier = .single
                if i + 1 < chars.count {
                    let next = chars[i + 1]
                    if next == "'" {
                        modifier = .prime
                        i += 1
                    } else if next == "2" {
                        modifier = .double
                        i += 1
                        // Handle optional "2'" like R2'
                        if i + 1 < chars.count && chars[i + 1] == "'" {
                            i += 1
                        }
                    }
                }
                result.append(CubeMove(base: base, modifier: modifier, triggerGroup: activeGroup))
            }
            i += 1
        }
        return result
    }

    static func invert(_ moves: [CubeMove]) -> [CubeMove] {
        moves.reversed().map { $0.inverted }
    }

    static func format(_ moves: [CubeMove]) -> String {
        moves.map(\.notation).joined(separator: " ")
    }
}
