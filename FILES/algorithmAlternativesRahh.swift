import Foundation

struct AlgorithmOption: Identifiable, Hashable, Sendable {
    let id: String
    let label: String
    let algorithm: String
    let source: String

    var moves: [CubeMove] {
        AlgorithmParser.parse(algorithm)
    }

    var moveCountHTM: Int {
        moves.filter { $0.base != .x && $0.base != .y && $0.base != .z }.count
    }

    var fingertrickFocus: String {
        moves.map { "\($0.notation): \($0.fingertrick.hand.rawValue) \($0.fingertrick.finger.rawValue), \($0.fingertrick.summary)" }.joined(separator: " · ")
    }

    var chunks: [String] {
        let sequence = moves.map(\.notation)
        guard !sequence.isEmpty else { return [] }
        var result: [String] = []
        var current: [String] = []
        for move in sequence {
            current.append(move)
            if current.count == 3 {
                result.append(current.joined(separator: " "))
                current = []
            }
        }
        if !current.isEmpty { result.append(current.joined(separator: " ")) }
        return result
    }
}

enum AlgorithmAlternativeStore {
    static let byLessonID: [String: [AlgorithmOption]] = [
        "ft-sexy-move": [
            AlgorithmOption(id: "ft-sexy-move-a1", label: "Shortest · Easy", algorithm: "R U R' U'", source: "Curriculum")
        ],
        "ft-reverse-sexy": [
            AlgorithmOption(id: "ft-reverse-sexy-a1", label: "Shortest · Easy", algorithm: "R' F R F'", source: "Curriculum"),
            AlgorithmOption(id: "ft-reverse-sexy-a2", label: "Fast Alt", algorithm: "U R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "ft-reverse-sexy-a3", label: "Balanced", algorithm: "U2 R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "ft-reverse-sexy-a4", label: "Alt 4", algorithm: "U2 R' F R F' U2 R' F R F'", source: "Curriculum")
        ],
        "ft-u2-double-flick": [
            AlgorithmOption(id: "ft-u2-double-flick-a1", label: "Shortest · Easy", algorithm: "R U2 R' U2 R U2 R'", source: "Curriculum")
        ],
        "ft-sledgehammer": [
            AlgorithmOption(id: "ft-sledgehammer-a1", label: "Shortest · Easy", algorithm: "R' F R F'", source: "Curriculum"),
            AlgorithmOption(id: "ft-sledgehammer-a2", label: "Fast Alt", algorithm: "U R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "ft-sledgehammer-a3", label: "Balanced", algorithm: "U2 R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "ft-sledgehammer-a4", label: "Alt 4", algorithm: "U2 R' F R F' U2 R' F R F'", source: "Curriculum")
        ],
        "ft-hedgeslammer": [
            AlgorithmOption(id: "ft-hedgeslammer-a1", label: "Shortest · Easy", algorithm: "F R' F' R", source: "Curriculum"),
            AlgorithmOption(id: "ft-hedgeslammer-a2", label: "Fast Alt", algorithm: "y U' L' U L", source: "Curriculum"),
            AlgorithmOption(id: "ft-hedgeslammer-a3", label: "Balanced", algorithm: "y' U' R' U R", source: "Curriculum"),
            AlgorithmOption(id: "ft-hedgeslammer-a4", label: "Alt 4", algorithm: "r U R' U' M", source: "Curriculum")
        ],
        "ft-d-ring-push": [
            AlgorithmOption(id: "ft-d-ring-push-a1", label: "Shortest · Easy", algorithm: "R2 D R' U2 R D' R' U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "ft-d-ring-push-a2", label: "Fast Alt", algorithm: "U2 R2 D' R U2 R' D R U2 R", source: "Curriculum"),
            AlgorithmOption(id: "ft-d-ring-push-a3", label: "Balanced", algorithm: "R U R' U R U2 R2 U' R U' R' U2 R", source: "Curriculum"),
            AlgorithmOption(id: "ft-d-ring-push-a4", label: "Alt 4", algorithm: "U R U R' U' R U' R' U2 R U' R' U2 R U R'", source: "Curriculum")
        ],
        "ft-m-slice-flicks": [
            AlgorithmOption(id: "ft-m-slice-flicks-a1", label: "Shortest · Easy", algorithm: "M2 U M2 U2 M2 U M2", source: "Curriculum"),
            AlgorithmOption(id: "ft-m-slice-flicks-a2", label: "Fast Alt", algorithm: "M2 U' M2 U2 M2 U' M2", source: "Curriculum")
        ],
        "ft-left-mirror": [
            AlgorithmOption(id: "ft-left-mirror-a1", label: "Shortest · Easy", algorithm: "L' U' L U", source: "Curriculum")
        ],
        "alt-keyhole-edge": [
            AlgorithmOption(id: "alt-keyhole-edge-a1", label: "Shortest · Easy", algorithm: "D' R U' R' D", source: "Curriculum")
        ],
        "alt-keyhole-flipped": [
            AlgorithmOption(id: "alt-keyhole-flipped-a1", label: "Shortest · Easy", algorithm: "D' R' F R F' D", source: "Curriculum")
        ],
        "alt-keyhole-corner": [
            AlgorithmOption(id: "alt-keyhole-corner-a1", label: "Shortest · Easy", algorithm: "D R U R' D'", source: "Curriculum")
        ],
        "alt-8355-working-corner": [
            AlgorithmOption(id: "alt-8355-working-corner-a1", label: "Shortest · Easy", algorithm: "R U R' U' U' R U R'", source: "Curriculum")
        ],
        "alt-3trig-hide-pair": [
            AlgorithmOption(id: "alt-3trig-hide-pair-a1", label: "Shortest · Easy", algorithm: "y F R U2 R' F'", source: "Curriculum"),
            AlgorithmOption(id: "alt-3trig-hide-pair-a2", label: "Fast Alt", algorithm: "R U' R' U2 R U R'", source: "Curriculum"),
            AlgorithmOption(id: "alt-3trig-hide-pair-a3", label: "Balanced", algorithm: "U2 R U R2 F R F'", source: "Curriculum"),
            AlgorithmOption(id: "alt-3trig-hide-pair-a4", label: "Alt 4", algorithm: "U2 R U R' U R U' R'", source: "Curriculum")
        ],
        "alt-3trig-white-up": [
            AlgorithmOption(id: "alt-3trig-white-up-a1", label: "Shortest · Easy", algorithm: "R U2 R' U' R U R'", source: "Curriculum"),
            AlgorithmOption(id: "alt-3trig-white-up-a2", label: "Fast Alt", algorithm: "U' R U' R' U2 R U2 R2 F R F'", source: "Curriculum"),
            AlgorithmOption(id: "alt-3trig-white-up-a3", label: "Balanced", algorithm: "y L F' L' F L' U L U' L' U L", source: "Curriculum")
        ],
        "alt-2gen-no-rotate": [
            AlgorithmOption(id: "alt-2gen-no-rotate-a1", label: "Shortest · Easy", algorithm: "R U' R2 F R F'", source: "Curriculum"),
            AlgorithmOption(id: "alt-2gen-no-rotate-a2", label: "Fast Alt", algorithm: "R U' R' U R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "alt-2gen-no-rotate-a3", label: "Balanced", algorithm: "y L' U' L U2 F U' F'", source: "Curriculum")
        ],
        "alt-lbl-comparison": [
            AlgorithmOption(id: "alt-lbl-comparison-a1", label: "Shortest · Easy", algorithm: "U R U' R' d' L' U L", source: "Curriculum"),
            AlgorithmOption(id: "alt-lbl-comparison-a2", label: "Fast Alt", algorithm: "U R U' R' F R' F' R", source: "Curriculum"),
            AlgorithmOption(id: "alt-lbl-comparison-a3", label: "Balanced", algorithm: "U R U' R' U' F' U F", source: "Curriculum"),
            AlgorithmOption(id: "alt-lbl-comparison-a4", label: "Alt 4", algorithm: "y r U r' U' r' F r F'", source: "Curriculum")
        ],
        "cfop-cross-flip": [
            AlgorithmOption(id: "cfop-cross-flip-a1", label: "Shortest · Easy", algorithm: "F R' D' R F2", source: "Curriculum")
        ],
        "cfop-f2l-basic-right": [
            AlgorithmOption(id: "cfop-f2l-basic-right-a1", label: "Shortest · Easy", algorithm: "R' F R F'", source: "Curriculum"),
            AlgorithmOption(id: "cfop-f2l-basic-right-a2", label: "Fast Alt", algorithm: "U R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "cfop-f2l-basic-right-a3", label: "Balanced", algorithm: "U2 R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "cfop-f2l-basic-right-a4", label: "Alt 4", algorithm: "U2 R' F R F' U2 R' F R F'", source: "Curriculum")
        ],
        "cfop-f2l-back-insert": [
            AlgorithmOption(id: "cfop-f2l-back-insert-a1", label: "Shortest · Easy", algorithm: "U' R' U R", source: "Curriculum")
        ],
        "cfop-f2l-split-pair": [
            AlgorithmOption(id: "cfop-f2l-split-pair-a1", label: "Shortest · Easy", algorithm: "R U2 R U R' U R U2 R2", source: "Curriculum"),
            AlgorithmOption(id: "cfop-f2l-split-pair-a2", label: "Fast Alt", algorithm: "R U R' U2 R U' R' U R U R'", source: "Curriculum"),
            AlgorithmOption(id: "cfop-f2l-split-pair-a3", label: "Balanced", algorithm: "R U' R' U R U2 R' U R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "cfop-f2l-split-pair-a4", label: "Alt 4", algorithm: "R U2 R' U R U' R' U R U R'", source: "Curriculum")
        ],
        "tl-oll-eo-line": [
            AlgorithmOption(id: "tl-oll-eo-line-a1", label: "Shortest · Easy", algorithm: "F R U R' U' F'", source: "Curriculum"),
            AlgorithmOption(id: "tl-oll-eo-line-a2", label: "Fast Alt", algorithm: "U2 f U R U' R' f'", source: "Curriculum"),
            AlgorithmOption(id: "tl-oll-eo-line-a3", label: "Balanced", algorithm: "U2 F' L' U' L U F", source: "Curriculum"),
            AlgorithmOption(id: "tl-oll-eo-line-a4", label: "Alt 4", algorithm: "F R2 D R' U R D' R2 U' F'", source: "Curriculum")
        ],
        "tl-oll-eo-lshape": [
            AlgorithmOption(id: "tl-oll-eo-lshape-a1", label: "Shortest · Easy", algorithm: "f R U R' U' f'", source: "Curriculum"),
            AlgorithmOption(id: "tl-oll-eo-lshape-a2", label: "Fast Alt", algorithm: "U' L d R U' R' F'", source: "Curriculum"),
            AlgorithmOption(id: "tl-oll-eo-lshape-a3", label: "Balanced", algorithm: "U2 F U R U' R' F'", source: "Curriculum"),
            AlgorithmOption(id: "tl-oll-eo-lshape-a4", label: "Alt 4", algorithm: "U2 r U x' R U' R' U x U' r'", source: "Curriculum")
        ],
        "tl-oll-eo-dot": [
            AlgorithmOption(id: "tl-oll-eo-dot-a1", label: "Shortest · Easy", algorithm: "F R U R' U' S R U R' U' f'", source: "Curriculum"),
            AlgorithmOption(id: "tl-oll-eo-dot-a2", label: "Fast Alt", algorithm: "R' U2 r U' r' U2 r U r' U2 R", source: "Curriculum"),
            AlgorithmOption(id: "tl-oll-eo-dot-a3", label: "Balanced", algorithm: "F R U R' U' F' f R U R' U' f'", source: "Curriculum"),
            AlgorithmOption(id: "tl-oll-eo-dot-a4", label: "Alt 4", algorithm: "U r U r' U2 R U2 R' U2 r U' r'", source: "Curriculum")
        ],
        "tl-oll-ocll-sune": [
            AlgorithmOption(id: "tl-oll-ocll-sune-a1", label: "Shortest · Easy", algorithm: "R U R' U R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "tl-oll-ocll-sune-a2", label: "Fast Alt", algorithm: "R U' L' U R' U' L", source: "Curriculum"),
            AlgorithmOption(id: "tl-oll-ocll-sune-a3", label: "Balanced", algorithm: "U' R' U2 R U R' U R", source: "Curriculum"),
            AlgorithmOption(id: "tl-oll-ocll-sune-a4", label: "Alt 4", algorithm: "U2 L U L' U L U2 L'", source: "Curriculum")
        ],
        "tl-oll-ocll-antisune": [
            AlgorithmOption(id: "tl-oll-ocll-antisune-a1", label: "Shortest · Easy", algorithm: "R U2 R' U' R U' R'", source: "Curriculum")
        ],
        "tl-oll-ocll-h": [
            AlgorithmOption(id: "tl-oll-ocll-h-a1", label: "Shortest · Easy", algorithm: "R U R' U R U' R' U R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "tl-oll-ocll-h-a2", label: "Fast Alt", algorithm: "R' U' R U' R' U R U' R' U2 R", source: "Curriculum"),
            AlgorithmOption(id: "tl-oll-ocll-h-a3", label: "Balanced", algorithm: "U R U2 R' U' R U R' U' R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "tl-oll-ocll-h-a4", label: "Alt 4", algorithm: "U F R U R' U' R U R' U' R U R' U' F'", source: "Curriculum")
        ],
        "tl-oll-ocll-pi": [
            AlgorithmOption(id: "tl-oll-ocll-pi-a1", label: "Shortest · Easy", algorithm: "R U2 R2 U' R2 U' R2 U2 R", source: "Curriculum"),
            AlgorithmOption(id: "tl-oll-ocll-pi-a2", label: "Fast Alt", algorithm: "R' U2 R2 U R2 U R2 U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "tl-oll-ocll-pi-a3", label: "Balanced", algorithm: "f R U R' U' f' F R U R' U' F'", source: "Curriculum")
        ],
        "tl-pll-t": [
            AlgorithmOption(id: "tl-pll-t-a1", label: "Shortest · Easy", algorithm: "R U R' U' R' F R2 U' R' U' R U R' F'", source: "Curriculum")
        ],
        "tl-pll-y": [
            AlgorithmOption(id: "tl-pll-y-a1", label: "Shortest · Easy", algorithm: "F R' F R2 U' R' U' R U R' F' R U R' U' F'", source: "Curriculum"),
            AlgorithmOption(id: "tl-pll-y-a2", label: "Fast Alt", algorithm: "F R U' R' U' R U R' F' R U R' U' R' F R F'", source: "Curriculum")
        ],
        "tl-pll-ua": [
            AlgorithmOption(id: "tl-pll-ua-a1", label: "Shortest · Easy", algorithm: "M2 U M U2 M' U M2", source: "Curriculum"),
            AlgorithmOption(id: "tl-pll-ua-a2", label: "Fast Alt", algorithm: "U' R2 U' S' U2 S U' R2", source: "Curriculum"),
            AlgorithmOption(id: "tl-pll-ua-a3", label: "Balanced", algorithm: "U2 M2 U M' U2 M U M2", source: "Curriculum"),
            AlgorithmOption(id: "tl-pll-ua-a4", label: "Alt 4", algorithm: "R U' R U R U R U' R' U' R2", source: "Curriculum"),
            AlgorithmOption(id: "tl-pll-ua-a5", label: "Alt 5", algorithm: "U2 R2 U' R' U' R U R U R U' R", source: "Curriculum"),
            AlgorithmOption(id: "tl-pll-ua-a6", label: "Alt 6", algorithm: "U2 R U R' U R' U' R2 U' R' U R' U R", source: "Curriculum")
        ],
        "tl-pll-ub": [
            AlgorithmOption(id: "tl-pll-ub-a1", label: "Shortest · Easy", algorithm: "R2 U R U R' U' R' U' R' U R'", source: "Curriculum")
        ],
        "tl-pll-h": [
            AlgorithmOption(id: "tl-pll-h-a1", label: "Shortest · Easy", algorithm: "M2 U M2 U2 M2 U M2", source: "Curriculum"),
            AlgorithmOption(id: "tl-pll-h-a2", label: "Fast Alt", algorithm: "M2 U' M2 U2 M2 U' M2", source: "Curriculum")
        ],
        "tl-pll-z": [
            AlgorithmOption(id: "tl-pll-z-a1", label: "Shortest · Easy", algorithm: "M' U M2 U M2 U M' U2 M2", source: "Curriculum")
        ],
        "f2l-01": [
            AlgorithmOption(id: "f2l-01-a1", label: "Shortest · Easy", algorithm: "R' F R F'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-01-a2", label: "Fast Alt", algorithm: "U R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-01-a3", label: "Balanced", algorithm: "U2 R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-01-a4", label: "Alt 4", algorithm: "U2 R' F R F' U2 R' F R F'", source: "Curriculum")
        ],
        "f2l-02": [
            AlgorithmOption(id: "f2l-02-a1", label: "Shortest · Easy", algorithm: "F R' F' R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-02-a2", label: "Fast Alt", algorithm: "y U' L' U L", source: "Curriculum"),
            AlgorithmOption(id: "f2l-02-a3", label: "Balanced", algorithm: "y' U' R' U R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-02-a4", label: "Alt 4", algorithm: "r U R' U' M", source: "Curriculum")
        ],
        "f2l-03": [
            AlgorithmOption(id: "f2l-03-a1", label: "Shortest · Easy", algorithm: "F' U' F", source: "Curriculum"),
            AlgorithmOption(id: "f2l-03-a2", label: "Fast Alt", algorithm: "y L' U' L", source: "Curriculum"),
            AlgorithmOption(id: "f2l-03-a3", label: "Balanced", algorithm: "y' R' U' R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-03-a4", label: "Alt 4", algorithm: "U M R U' R' U M'", source: "Curriculum")
        ],
        "f2l-04": [
            AlgorithmOption(id: "f2l-04-a1", label: "Shortest · Easy", algorithm: "R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-04-a2", label: "Fast Alt", algorithm: "U2 L R U' R' U L'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-04-a3", label: "Balanced", algorithm: "R U' R2 F R F' R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-04-a4", label: "Alt 4", algorithm: "R' D' r U r' D R2 U R'", source: "Curriculum")
        ],
        "f2l-05": [
            AlgorithmOption(id: "f2l-05-a1", label: "Shortest · Easy", algorithm: "F2 L' U' L U F2", source: "Curriculum"),
            AlgorithmOption(id: "f2l-05-a2", label: "Fast Alt", algorithm: "U' R U R' U' R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-05-a3", label: "Balanced", algorithm: "U' R U R' U2 R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-05-a4", label: "Alt 4", algorithm: "U' R U R' U R' F R F'", source: "Curriculum")
        ],
        "f2l-06": [
            AlgorithmOption(id: "f2l-06-a1", label: "Shortest · Easy", algorithm: "d R' U' R U R' U2 R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-06-a2", label: "Fast Alt", algorithm: "d R' U' R U2 R' U R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-06-a3", label: "Balanced", algorithm: "U' r U' R' U R U r'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-06-a4", label: "Alt 4", algorithm: "y U L' U' L U2 L' U L", source: "Curriculum")
        ],
        "f2l-07": [
            AlgorithmOption(id: "f2l-07-a1", label: "Shortest · Easy", algorithm: "M' U' M U2 r U' r'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-07-a2", label: "Fast Alt", algorithm: "U' R U2 R' U' R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-07-a3", label: "Balanced", algorithm: "U' R U2 R' U2 R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-07-a4", label: "Alt 4", algorithm: "U' R U2 R' U R' F R F'", source: "Curriculum")
        ],
        "f2l-08": [
            AlgorithmOption(id: "f2l-08-a1", label: "Shortest · Easy", algorithm: "r' U2 R2 U R2 U r", source: "Curriculum"),
            AlgorithmOption(id: "f2l-08-a2", label: "Fast Alt", algorithm: "d R' U2 R U R' U2 R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-08-a3", label: "Balanced", algorithm: "d R' U2 R U2 R' U R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-08-a4", label: "Alt 4", algorithm: "y U L' U2 L U2 L' U L", source: "Curriculum")
        ],
        "f2l-09": [
            AlgorithmOption(id: "f2l-09-a1", label: "Shortest · Easy", algorithm: "U' R U' R' d R' U' R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-09-a2", label: "Fast Alt", algorithm: "U' R U' R' U F' U' F", source: "Curriculum"),
            AlgorithmOption(id: "f2l-09-a3", label: "Balanced", algorithm: "y' U R' U' R U' R' U' R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-09-a4", label: "Alt 4", algorithm: "F R U R' U' F' R U' R'", source: "Curriculum")
        ],
        "f2l-10": [
            AlgorithmOption(id: "f2l-10-a1", label: "Shortest · Easy", algorithm: "d R' U R d' R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-10-a2", label: "Fast Alt", algorithm: "U y' R' U R U' y R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-10-a3", label: "Balanced", algorithm: "U' R U R' U R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-10-a4", label: "Alt 4", algorithm: "U2 R U' R' U' R U R'", source: "Curriculum")
        ],
        "f2l-11": [
            AlgorithmOption(id: "f2l-11-a1", label: "Shortest · Easy", algorithm: "y' R U2 R2 U' R2 U' R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-11-a2", label: "Fast Alt", algorithm: "U' R U2 R' d R' U' R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-11-a3", label: "Balanced", algorithm: "U' R U2 R' U F' U' F", source: "Curriculum"),
            AlgorithmOption(id: "f2l-11-a4", label: "Alt 4", algorithm: "R U' R' U R U' R2 F R F' R U' R'", source: "Curriculum")
        ],
        "f2l-12": [
            AlgorithmOption(id: "f2l-12-a1", label: "Shortest · Easy", algorithm: "R' U2 R2 U R2 U R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-12-a2", label: "Fast Alt", algorithm: "U F' U2 F U' R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-12-a3", label: "Balanced", algorithm: "R U' R' U R U' R' U2 R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-12-a4", label: "Alt 4", algorithm: "U R U' R' U' R U R' U' R U R'", source: "Curriculum")
        ],
        "f2l-13": [
            AlgorithmOption(id: "f2l-13-a1", label: "Shortest · Easy", algorithm: "d R' U R U' R' U' R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-13-a2", label: "Fast Alt", algorithm: "y' U R' U R U' R' U' R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-13-a3", label: "Balanced", algorithm: "M' U' R U R' U' R U2 r'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-13-a4", label: "Alt 4", algorithm: "U R U' R' U R U' R' U' F' U F", source: "Curriculum")
        ],
        "f2l-14": [
            AlgorithmOption(id: "f2l-14-a1", label: "Shortest · Easy", algorithm: "U' R U' R' U R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-14-a2", label: "Fast Alt", algorithm: "R U' R' U R U2 R' U2 R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-14-a3", label: "Balanced", algorithm: "y L' U2 L U2 F U2 F' U F U' F'", source: "Curriculum")
        ],
        "f2l-15": [
            AlgorithmOption(id: "f2l-15-a1", label: "Shortest · Easy", algorithm: "R U R' U2 R U' R' U R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-15-a2", label: "Fast Alt", algorithm: "R U2 R' U R U R' U R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-15-a3", label: "Balanced", algorithm: "R' D' R U' R' D R U R U' R'", source: "Curriculum")
        ],
        "f2l-16": [
            AlgorithmOption(id: "f2l-16-a1", label: "Shortest · Easy", algorithm: "R U' R' U2 F' U' F", source: "Curriculum"),
            AlgorithmOption(id: "f2l-16-a2", label: "Fast Alt", algorithm: "R U' R' U2 y L' U' L", source: "Curriculum"),
            AlgorithmOption(id: "f2l-16-a3", label: "Balanced", algorithm: "R U' R' U d R' U' R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-16-a4", label: "Alt 4", algorithm: "R2 B' R' B R' U2 R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-16-a5", label: "Alt 5", algorithm: "U F R U R' U' F' U R U' R'", source: "Curriculum")
        ],
        "f2l-17": [
            AlgorithmOption(id: "f2l-17-a1", label: "Shortest · Easy", algorithm: "R U2 R' U' R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-17-a2", label: "Fast Alt", algorithm: "U' R U' R' U2 R U2 R2 F R F'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-17-a3", label: "Balanced", algorithm: "y L F' L' F L' U L U' L' U L", source: "Curriculum")
        ],
        "f2l-18": [
            AlgorithmOption(id: "f2l-18-a1", label: "Shortest · Easy", algorithm: "y L' U2 L U L' U' L", source: "Curriculum"),
            AlgorithmOption(id: "f2l-18-a2", label: "Fast Alt", algorithm: "y' R' U2 R U R' U' R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-18-a3", label: "Balanced", algorithm: "R' F R F' R U' R' U R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-18-a4", label: "Alt 4", algorithm: "R U R' U' R U R' U' F R' F' R", source: "Curriculum")
        ],
        "f2l-19": [
            AlgorithmOption(id: "f2l-19-a1", label: "Shortest · Easy", algorithm: "U R U2 R2 F R F'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-19-a2", label: "Fast Alt", algorithm: "y U F U2 F2 L F L'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-19-a3", label: "Balanced", algorithm: "U R U2 R' U R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-19-a4", label: "Alt 4", algorithm: "R U' R' U R U' R' U R U R'", source: "Curriculum")
        ],
        "f2l-20": [
            AlgorithmOption(id: "f2l-20-a1", label: "Shortest · Easy", algorithm: "y U' L' U2 L U' L' U L", source: "Curriculum"),
            AlgorithmOption(id: "f2l-20-a2", label: "Fast Alt", algorithm: "y' U' R' U2 R U' R' U R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-20-a3", label: "Balanced", algorithm: "y L' U L U' L' U L U' L' U' L", source: "Curriculum"),
            AlgorithmOption(id: "f2l-20-a4", label: "Alt 4", algorithm: "y' R' U R U' R' U R U' R' U' R", source: "Curriculum")
        ],
        "f2l-21": [
            AlgorithmOption(id: "f2l-21-a1", label: "Shortest · Easy", algorithm: "y F R U2 R' F'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-21-a2", label: "Fast Alt", algorithm: "R U' R' U2 R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-21-a3", label: "Balanced", algorithm: "U2 R U R2 F R F'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-21-a4", label: "Alt 4", algorithm: "U2 R U R' U R U' R'", source: "Curriculum")
        ],
        "f2l-22": [
            AlgorithmOption(id: "f2l-22-a1", label: "Shortest · Easy", algorithm: "F' L' U2 L F", source: "Curriculum"),
            AlgorithmOption(id: "f2l-22-a2", label: "Fast Alt", algorithm: "r U' r' U2 r U r'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-22-a3", label: "Balanced", algorithm: "y L' U L U2 L' U' L", source: "Curriculum"),
            AlgorithmOption(id: "f2l-22-a4", label: "Alt 4", algorithm: "y' R' U R U2 R' U' R", source: "Curriculum")
        ],
        "f2l-23": [
            AlgorithmOption(id: "f2l-23-a1", label: "Shortest · Easy", algorithm: "U2 R2 U2 R' U' R U' R2", source: "Curriculum"),
            AlgorithmOption(id: "f2l-23-a2", label: "Fast Alt", algorithm: "R U R' U2 R U R' U' R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-23-a3", label: "Balanced", algorithm: "U R U' R' U' R U' R2 F R F'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-23-a4", label: "Alt 4", algorithm: "U R U' R' U' R U' R' U R U' R'", source: "Curriculum")
        ],
        "f2l-24": [
            AlgorithmOption(id: "f2l-24-a1", label: "Shortest · Easy", algorithm: "U F' r' F r F R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-24-a2", label: "Fast Alt", algorithm: "R U' R2 F' U' F U R2 U' R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-24-a3", label: "Balanced", algorithm: "R U R' d R' U R U' R' U R", source: "Curriculum")
        ],
        "f2l-25": [
            AlgorithmOption(id: "f2l-25-a1", label: "Shortest · Easy", algorithm: "R' F' R U R U' R' F", source: "Curriculum"),
            AlgorithmOption(id: "f2l-25-a2", label: "Fast Alt", algorithm: "U' R' F R F' R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-25-a3", label: "Balanced", algorithm: "y U' L' U L y' U R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-25-a4", label: "Alt 4", algorithm: "R' U' R' U' R' U R U R", source: "Curriculum")
        ],
        "f2l-26": [
            AlgorithmOption(id: "f2l-26-a1", label: "Shortest · Easy", algorithm: "U R U' R' d' L' U L", source: "Curriculum"),
            AlgorithmOption(id: "f2l-26-a2", label: "Fast Alt", algorithm: "U R U' R' F R' F' R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-26-a3", label: "Balanced", algorithm: "U R U' R' U' F' U F", source: "Curriculum"),
            AlgorithmOption(id: "f2l-26-a4", label: "Alt 4", algorithm: "y r U r' U' r' F r F'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-26-a5", label: "Alt 5", algorithm: "y' R U R U R U' R' U' R'", source: "Curriculum")
        ],
        "f2l-27": [
            AlgorithmOption(id: "f2l-27-a1", label: "Shortest · Easy", algorithm: "R U' R2 F R F'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-27-a2", label: "Fast Alt", algorithm: "R U' R' U R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-27-a3", label: "Balanced", algorithm: "y L' U' L U2 F U' F'", source: "Curriculum")
        ],
        "f2l-28": [
            AlgorithmOption(id: "f2l-28-a1", label: "Shortest · Easy", algorithm: "R U R' U2 F' U F", source: "Curriculum"),
            AlgorithmOption(id: "f2l-28-a2", label: "Fast Alt", algorithm: "y L' U L U' L' U L", source: "Curriculum"),
            AlgorithmOption(id: "f2l-28-a3", label: "Balanced", algorithm: "y' R' U R U' R' U R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-28-a4", label: "Alt 4", algorithm: "R U R' U' F R' F' R", source: "Curriculum")
        ],
        "f2l-29": [
            AlgorithmOption(id: "f2l-29-a1", label: "Shortest · Easy", algorithm: "y L' U' L U L' U' L", source: "Curriculum"),
            AlgorithmOption(id: "f2l-29-a2", label: "Fast Alt", algorithm: "y' R' U' R U R' U' R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-29-a3", label: "Balanced", algorithm: "R' F R F' R' F R F'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-29-a4", label: "Alt 4", algorithm: "M' U R U' r' U R U' R'", source: "Curriculum")
        ],
        "f2l-30": [
            AlgorithmOption(id: "f2l-30-a1", label: "Shortest · Easy", algorithm: "R U R' U' R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-30-a2", label: "Fast Alt", algorithm: "F R' F' R F R' F' R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-30-a3", label: "Balanced", algorithm: "y U' L' U' L U2 F U2 F' U F U' F'", source: "Curriculum")
        ],
        "f2l-31": [
            AlgorithmOption(id: "f2l-31-a1", label: "Shortest · Easy", algorithm: "R U' R' y L' U2 L", source: "Curriculum"),
            AlgorithmOption(id: "f2l-31-a2", label: "Fast Alt", algorithm: "l F' R U' R' U l'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-31-a3", label: "Balanced", algorithm: "R U' R' d R' U R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-31-a4", label: "Alt 4", algorithm: "U' R' F R F' R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-31-a5", label: "Alt 5", algorithm: "U' R' F R F' U' R' F R F'", source: "Curriculum")
        ],
        "f2l-32": [
            AlgorithmOption(id: "f2l-32-a1", label: "Shortest · Easy", algorithm: "R2 U R2 U R2 U2 R2", source: "Curriculum"),
            AlgorithmOption(id: "f2l-32-a2", label: "Fast Alt", algorithm: "R U R' U' 2 R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-32-a3", label: "Balanced", algorithm: "R U R' U' R U R' U' R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-32-a4", label: "Alt 4", algorithm: "y L' U' L U L' U' L U L' U' L", source: "Curriculum"),
            AlgorithmOption(id: "f2l-32-a5", label: "Alt 5", algorithm: "U R U' R' U R U' R' U R U' R'", source: "Curriculum")
        ],
        "f2l-33": [
            AlgorithmOption(id: "f2l-33-a1", label: "Shortest · Easy", algorithm: "y R' D R U' R' D' R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-33-a2", label: "Fast Alt", algorithm: "U' R U' R' U' R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-33-a3", label: "Balanced", algorithm: "U' R U' R' U2 R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-33-a4", label: "Alt 4", algorithm: "U' R U' R' U R' F R F'", source: "Curriculum")
        ],
        "f2l-34": [
            AlgorithmOption(id: "f2l-34-a1", label: "Shortest · Easy", algorithm: "U F' U F U2 F' U F", source: "Curriculum"),
            AlgorithmOption(id: "f2l-34-a2", label: "Fast Alt", algorithm: "U R U R' U2 R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-34-a3", label: "Balanced", algorithm: "U' R U2 R' U R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-34-a4", label: "Alt 4", algorithm: "y U L' U L U2 L' U L", source: "Curriculum"),
            AlgorithmOption(id: "f2l-34-a5", label: "Alt 5", algorithm: "y' U R' U R U2 R' U R", source: "Curriculum")
        ],
        "f2l-35": [
            AlgorithmOption(id: "f2l-35-a1", label: "Shortest · Easy", algorithm: "U' l U' R U l' U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-35-a2", label: "Fast Alt", algorithm: "U' R U R' U F' U' F", source: "Curriculum"),
            AlgorithmOption(id: "f2l-35-a3", label: "Balanced", algorithm: "U2 R U R' F R' F' R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-35-a4", label: "Alt 4", algorithm: "U M' U R U' r' R U' R'", source: "Curriculum")
        ],
        "f2l-36": [
            AlgorithmOption(id: "f2l-36-a1", label: "Shortest · Easy", algorithm: "U F' U' F U' R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-36-a2", label: "Fast Alt", algorithm: "y U L' U' L y' U' R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-36-a3", label: "Balanced", algorithm: "U2 R' F R F' U2 R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-36-a4", label: "Alt 4", algorithm: "R2 u R U R' U' u' R' U R'", source: "Curriculum")
        ],
        "f2l-37": [
            AlgorithmOption(id: "f2l-37-a1", label: "Shortest · Easy", algorithm: "R2 U2 F R2 F' U2 R' U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-37-a2", label: "Fast Alt", algorithm: "R U R' U2 R U2 R' U F' U' F", source: "Curriculum"),
            AlgorithmOption(id: "f2l-37-a3", label: "Balanced", algorithm: "R U' R' d R' U2 R U2 R' U R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-37-a4", label: "Alt 4", algorithm: "R' F R F' R U' R' U R U' R' U2 R U' R'", source: "Curriculum")
        ],
        "f2l-38": [
            AlgorithmOption(id: "f2l-38-a1", label: "Shortest · Easy", algorithm: "R2 U2 F R2 F' U2 R' U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-38-a2", label: "Fast Alt", algorithm: "R U R' U2 R U2 R' U F' U' F", source: "Curriculum"),
            AlgorithmOption(id: "f2l-38-a3", label: "Balanced", algorithm: "R U' R' d R' U2 R U2 R' U R", source: "Curriculum"),
            AlgorithmOption(id: "f2l-38-a4", label: "Alt 4", algorithm: "R' F R F' R U' R' U R U' R' U2 R U' R'", source: "Curriculum")
        ],
        "f2l-39": [
            AlgorithmOption(id: "f2l-39-a1", label: "Shortest · Easy", algorithm: "R2 U2 R' U' R U' R' U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-39-a2", label: "Fast Alt", algorithm: "F R' F' R2 U2 R' U' R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-39-a3", label: "Balanced", algorithm: "R U R' U' R U2 R' U' R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-39-a4", label: "Alt 4", algorithm: "R U' R' U' R U R' U2 R U' R'", source: "Curriculum")
        ],
        "f2l-40": [
            AlgorithmOption(id: "f2l-40-a1", label: "Shortest · Easy", algorithm: "R U2 R U R' U R U2 R2", source: "Curriculum"),
            AlgorithmOption(id: "f2l-40-a2", label: "Fast Alt", algorithm: "R U R' U2 R U' R' U R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-40-a3", label: "Balanced", algorithm: "R U' R' U R U2 R' U R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-40-a4", label: "Alt 4", algorithm: "R U2 R' U R U' R' U R U R'", source: "Curriculum")
        ],
        "f2l-41": [
            AlgorithmOption(id: "f2l-41-a1", label: "Shortest · Easy", algorithm: "F' L' U2 L F R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-41-a2", label: "Fast Alt", algorithm: "R F U R U' R' F' U' R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-41-a3", label: "Balanced", algorithm: "r U' r' U2 r U r' R U R'", source: "Curriculum"),
            AlgorithmOption(id: "f2l-41-a4", label: "Alt 4", algorithm: "R U' R' F R U R' U' F' R U' R'", source: "Curriculum")
        ],
        "f2l-41b": [
            AlgorithmOption(id: "f2l-41b-a1", label: "Shortest · Easy", algorithm: "R U' R' r U' r' U2 r U r'", source: "Curriculum")
        ],
        "oll-01": [
            AlgorithmOption(id: "oll-01-a1", label: "Shortest · Easy", algorithm: "R U B' R B R2 U' R' F R F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-01-a2", label: "Fast Alt", algorithm: "R U2 R2 F R F' U2 R' F R F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-01-a3", label: "Balanced", algorithm: "U R U' R2 D' r U' r' D R2 U R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-01-a4", label: "Alt 4", algorithm: "r U R' U R' r2 U' R' U R' r2 U2 r'", source: "Curriculum")
        ],
        "oll-02": [
            AlgorithmOption(id: "oll-02-a1", label: "Shortest · Easy", algorithm: "F R U R' U' S R U R' U' f'", source: "Curriculum"),
            AlgorithmOption(id: "oll-02-a2", label: "Fast Alt", algorithm: "R' U2 r U' r' U2 r U r' U2 R", source: "Curriculum"),
            AlgorithmOption(id: "oll-02-a3", label: "Balanced", algorithm: "F R U R' U' F' f R U R' U' f'", source: "Curriculum"),
            AlgorithmOption(id: "oll-02-a4", label: "Alt 4", algorithm: "U r U r' U2 R U2 R' U2 r U' r'", source: "Curriculum")
        ],
        "oll-03": [
            AlgorithmOption(id: "oll-03-a1", label: "Shortest · Easy", algorithm: "r' R2 U R' U r U2 r' U M'", source: "Curriculum"),
            AlgorithmOption(id: "oll-03-a2", label: "Fast Alt", algorithm: "r' R U R' F2 R U L' U L M'", source: "Curriculum"),
            AlgorithmOption(id: "oll-03-a3", label: "Balanced", algorithm: "U f R U R' U' f' U' F R U R' U' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-03-a4", label: "Alt 4", algorithm: "U F U R U' R' F' U F R U R' U' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-03-a5", label: "Alt 5", algorithm: "U' f R U R' U' f' U' F R U R' U' F'", source: "Curriculum")
        ],
        "oll-04": [
            AlgorithmOption(id: "oll-04-a1", label: "Shortest · Easy", algorithm: "M U' r U2 r' U' R U' R2 r", source: "Curriculum"),
            AlgorithmOption(id: "oll-04-a2", label: "Fast Alt", algorithm: "f R U R' U' f' U F R U R' U' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-04-a3", label: "Balanced", algorithm: "U' f R U R' d' l' F R U R' U' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-04-a4", label: "Alt 4", algorithm: "U F U R U' R' F' U' F R U R' U' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-04-a5", label: "Alt 5", algorithm: "U' f R U R' U' f' U F R U R' U' F'", source: "Curriculum")
        ],
        "oll-05": [
            AlgorithmOption(id: "oll-05-a1", label: "Shortest · Easy", algorithm: "r' U2 R U R' U r", source: "Curriculum"),
            AlgorithmOption(id: "oll-05-a2", label: "Fast Alt", algorithm: "U2 l' U2 L U L' U l", source: "Curriculum"),
            AlgorithmOption(id: "oll-05-a3", label: "Balanced", algorithm: "U2 R' F2 r U r' F R", source: "Curriculum"),
            AlgorithmOption(id: "oll-05-a4", label: "Alt 4", algorithm: "F R U R' U' F' U' F R U R' U' F'", source: "Curriculum")
        ],
        "oll-06": [
            AlgorithmOption(id: "oll-06-a1", label: "Shortest · Easy", algorithm: "r U2 R' U' R U' r'", source: "Curriculum"),
            AlgorithmOption(id: "oll-06-a2", label: "Fast Alt", algorithm: "U' x' D R2 U' R' U R' D' x", source: "Curriculum"),
            AlgorithmOption(id: "oll-06-a3", label: "Balanced", algorithm: "U2 l U2 L' U' L U' l'", source: "Curriculum"),
            AlgorithmOption(id: "oll-06-a4", label: "Alt 4", algorithm: "U2 r U2 R' U' R U' r'", source: "Curriculum"),
            AlgorithmOption(id: "oll-06-a5", label: "Alt 5", algorithm: "U2 R U R2 F R F2 U F", source: "Curriculum")
        ],
        "oll-07": [
            AlgorithmOption(id: "oll-07-a1", label: "Shortest · Easy", algorithm: "r U R' U R U2 r'", source: "Curriculum"),
            AlgorithmOption(id: "oll-07-a2", label: "Fast Alt", algorithm: "F R' F' R U2 R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-07-a3", label: "Balanced", algorithm: "L' U2 L U2 L F' L' F", source: "Curriculum"),
            AlgorithmOption(id: "oll-07-a4", label: "Alt 4", algorithm: "U2 l U L' U L U2 l'", source: "Curriculum")
        ],
        "oll-08": [
            AlgorithmOption(id: "oll-08-a1", label: "Shortest · Easy", algorithm: "l' U' L U' L' U2 l", source: "Curriculum"),
            AlgorithmOption(id: "oll-08-a2", label: "Fast Alt", algorithm: "F' L F L' U2 L' U2 L", source: "Curriculum"),
            AlgorithmOption(id: "oll-08-a3", label: "Balanced", algorithm: "R U2 R' U2 R' F R F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-08-a4", label: "Alt 4", algorithm: "U2 r' U' R U' R' U2 r", source: "Curriculum")
        ],
        "oll-09": [
            AlgorithmOption(id: "oll-09-a1", label: "Shortest · Easy", algorithm: "r' R2 U2 R' U' R U' R' U' M'", source: "Curriculum"),
            AlgorithmOption(id: "oll-09-a2", label: "Fast Alt", algorithm: "U R U R' U' R' F R2 U R' U' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-09-a3", label: "Balanced", algorithm: "U' L' U' L U' L F' L' F L' U2 L", source: "Curriculum"),
            AlgorithmOption(id: "oll-09-a4", label: "Alt 4", algorithm: "U' R U R' U' R' F R2 U R' U' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-09-a5", label: "Alt 5", algorithm: "U2 R' U' R U' R' U R' F R F' U R", source: "Curriculum")
        ],
        "oll-10": [
            AlgorithmOption(id: "oll-10-a1", label: "Shortest · Easy", algorithm: "F U F' R' F R U' R' F' R", source: "Curriculum"),
            AlgorithmOption(id: "oll-10-a2", label: "Fast Alt", algorithm: "R U R' y R' F R U' R' F' R", source: "Curriculum"),
            AlgorithmOption(id: "oll-10-a3", label: "Balanced", algorithm: "R U R' y' r' U r U' r' U' r", source: "Curriculum"),
            AlgorithmOption(id: "oll-10-a4", label: "Alt 4", algorithm: "R U R' U R' F R F' R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-10-a5", label: "Alt 5", algorithm: "U2 L' U' L U L F' L2 U' L U F", source: "Curriculum")
        ],
        "oll-11": [
            AlgorithmOption(id: "oll-11-a1", label: "Shortest · Easy", algorithm: "M R U R' U R U2 R' U M'", source: "Curriculum"),
            AlgorithmOption(id: "oll-11-a2", label: "Fast Alt", algorithm: "r' R2 U R' U R U2 R' U M'", source: "Curriculum"),
            AlgorithmOption(id: "oll-11-a3", label: "Balanced", algorithm: "U' r' R2 U R' U R U2 R' U M'", source: "Curriculum"),
            AlgorithmOption(id: "oll-11-a4", label: "Alt 4", algorithm: "U2 r U R' U R' F R F' R U2 r'", source: "Curriculum"),
            AlgorithmOption(id: "oll-11-a5", label: "Alt 5", algorithm: "U F' L' U' L U F U F R U R' U' F'", source: "Curriculum")
        ],
        "oll-12": [
            AlgorithmOption(id: "oll-12-a1", label: "Shortest · Easy", algorithm: "U' M' R' U' R U' R' U2 R U' M", source: "Curriculum"),
            AlgorithmOption(id: "oll-12-a2", label: "Fast Alt", algorithm: "U M U2 R' U' R U' R' U2 R U M'", source: "Curriculum"),
            AlgorithmOption(id: "oll-12-a3", label: "Balanced", algorithm: "U' r R2 U' R U' R' U2 R U' R r'", source: "Curriculum"),
            AlgorithmOption(id: "oll-12-a4", label: "Alt 4", algorithm: "U' r R2 U' R U' R' U2 R U' r' R", source: "Curriculum"),
            AlgorithmOption(id: "oll-12-a5", label: "Alt 5", algorithm: "F R U R' U' F' U F R U R' U' F'", source: "Curriculum")
        ],
        "oll-13": [
            AlgorithmOption(id: "oll-13-a1", label: "Shortest · Easy", algorithm: "F U R U2 R' U' R U R' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-13-a2", label: "Fast Alt", algorithm: "r U' r' U' r U r' F' U F", source: "Curriculum"),
            AlgorithmOption(id: "oll-13-a3", label: "Balanced", algorithm: "r U' r' U' r U r' y' R' U R", source: "Curriculum"),
            AlgorithmOption(id: "oll-13-a4", label: "Alt 4", algorithm: "F U R U' R2 F' R U R U' R'", source: "Curriculum")
        ],
        "oll-14": [
            AlgorithmOption(id: "oll-14-a1", label: "Shortest · Easy", algorithm: "l' U l U l' U' l y' R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-14-a2", label: "Fast Alt", algorithm: "R' F R U R' F' R F U' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-14-a3", label: "Balanced", algorithm: "R' F R U R' F' R y' R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-14-a4", label: "Alt 4", algorithm: "r' U r U r' U' r y R U' R'", source: "Curriculum")
        ],
        "oll-15": [
            AlgorithmOption(id: "oll-15-a1", label: "Shortest · Easy", algorithm: "r' U' M' U' R U r' U r", source: "Curriculum"),
            AlgorithmOption(id: "oll-15-a2", label: "Fast Alt", algorithm: "r' U' r R' U' R U r' U r", source: "Curriculum"),
            AlgorithmOption(id: "oll-15-a3", label: "Balanced", algorithm: "U2 l' U' l L' U' L U l' U l", source: "Curriculum"),
            AlgorithmOption(id: "oll-15-a4", label: "Alt 4", algorithm: "U2 R' F' R L' U' L U R' F R", source: "Curriculum")
        ],
        "oll-16": [
            AlgorithmOption(id: "oll-16-a1", label: "Shortest · Easy", algorithm: "r U M U R' U' r U' r'", source: "Curriculum"),
            AlgorithmOption(id: "oll-16-a2", label: "Fast Alt", algorithm: "r U r' R U R' U' r U' r'", source: "Curriculum"),
            AlgorithmOption(id: "oll-16-a3", label: "Balanced", algorithm: "U2 l U l' L U L' U' l U' l'", source: "Curriculum"),
            AlgorithmOption(id: "oll-16-a4", label: "Alt 4", algorithm: "U2 r U r' R U R' U' r U' r'", source: "Curriculum"),
            AlgorithmOption(id: "oll-16-a5", label: "Alt 5", algorithm: "U2 R' F R U R' U' F' R U' R' U2 R", source: "Curriculum")
        ],
        "oll-17": [
            AlgorithmOption(id: "oll-17-a1", label: "Shortest · Easy", algorithm: "R' F R U' M' U2 r' U' F' U R", source: "Curriculum"),
            AlgorithmOption(id: "oll-17-a2", label: "Fast Alt", algorithm: "U2 F R' F' R2 r' U R U' R' U' M'", source: "Curriculum"),
            AlgorithmOption(id: "oll-17-a3", label: "Balanced", algorithm: "R U R' U R' F R F' U2 R' F R F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-17-a4", label: "Alt 4", algorithm: "f R U R' U' f' U' R U R' U' R' F R F'", source: "Curriculum")
        ],
        "oll-18": [
            AlgorithmOption(id: "oll-18-a1", label: "Shortest · Easy", algorithm: "R U2 R2 F R F' U2 M' U R U' r'", source: "Curriculum"),
            AlgorithmOption(id: "oll-18-a2", label: "Fast Alt", algorithm: "U2 F R U R' d R' U2 R' F R F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-18-a3", label: "Balanced", algorithm: "U2 F R U R' U y' R' U2 R' F R F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-18-a4", label: "Alt 4", algorithm: "r U R' U R U2 r2 U' R U' R' U2 r", source: "Curriculum"),
            AlgorithmOption(id: "oll-18-a5", label: "Alt 5", algorithm: "U R U2 R2 F R F' U2 M' U R U' r'", source: "Curriculum")
        ],
        "oll-19": [
            AlgorithmOption(id: "oll-19-a1", label: "Shortest · Easy", algorithm: "M U R U R' U' M' R' F R F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-19-a2", label: "Fast Alt", algorithm: "R' U2 F R U R' U' F2 U2 F R", source: "Curriculum"),
            AlgorithmOption(id: "oll-19-a3", label: "Balanced", algorithm: "r' R U R U R' U' r R2 F R F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-19-a4", label: "Alt 4", algorithm: "r' U2 R U R' U r2 U2 R' U' R U' r'", source: "Curriculum")
        ],
        "oll-20": [
            AlgorithmOption(id: "oll-20-a1", label: "Shortest · Easy", algorithm: "M U R U R' U' M2 U R U' r'", source: "Curriculum"),
            AlgorithmOption(id: "oll-20-a2", label: "Fast Alt", algorithm: "M' U2 M U2 M' U M U2 M' U2 M", source: "Curriculum"),
            AlgorithmOption(id: "oll-20-a3", label: "Balanced", algorithm: "r U R' U' M2 U R U' R' U' M'", source: "Curriculum"),
            AlgorithmOption(id: "oll-20-a4", label: "Alt 4", algorithm: "r' R U R U R' U' r R' M' U R U' r'", source: "Curriculum"),
            AlgorithmOption(id: "oll-20-a5", label: "Alt 5", algorithm: "M' U M' U M' U M' U' M' U M' U M' U M'", source: "Curriculum")
        ],
        "oll-21": [
            AlgorithmOption(id: "oll-21-a1", label: "Shortest · Easy", algorithm: "R U R' U R U' R' U R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-21-a2", label: "Fast Alt", algorithm: "R' U' R U' R' U R U' R' U2 R", source: "Curriculum"),
            AlgorithmOption(id: "oll-21-a3", label: "Balanced", algorithm: "U R U2 R' U' R U R' U' R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-21-a4", label: "Alt 4", algorithm: "U F R U R' U' R U R' U' R U R' U' F'", source: "Curriculum")
        ],
        "oll-22": [
            AlgorithmOption(id: "oll-22-a1", label: "Shortest · Easy", algorithm: "R U2 R2 U' R2 U' R2 U2 R", source: "Curriculum"),
            AlgorithmOption(id: "oll-22-a2", label: "Fast Alt", algorithm: "R' U2 R2 U R2 U R2 U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-22-a3", label: "Balanced", algorithm: "f R U R' U' f' F R U R' U' F'", source: "Curriculum")
        ],
        "oll-23": [
            AlgorithmOption(id: "oll-23-a1", label: "Shortest · Easy", algorithm: "R2 D' R U2 R' D R U2 R", source: "Curriculum"),
            AlgorithmOption(id: "oll-23-a2", label: "Fast Alt", algorithm: "U2 L2 D' L U2 L' D L U2 L", source: "Curriculum"),
            AlgorithmOption(id: "oll-23-a3", label: "Balanced", algorithm: "L U' R U' L' U R' U2 L U' L'", source: "Curriculum"),
            AlgorithmOption(id: "oll-23-a4", label: "Alt 4", algorithm: "U2 x R' U R D' R' U2 R D R' U R x'", source: "Curriculum")
        ],
        "oll-24": [
            AlgorithmOption(id: "oll-24-a1", label: "Shortest · Easy", algorithm: "L F R' F' L' F R F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-24-a2", label: "Fast Alt", algorithm: "r U R' U' r' F R F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-24-a3", label: "Balanced", algorithm: "U' x' R U R' D R U' R' D' x", source: "Curriculum"),
            AlgorithmOption(id: "oll-24-a4", label: "Alt 4", algorithm: "U2 l' U' L U R U' r' F", source: "Curriculum")
        ],
        "oll-25": [
            AlgorithmOption(id: "oll-25-a1", label: "Shortest · Easy", algorithm: "U2 F R' F' r U R U' r'", source: "Curriculum")
        ],
        "oll-26": [
            AlgorithmOption(id: "oll-26-a1", label: "Shortest · Easy", algorithm: "L' U' L U' L' U2 L", source: "Curriculum"),
            AlgorithmOption(id: "oll-26-a2", label: "Fast Alt", algorithm: "R' U' R U' R' U2 R", source: "Curriculum"),
            AlgorithmOption(id: "oll-26-a3", label: "Balanced", algorithm: "U R U2 R' U' R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-26-a4", label: "Alt 4", algorithm: "U2 L' U R U' L U R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-26-a5", label: "Alt 5", algorithm: "U2 L' U' L U' L' U2 L", source: "Curriculum")
        ],
        "oll-27": [
            AlgorithmOption(id: "oll-27-a1", label: "Shortest · Easy", algorithm: "R U R' U R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-27-a2", label: "Fast Alt", algorithm: "R U' L' U R' U' L", source: "Curriculum"),
            AlgorithmOption(id: "oll-27-a3", label: "Balanced", algorithm: "U' R' U2 R U R' U R", source: "Curriculum"),
            AlgorithmOption(id: "oll-27-a4", label: "Alt 4", algorithm: "U2 L U L' U L U2 L'", source: "Curriculum")
        ],
        "oll-28": [
            AlgorithmOption(id: "oll-28-a1", label: "Shortest · Easy", algorithm: "M U M' U2 M U M'", source: "Curriculum"),
            AlgorithmOption(id: "oll-28-a2", label: "Fast Alt", algorithm: "U' M' U' M U2 M' U' M", source: "Curriculum"),
            AlgorithmOption(id: "oll-28-a3", label: "Balanced", algorithm: "U2 M' U M U2 M' U M", source: "Curriculum"),
            AlgorithmOption(id: "oll-28-a4", label: "Alt 4", algorithm: "r U R' U' M U R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-28-a5", label: "Alt 5", algorithm: "r U R' U' r' R U R U' R'", source: "Curriculum")
        ],
        "oll-29": [
            AlgorithmOption(id: "oll-29-a1", label: "Shortest · Easy", algorithm: "M U R U R' U' R' F R F' M'", source: "Curriculum"),
            AlgorithmOption(id: "oll-29-a2", label: "Fast Alt", algorithm: "r2 D' r U r' D r2 U' r' U' r", source: "Curriculum"),
            AlgorithmOption(id: "oll-29-a3", label: "Balanced", algorithm: "U2 R' F R F' R U2 R' U' F' U' F", source: "Curriculum"),
            AlgorithmOption(id: "oll-29-a4", label: "Alt 4", algorithm: "U R U R' U' R U' R' F' U' F R U R'", source: "Curriculum")
        ],
        "oll-30": [
            AlgorithmOption(id: "oll-30-a1", label: "Shortest · Easy", algorithm: "M U' L' U' L U L F' L' F M'", source: "Curriculum"),
            AlgorithmOption(id: "oll-30-a2", label: "Fast Alt", algorithm: "R2 U R' B' R U' R2 U R B R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-30-a3", label: "Balanced", algorithm: "U2 F R' F R2 U' R' U' R U R' F2", source: "Curriculum"),
            AlgorithmOption(id: "oll-30-a4", label: "Alt 4", algorithm: "U2 F U R U2 R' U' R U2 R' U' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-30-a5", label: "Alt 5", algorithm: "U' r' D' r U' r' D r2 U' r' U r U r'", source: "Curriculum")
        ],
        "oll-31": [
            AlgorithmOption(id: "oll-31-a1", label: "Shortest · Easy", algorithm: "R' U' F U R U' R' F' R", source: "Curriculum"),
            AlgorithmOption(id: "oll-31-a2", label: "Fast Alt", algorithm: "U S R U R' U' f' U' F", source: "Curriculum"),
            AlgorithmOption(id: "oll-31-a3", label: "Balanced", algorithm: "U2 R' U' F U R U' R' F' R", source: "Curriculum"),
            AlgorithmOption(id: "oll-31-a4", label: "Alt 4", algorithm: "U2 S' L' U' L U L F' L' f", source: "Curriculum"),
            AlgorithmOption(id: "oll-31-a5", label: "Alt 5", algorithm: "U' F R' F' R U R U R' U' R U' R'", source: "Curriculum")
        ],
        "oll-32": [
            AlgorithmOption(id: "oll-32-a1", label: "Shortest · Easy", algorithm: "R d L' d' R' U l U l'", source: "Curriculum"),
            AlgorithmOption(id: "oll-32-a2", label: "Fast Alt", algorithm: "R U B' U' R' U R B R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-32-a3", label: "Balanced", algorithm: "S R U R' U' R' F R f'", source: "Curriculum"),
            AlgorithmOption(id: "oll-32-a4", label: "Alt 4", algorithm: "U2 L U F' U' L' U L F L'", source: "Curriculum")
        ],
        "oll-33": [
            AlgorithmOption(id: "oll-33-a1", label: "Shortest · Easy", algorithm: "R U R' U' R' F R F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-33-a2", label: "Fast Alt", algorithm: "F R U' R' U R U R' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-33-a3", label: "Balanced", algorithm: "U2 L' U' L U L F' L' F", source: "Curriculum"),
            AlgorithmOption(id: "oll-33-a4", label: "Alt 4", algorithm: "U' r' U' r' D' r U r' D r2", source: "Curriculum")
        ],
        "oll-34": [
            AlgorithmOption(id: "oll-34-a1", label: "Shortest · Easy", algorithm: "R U R2 U' R' F R U R U' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-34-a2", label: "Fast Alt", algorithm: "U2 R U R' U' B' R' F R F' B", source: "Curriculum"),
            AlgorithmOption(id: "oll-34-a3", label: "Balanced", algorithm: "U2 R U R' U' x D' R' U R U' D x'", source: "Curriculum"),
            AlgorithmOption(id: "oll-34-a4", label: "Alt 4", algorithm: "F R U R' U' R' F' r U R U' r'", source: "Curriculum"),
            AlgorithmOption(id: "oll-34-a5", label: "Alt 5", algorithm: "U2 R U R2 U' R' F R U R U' F'", source: "Curriculum")
        ],
        "oll-35": [
            AlgorithmOption(id: "oll-35-a1", label: "Shortest · Easy", algorithm: "R U2 R2 F R F' R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-35-a2", label: "Fast Alt", algorithm: "U' R' U2 R l U' R' U l' U2 R", source: "Curriculum"),
            AlgorithmOption(id: "oll-35-a3", label: "Balanced", algorithm: "f R U R' U' f' R U R' U R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-35-a4", label: "Alt 4", algorithm: "U' R U2 R' U' R U' R' U2 F R U R' U' F'", source: "Curriculum")
        ],
        "oll-36": [
            AlgorithmOption(id: "oll-36-a1", label: "Shortest · Easy", algorithm: "R' U' R U' R' U R U l U' R' U x", source: "Curriculum"),
            AlgorithmOption(id: "oll-36-a2", label: "Fast Alt", algorithm: "R' U' R U' R' U R U R y R' F' R", source: "Curriculum"),
            AlgorithmOption(id: "oll-36-a3", label: "Balanced", algorithm: "U2 L' U' L U' L' U L U L F' L' F", source: "Curriculum"),
            AlgorithmOption(id: "oll-36-a4", label: "Alt 4", algorithm: "U2 R U R' F' R U R' U' R' F R U' R' F R F'", source: "Curriculum")
        ],
        "oll-37": [
            AlgorithmOption(id: "oll-37-a1", label: "Shortest · Easy", algorithm: "F R' F' R U R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-37-a2", label: "Fast Alt", algorithm: "R' F R F' U' F' U F", source: "Curriculum"),
            AlgorithmOption(id: "oll-37-a3", label: "Balanced", algorithm: "F R U' R' U' R U R' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-37-a4", label: "Alt 4", algorithm: "U F R' F' R U R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-37-a5", label: "Alt 5", algorithm: "U' R U2 R' F R' F' R2 U2 R'", source: "Curriculum")
        ],
        "oll-38": [
            AlgorithmOption(id: "oll-38-a1", label: "Shortest · Easy", algorithm: "R' U2 r' D' r U2 r' D R r", source: "Curriculum"),
            AlgorithmOption(id: "oll-38-a2", label: "Fast Alt", algorithm: "R U R' U R U' R' U' R' F R F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-38-a3", label: "Balanced", algorithm: "U2 R U R' U R U' R' U' R' F R F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-38-a4", label: "Alt 4", algorithm: "U2 R U R' U R U2 R' U F R U R' U' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-38-a5", label: "Alt 5", algorithm: "L' U' L F L' U' L U L F' L' U L F' L' F", source: "Curriculum")
        ],
        "oll-39": [
            AlgorithmOption(id: "oll-39-a1", label: "Shortest · Easy", algorithm: "L F' L' U' L U F U' L'", source: "Curriculum"),
            AlgorithmOption(id: "oll-39-a2", label: "Fast Alt", algorithm: "U L F' L' U' L U F U' L'", source: "Curriculum"),
            AlgorithmOption(id: "oll-39-a3", label: "Balanced", algorithm: "U' R B' R' U' R U B U' R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-39-a4", label: "Alt 4", algorithm: "U' R U R' F' U' F U R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-39-a5", label: "Alt 5", algorithm: "F R U R' U' R U R' U' R U' R' U' R U R' F'", source: "Curriculum")
        ],
        "oll-40": [
            AlgorithmOption(id: "oll-40-a1", label: "Shortest · Easy", algorithm: "R' F R U R' U' F' U R", source: "Curriculum"),
            AlgorithmOption(id: "oll-40-a2", label: "Fast Alt", algorithm: "R r D r' U r D' r' U' R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-40-a3", label: "Balanced", algorithm: "U R' F R U R' U' F' U R", source: "Curriculum"),
            AlgorithmOption(id: "oll-40-a4", label: "Alt 4", algorithm: "U' f R' F' R U R U' R' S'", source: "Curriculum"),
            AlgorithmOption(id: "oll-40-a5", label: "Alt 5", algorithm: "U' F R U R' U' F' R U R' U R U2 R'", source: "Curriculum")
        ],
        "oll-41": [
            AlgorithmOption(id: "oll-41-a1", label: "Shortest · Easy", algorithm: "R U' R' U2 R U y R U' R' U' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-41-a2", label: "Fast Alt", algorithm: "f R U R' U' f' U' R U R' U R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-41-a3", label: "Balanced", algorithm: "U2 R U R' U R U2 R' F R U R' U' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-41-a4", label: "Alt 4", algorithm: "U' L F' L' F L F' L' F L' U' L U L' U' L", source: "Curriculum")
        ],
        "oll-42": [
            AlgorithmOption(id: "oll-42-a1", label: "Shortest · Easy", algorithm: "M U F R U R' U' F' M'", source: "Curriculum"),
            AlgorithmOption(id: "oll-42-a2", label: "Fast Alt", algorithm: "L' U L U2 L' U' y' L' U L U F", source: "Curriculum"),
            AlgorithmOption(id: "oll-42-a3", label: "Balanced", algorithm: "R' U' R U' R' U2 R F R U R' U' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-42-a4", label: "Alt 4", algorithm: "U R' F R F' R' F R F' R U R' U' R U R'", source: "Curriculum")
        ],
        "oll-43": [
            AlgorithmOption(id: "oll-43-a1", label: "Shortest · Easy", algorithm: "B' U' R' U R B", source: "Curriculum"),
            AlgorithmOption(id: "oll-43-a2", label: "Fast Alt", algorithm: "f' L' U' L U f", source: "Curriculum"),
            AlgorithmOption(id: "oll-43-a3", label: "Balanced", algorithm: "U R' U' F' U F R", source: "Curriculum"),
            AlgorithmOption(id: "oll-43-a4", label: "Alt 4", algorithm: "U2 F' U' L' U L F", source: "Curriculum")
        ],
        "oll-44": [
            AlgorithmOption(id: "oll-44-a1", label: "Shortest · Easy", algorithm: "f R U R' U' f'", source: "Curriculum"),
            AlgorithmOption(id: "oll-44-a2", label: "Fast Alt", algorithm: "U' L d R U' R' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-44-a3", label: "Balanced", algorithm: "U2 F U R U' R' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-44-a4", label: "Alt 4", algorithm: "U2 r U x' R U' R' U x U' r'", source: "Curriculum")
        ],
        "oll-45": [
            AlgorithmOption(id: "oll-45-a1", label: "Shortest · Easy", algorithm: "F R U R' U' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-45-a2", label: "Fast Alt", algorithm: "U2 f U R U' R' f'", source: "Curriculum"),
            AlgorithmOption(id: "oll-45-a3", label: "Balanced", algorithm: "U2 F' L' U' L U F", source: "Curriculum"),
            AlgorithmOption(id: "oll-45-a4", label: "Alt 4", algorithm: "F R2 D R' U R D' R2 U' F'", source: "Curriculum")
        ],
        "oll-46": [
            AlgorithmOption(id: "oll-46-a1", label: "Shortest · Easy", algorithm: "R' U' R' F R F' U R", source: "Curriculum"),
            AlgorithmOption(id: "oll-46-a2", label: "Fast Alt", algorithm: "U2 r' F' L' U L U' F r", source: "Curriculum"),
            AlgorithmOption(id: "oll-46-a3", label: "Balanced", algorithm: "U F R U R' y' R' U R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-46-a4", label: "Alt 4", algorithm: "U' F R U R2 U' R F' U' R' U2 R", source: "Curriculum")
        ],
        "oll-47": [
            AlgorithmOption(id: "oll-47-a1", label: "Shortest · Easy", algorithm: "F' L' U' L U L' U' L U F", source: "Curriculum"),
            AlgorithmOption(id: "oll-47-a2", label: "Fast Alt", algorithm: "U2 B' R' U' R U R' U' R U B", source: "Curriculum"),
            AlgorithmOption(id: "oll-47-a3", label: "Balanced", algorithm: "R' U' l' U R U' R' U R U' x' U R", source: "Curriculum"),
            AlgorithmOption(id: "oll-47-a4", label: "Alt 4", algorithm: "R' U' R' F R F' R' F R F' U R", source: "Curriculum")
        ],
        "oll-48": [
            AlgorithmOption(id: "oll-48-a1", label: "Shortest · Easy", algorithm: "F R U R' U' R U R' U' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-48-a2", label: "Fast Alt", algorithm: "U2 f U R U' R' U R U' R' f'", source: "Curriculum"),
            AlgorithmOption(id: "oll-48-a3", label: "Balanced", algorithm: "R U2 R' U' R U R' U2 R' F R F'", source: "Curriculum")
        ],
        "oll-49": [
            AlgorithmOption(id: "oll-49-a1", label: "Shortest · Easy", algorithm: "l U' l2 U l2 U l2 U' l", source: "Curriculum"),
            AlgorithmOption(id: "oll-49-a2", label: "Fast Alt", algorithm: "R B' R2 F R2 B R2 F' R", source: "Curriculum"),
            AlgorithmOption(id: "oll-49-a3", label: "Balanced", algorithm: "U2 r U' r2 U r2 U r2 U' r", source: "Curriculum"),
            AlgorithmOption(id: "oll-49-a4", label: "Alt 4", algorithm: "U2 R' F R' F' R2 U2 B' R B R'", source: "Curriculum")
        ],
        "oll-50": [
            AlgorithmOption(id: "oll-50-a1", label: "Shortest · Easy", algorithm: "r' U r2 U' r2 U' r2 U r'", source: "Curriculum"),
            AlgorithmOption(id: "oll-50-a2", label: "Fast Alt", algorithm: "U2 l' U l2 U' l2 U' l2 U l'", source: "Curriculum"),
            AlgorithmOption(id: "oll-50-a3", label: "Balanced", algorithm: "U2 R' F R2 B' R2 F' R2 B R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-50-a4", label: "Alt 4", algorithm: "U' R U2 R' U' R U' R' F R U R' U' F'", source: "Curriculum")
        ],
        "oll-51": [
            AlgorithmOption(id: "oll-51-a1", label: "Shortest · Easy", algorithm: "f R U R' U' R U R' U' f'", source: "Curriculum"),
            AlgorithmOption(id: "oll-51-a2", label: "Fast Alt", algorithm: "F U R U' R' U R U' R' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-51-a3", label: "Balanced", algorithm: "U2 F U R U' R' U R U' R' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-51-a4", label: "Alt 4", algorithm: "U2 f' L' U' L U L' U' L U f", source: "Curriculum"),
            AlgorithmOption(id: "oll-51-a5", label: "Alt 5", algorithm: "U' R' U' R' F R F' R U' R' U2 R", source: "Curriculum")
        ],
        "oll-52": [
            AlgorithmOption(id: "oll-52-a1", label: "Shortest · Easy", algorithm: "R U R' U R d' R U' R' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-52-a2", label: "Fast Alt", algorithm: "R U R' U R U' B U' B' R'", source: "Curriculum"),
            AlgorithmOption(id: "oll-52-a3", label: "Balanced", algorithm: "R U R' U R U' y R U' R' F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-52-a4", label: "Alt 4", algorithm: "R' U' R U' R' d R' U R B", source: "Curriculum"),
            AlgorithmOption(id: "oll-52-a5", label: "Alt 5", algorithm: "R' U' R U' R' U F' U F R", source: "Curriculum")
        ],
        "oll-53": [
            AlgorithmOption(id: "oll-53-a1", label: "Shortest · Easy", algorithm: "l' U' L U' L' U L U' L' U2 l", source: "Curriculum"),
            AlgorithmOption(id: "oll-53-a2", label: "Fast Alt", algorithm: "r' U' R U' R' U R U' R' U2 r", source: "Curriculum"),
            AlgorithmOption(id: "oll-53-a3", label: "Balanced", algorithm: "U r' U2 R U R' U' R U R' U r", source: "Curriculum"),
            AlgorithmOption(id: "oll-53-a4", label: "Alt 4", algorithm: "U' l' U2 L U L' U' L U L' U l", source: "Curriculum"),
            AlgorithmOption(id: "oll-53-a5", label: "Alt 5", algorithm: "U2 l' U' L U' L' U L U' L' U2 l", source: "Curriculum")
        ],
        "oll-54": [
            AlgorithmOption(id: "oll-54-a1", label: "Shortest · Easy", algorithm: "r U R' U R U' R' U R U2 r'", source: "Curriculum"),
            AlgorithmOption(id: "oll-54-a2", label: "Fast Alt", algorithm: "U' r U2 R' U' R U R' U' R U' r'", source: "Curriculum"),
            AlgorithmOption(id: "oll-54-a3", label: "Balanced", algorithm: "F' L' U' L U L' U L U' L' U' L F", source: "Curriculum"),
            AlgorithmOption(id: "oll-54-a4", label: "Alt 4", algorithm: "U' r U r' R U R' U' R U R' U' r U' r'", source: "Curriculum")
        ],
        "oll-55": [
            AlgorithmOption(id: "oll-55-a1", label: "Shortest · Easy", algorithm: "r U2 R2 F R F' U2 r' F R F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-55-a2", label: "Fast Alt", algorithm: "R U2 R2 U' R U' R' U2 F R F'", source: "Curriculum"),
            AlgorithmOption(id: "oll-55-a3", label: "Balanced", algorithm: "U r U2 R' U' R2 r' U R' U' r U' r'", source: "Curriculum"),
            AlgorithmOption(id: "oll-55-a4", label: "Alt 4", algorithm: "U R' F R U R U' R2 F' R2 U' R' U R U R'", source: "Curriculum")
        ],
        "oll-56": [
            AlgorithmOption(id: "oll-56-a1", label: "Shortest · Easy", algorithm: "F R U R' U' R F' r U R' U' r'", source: "Curriculum"),
            AlgorithmOption(id: "oll-56-a2", label: "Fast Alt", algorithm: "r U r' U R U' R' U R U' R' r U' r'", source: "Curriculum"),
            AlgorithmOption(id: "oll-56-a3", label: "Balanced", algorithm: "r' U' r U' R' U R U' R' U R r' U r", source: "Curriculum"),
            AlgorithmOption(id: "oll-56-a4", label: "Alt 4", algorithm: "U f R U R' U' f' F R U R' U' R U R' U' F'", source: "Curriculum")
        ],
        "oll-57": [
            AlgorithmOption(id: "oll-57-a1", label: "Shortest · Easy", algorithm: "R U R' U' M' U R U' r'", source: "Curriculum"),
            AlgorithmOption(id: "oll-57-a2", label: "Fast Alt", algorithm: "R U R' U' r R' U R U' r'", source: "Curriculum"),
            AlgorithmOption(id: "oll-57-a3", label: "Balanced", algorithm: "M' U M' U M' U2 M U M U M", source: "Curriculum"),
            AlgorithmOption(id: "oll-57-a4", label: "Alt 4", algorithm: "M' U M' U M' U M' U2 M' U M' U M' U M'", source: "Curriculum")
        ],
        "pll-h": [
            AlgorithmOption(id: "pll-h-a1", label: "Shortest · Easy", algorithm: "M2 U M2 U2 M2 U M2", source: "Curriculum"),
            AlgorithmOption(id: "pll-h-a2", label: "Fast Alt", algorithm: "M2 U' M2 U2 M2 U' M2", source: "Curriculum")
        ],
        "pll-ua": [
            AlgorithmOption(id: "pll-ua-a1", label: "Shortest · Easy", algorithm: "R U R' U R' U' R2 U' R' U R' U R", source: "Curriculum")
        ],
        "pll-ub": [
            AlgorithmOption(id: "pll-ub-a1", label: "Shortest · Easy", algorithm: "M2 U' M' U2 M U' M2", source: "Curriculum"),
            AlgorithmOption(id: "pll-ub-a2", label: "Fast Alt", algorithm: "U2 M2 U' M U2 M' U' M2", source: "Curriculum"),
            AlgorithmOption(id: "pll-ub-a3", label: "Balanced", algorithm: "R' U R' U' R' U' R' U R U R2", source: "Curriculum")
        ],
        "pll-z": [
            AlgorithmOption(id: "pll-z-a1", label: "Shortest · Easy", algorithm: "M' U' M2 U' M2 U' M' U2 M2", source: "Curriculum"),
            AlgorithmOption(id: "pll-z-a2", label: "Fast Alt", algorithm: "M2 U M2 U M' U2 M2 U2 M'", source: "Curriculum"),
            AlgorithmOption(id: "pll-z-a3", label: "Balanced", algorithm: "U M' U M2 U M2 U M' U2 M2", source: "Curriculum"),
            AlgorithmOption(id: "pll-z-a4", label: "Alt 4", algorithm: "U M2 U' M2 U' M' U2 M2 U2 M'", source: "Curriculum")
        ],
        "pll-aa": [
            AlgorithmOption(id: "pll-aa-a1", label: "Shortest · Easy", algorithm: "x' R2 D2 R' U' R D2 R' U R' x", source: "Curriculum")
        ],
        "pll-ab": [
            AlgorithmOption(id: "pll-ab-a1", label: "Shortest · Easy", algorithm: "x' R U' R D2 R' U R D2 R2 x", source: "Curriculum")
        ],
        "pll-e": [
            AlgorithmOption(id: "pll-e-a1", label: "Shortest · Easy", algorithm: "x' R U' R' D R U R' D' R U R' D R U' R' D' x", source: "Curriculum"),
            AlgorithmOption(id: "pll-e-a2", label: "Fast Alt", algorithm: "R' D' R U' R' D R U R' D' R U2 R' D R U' R' D' R U R' D R", source: "Curriculum")
        ],
        "pll-f": [
            AlgorithmOption(id: "pll-f-a1", label: "Shortest · Easy", algorithm: "U R' U2 R' d' R' F' R2 U' R' U R' F R U' F", source: "Curriculum"),
            AlgorithmOption(id: "pll-f-a2", label: "Fast Alt", algorithm: "y L R2 U R U R2 U' R' U' R2 U' R U2 L' U R'", source: "Curriculum"),
            AlgorithmOption(id: "pll-f-a3", label: "Balanced", algorithm: "R' U' F' R U R' U' R' F R2 U' R' U' R U R' U R", source: "Curriculum")
        ],
        "pll-ga": [
            AlgorithmOption(id: "pll-ga-a1", label: "Shortest · Easy", algorithm: "R U2 R' U' F' R U R2 U' R' F R U R2 U2 R'", source: "Curriculum")
        ],
        "pll-gb": [
            AlgorithmOption(id: "pll-gb-a1", label: "Shortest · Easy", algorithm: "R' U' R y R2 u R' U R U' R u' R2", source: "Curriculum"),
            AlgorithmOption(id: "pll-gb-a2", label: "Fast Alt", algorithm: "U F' U' F R2 u R' U R U' R u' R2", source: "Curriculum"),
            AlgorithmOption(id: "pll-gb-a3", label: "Balanced", algorithm: "R' U' R U D' R2 U R' U R U' R U' R2 D", source: "Curriculum")
        ],
        "pll-gc": [
            AlgorithmOption(id: "pll-gc-a1", label: "Shortest · Easy", algorithm: "L' U' L U L U' F' L' U' L' U L F U' L U2 L'", source: "Curriculum")
        ],
        "pll-gd": [
            AlgorithmOption(id: "pll-gd-a1", label: "Shortest · Easy", algorithm: "R U2 R' U B' R' U' R U R B U R' U' R' U R", source: "Curriculum")
        ],
        "pll-ja": [
            AlgorithmOption(id: "pll-ja-a1", label: "Shortest · Easy", algorithm: "U R U R' U' R' F R2 U' R' U2 R U R' F' R U R' U' R' F R F'", source: "Curriculum")
        ],
        "pll-jb": [
            AlgorithmOption(id: "pll-jb-a1", label: "Shortest · Easy", algorithm: "R U R' F' R U R' U' R' F R2 U' R' U'", source: "Curriculum")
        ],
        "pll-na": [
            AlgorithmOption(id: "pll-na-a1", label: "Shortest · Easy", algorithm: "z D R' U R2 D' R U' D R' U R2 D' R U' z'", source: "Curriculum"),
            AlgorithmOption(id: "pll-na-a2", label: "Fast Alt", algorithm: "z U R' D R2 U' R D' U R' D R2 U' R D' z'", source: "Curriculum"),
            AlgorithmOption(id: "pll-na-a3", label: "Balanced", algorithm: "R U R' U R U R' F' R U R' U' R' F R2 U' R' U2 R U' R'", source: "Curriculum")
        ],
        "pll-nb": [
            AlgorithmOption(id: "pll-nb-a1", label: "Shortest · Easy", algorithm: "B R' U' R U R B' R2 B' U R U R' U' B R", source: "Curriculum")
        ],
        "pll-ra": [
            AlgorithmOption(id: "pll-ra-a1", label: "Shortest · Easy", algorithm: "R U2 R' U2 R B' R' U' R U R B R2 U", source: "Curriculum")
        ],
        "pll-rb": [
            AlgorithmOption(id: "pll-rb-a1", label: "Shortest · Easy", algorithm: "R' U2 R U2 R' F R U R' U' R' F' R2", source: "Curriculum"),
            AlgorithmOption(id: "pll-rb-a2", label: "Fast Alt", algorithm: "R' U2 R' D' R U' R' D R U R U' R' U' R", source: "Curriculum")
        ],
        "pll-t": [
            AlgorithmOption(id: "pll-t-a1", label: "Shortest · Easy", algorithm: "R U R' U' R' F R2 U' R' U' R U R' F'", source: "Curriculum")
        ],
        "pll-v": [
            AlgorithmOption(id: "pll-v-a1", label: "Shortest · Easy", algorithm: "R' U R' d' R' F' R2 U' R' U R' F R F", source: "Curriculum"),
            AlgorithmOption(id: "pll-v-a2", label: "Fast Alt", algorithm: "R' U R' U' B' R' B2 U' B' U B' R B R", source: "Curriculum"),
            AlgorithmOption(id: "pll-v-a3", label: "Balanced", algorithm: "U2 L' U L' U' y' R' F' R2 U' R' U R' F R F", source: "Curriculum"),
            AlgorithmOption(id: "pll-v-a4", label: "Alt 4", algorithm: "z D' R2 D R2 U R' D' R U' R U R' D R U' z'", source: "Curriculum"),
            AlgorithmOption(id: "pll-v-a5", label: "Alt 5", algorithm: "R' U R' U' R D' R' D R' U D' R2 U' R2 D R2", source: "Curriculum"),
            AlgorithmOption(id: "pll-v-a6", label: "Alt 6", algorithm: "R' U R U' x' U R U2 R' U' R U' R' U2 R U R' U' x", source: "Curriculum")
        ],
        "pll-y": [
            AlgorithmOption(id: "pll-y-a1", label: "Shortest · Easy", algorithm: "F R' F R2 U' R' U' R U R' F' R U R' U' F'", source: "Curriculum"),
            AlgorithmOption(id: "pll-y-a2", label: "Fast Alt", algorithm: "R' U' R U' L R U2 R' U' R U2 L' U R2 U R", source: "Curriculum"),
            AlgorithmOption(id: "pll-y-a3", label: "Balanced", algorithm: "F R U' R' U' R U R' F' R U R' U' R' F R F'", source: "Curriculum")
        ],
        "zb-why": [
            AlgorithmOption(id: "zb-why-a1", label: "Shortest · Easy", algorithm: "R U R' U R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "zb-why-a2", label: "Fast Alt", algorithm: "R U' L' U R' U' L", source: "Curriculum"),
            AlgorithmOption(id: "zb-why-a3", label: "Balanced", algorithm: "U' R' U2 R U R' U R", source: "Curriculum"),
            AlgorithmOption(id: "zb-why-a4", label: "Alt 4", algorithm: "U2 L U L' U L U2 L'", source: "Curriculum")
        ],
        "zb-eo-check": [
            AlgorithmOption(id: "zb-eo-check-a1", label: "Shortest · Easy", algorithm: "F R U R' U' F'", source: "Curriculum"),
            AlgorithmOption(id: "zb-eo-check-a2", label: "Fast Alt", algorithm: "U2 f U R U' R' f'", source: "Curriculum"),
            AlgorithmOption(id: "zb-eo-check-a3", label: "Balanced", algorithm: "U2 F' L' U' L U F", source: "Curriculum"),
            AlgorithmOption(id: "zb-eo-check-a4", label: "Alt 4", algorithm: "F R2 D R' U R D' R2 U' F'", source: "Curriculum")
        ],
        "zb-auf-rotation": [
            AlgorithmOption(id: "zb-auf-rotation-a1", label: "Shortest · Easy", algorithm: "y R U R' U' y'", source: "Curriculum")
        ],
        "zb-recognition-order": [
            AlgorithmOption(id: "zb-recognition-order-a1", label: "Shortest · Easy", algorithm: "R U2 R' U' R U R' U' R U' R'", source: "Curriculum")
        ],
        "zb-subset-ladder": [
            AlgorithmOption(id: "zb-subset-ladder-a1", label: "Shortest · Easy", algorithm: "R U R' U R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "zb-subset-ladder-a2", label: "Fast Alt", algorithm: "R U' L' U R' U' L", source: "Curriculum"),
            AlgorithmOption(id: "zb-subset-ladder-a3", label: "Balanced", algorithm: "U' R' U2 R U R' U R", source: "Curriculum"),
            AlgorithmOption(id: "zb-subset-ladder-a4", label: "Alt 4", algorithm: "U2 L U L' U L U2 L'", source: "Curriculum")
        ],
        "zb-drill-path": [
            AlgorithmOption(id: "zb-drill-path-a1", label: "Shortest · Easy", algorithm: "R U R' U R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "zb-drill-path-a2", label: "Fast Alt", algorithm: "R U' L' U R' U' L", source: "Curriculum"),
            AlgorithmOption(id: "zb-drill-path-a3", label: "Balanced", algorithm: "U' R' U2 R U R' U R", source: "Curriculum"),
            AlgorithmOption(id: "zb-drill-path-a4", label: "Alt 4", algorithm: "U2 L U L' U L U2 L'", source: "Curriculum")
        ],
        "zbls-01": [
            AlgorithmOption(id: "zbls-01-a1", label: "Shortest · Easy", algorithm: "y R' F' R U2 L R' F' L' R y'", source: "Curriculum")
        ],
        "zbls-02": [
            AlgorithmOption(id: "zbls-02-a1", label: "Shortest · Easy", algorithm: "L F L' U2 R' L F R L'", source: "Curriculum")
        ],
        "zbls-03": [
            AlgorithmOption(id: "zbls-03-a1", label: "Shortest · Easy", algorithm: "F D B' R' B D' F2 U' F", source: "Curriculum")
        ],
        "zbls-04": [
            AlgorithmOption(id: "zbls-04-a1", label: "Shortest · Easy", algorithm: "R' D' L F L' D R2 U R'", source: "Curriculum")
        ],
        "zbls-07": [
            AlgorithmOption(id: "zbls-07-a1", label: "Shortest · Easy", algorithm: "L R' F' L' R U2 L F' L'", source: "Curriculum")
        ],
        "zbls-42": [
            AlgorithmOption(id: "zbls-42-a1", label: "Shortest · Easy", algorithm: "R U' R' F' L' U2 L F", source: "Curriculum"),
            AlgorithmOption(id: "zbls-42-a2", label: "Fast Alt", algorithm: "R U F R U R' U' F' R'", source: "Curriculum"),
            AlgorithmOption(id: "zbls-42-a3", label: "Balanced", algorithm: "R U' M' U' r' U2 r U r'", source: "Curriculum"),
            AlgorithmOption(id: "zbls-42-a4", label: "Alt 4", algorithm: "R U R' U' R U' R' U2 y' R' U' R", source: "Curriculum")
        ],
        "zbll-t-01": [
            AlgorithmOption(id: "zbll-t-01-a1", label: "Shortest · Easy", algorithm: "R' U R U2 R' U2 R' U' R U' R' U2 R U2 R y", source: "Curriculum")
        ],
        "zbll-t-02": [
            AlgorithmOption(id: "zbll-t-02-a1", label: "Shortest · Easy", algorithm: "R' U R U2 R' U' R U2 R' U' R U' R' U R y", source: "Curriculum")
        ],
        "zbll-u-01": [
            AlgorithmOption(id: "zbll-u-01-a1", label: "Shortest · Easy", algorithm: "y' R' U2 R' U2 R U R' U R U2 R U2 R' U' R", source: "Curriculum")
        ],
        "zbll-u-02": [
            AlgorithmOption(id: "zbll-u-02-a1", label: "Shortest · Easy", algorithm: "R U2 R' U2 R2 U R' U R' U' R U R U2 R2", source: "Curriculum")
        ],
        "zbll-l-01": [
            AlgorithmOption(id: "zbll-l-01-a1", label: "Shortest · Easy", algorithm: "R U2 R' U2 R' U' R U R U' R' U2 R' U2 R y'", source: "Curriculum")
        ],
        "zbll-l-02": [
            AlgorithmOption(id: "zbll-l-02-a1", label: "Shortest · Easy", algorithm: "R2 U R' U R' U2 R' U' R' U R2 U R U' R2 y", source: "Curriculum")
        ],
        "zbll-h-01": [
            AlgorithmOption(id: "zbll-h-01-a1", label: "Shortest · Easy", algorithm: "y R U2 R' U' R U' R' U' R' U' R U' R' U2 R", source: "Curriculum")
        ],
        "zbll-h-02": [
            AlgorithmOption(id: "zbll-h-02-a1", label: "Shortest · Easy", algorithm: "R U R' U R U' R' U R U2 R'", source: "Curriculum"),
            AlgorithmOption(id: "zbll-h-02-a2", label: "Fast Alt", algorithm: "R' U' R U' R' U R U' R' U2 R", source: "Curriculum"),
            AlgorithmOption(id: "zbll-h-02-a3", label: "Balanced", algorithm: "U R U2 R' U' R U R' U' R U' R'", source: "Curriculum"),
            AlgorithmOption(id: "zbll-h-02-a4", label: "Alt 4", algorithm: "U F R U R' U' R U R' U' R U R' U' F'", source: "Curriculum")
        ],
        "zbll-pi-01": [
            AlgorithmOption(id: "zbll-pi-01-a1", label: "Shortest · Easy", algorithm: "R' U' R U R U2 R' U' R U' R2 U2 R y2", source: "Curriculum")
        ],
        "zbll-pi-02": [
            AlgorithmOption(id: "zbll-pi-02-a1", label: "Shortest · Easy", algorithm: "R' U2 R2 U R2 U R2 U2 R' y2", source: "Curriculum")
        ],
        "zbll-su-03": [
            AlgorithmOption(id: "zbll-su-03-a1", label: "Shortest · Easy", algorithm: "y R U R' U R U2 R' y", source: "Curriculum")
        ],
        "zbll-as-03": [
            AlgorithmOption(id: "zbll-as-03-a1", label: "Shortest · Easy", algorithm: "L U2 L' U' L U' L' y2", source: "Curriculum")
        ],
        "coll-01": [
            AlgorithmOption(id: "coll-01-a1", label: "Shortest · Easy", algorithm: "R U2 R' U' R U' R2 U2 R U R' U R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-01-a2", label: "Fast Alt", algorithm: "R U2 R' U' R U' R' U R U R' U R U2 R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-01-a3", label: "Balanced", algorithm: "U' R U R' U R U2 R' L' U' L U' L' U2 L", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-01-a4", label: "Alt 4", algorithm: "U' R U R' U R U2 R' U' R U2 R' U' R U' R'", source: "Alg Trainer COLL")
        ],
        "coll-02": [
            AlgorithmOption(id: "coll-02-a1", label: "Shortest · Easy", algorithm: "R' U R U2 R' L' U R U' L", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-02-a2", label: "Fast Alt", algorithm: "U2 R U' R' U2 L R U' R' U L'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-02-a3", label: "Balanced", algorithm: "R' U2 R U R2 F R U R U' R' F' R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-02-a4", label: "Alt 4", algorithm: "U2 R' F R U R' U' R' F' R2 U' R' U2 R", source: "Alg Trainer COLL")
        ],
        "coll-03": [
            AlgorithmOption(id: "coll-03-a1", label: "Shortest · Easy", algorithm: "U l' U' L U R U' r' F", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-03-a2", label: "Fast Alt", algorithm: "U' F R F' r U R' U' r'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-03-a3", label: "Balanced", algorithm: "U2 x' R U R' D R U' R' D' x", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-03-a4", label: "Alt 4", algorithm: "U2 R' U' R' D' R U R' D R2", source: "Alg Trainer COLL")
        ],
        "coll-04": [
            AlgorithmOption(id: "coll-04-a1", label: "Shortest · Easy", algorithm: "F U' L' U R2 U' L U R2 F'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-04-a2", label: "Fast Alt", algorithm: "U' x' R U2 R D2 R' U2 R D2 R2 x", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-04-a3", label: "Balanced", algorithm: "U R U2 R' F2 R U2 R' U2 R' F2 R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-04-a4", label: "Alt 4", algorithm: "U2 F R U R' U' R U' R' U' R U R' F'", source: "Alg Trainer COLL")
        ],
        "coll-05": [
            AlgorithmOption(id: "coll-05-a1", label: "Shortest · Easy", algorithm: "R U R D R' U' R D' R2", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-05-a2", label: "Fast Alt", algorithm: "U' r U R' U' r' F R F'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-05-a3", label: "Balanced", algorithm: "U' R U R' U' L' U R U' M'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-05-a4", label: "Alt 4", algorithm: "U' R U R' U' L' U R U' R' L", source: "Alg Trainer COLL")
        ],
        "coll-06": [
            AlgorithmOption(id: "coll-06-a1", label: "Shortest · Easy", algorithm: "R U' R2 D' r U2 r' D R2 U R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-06-a2", label: "Fast Alt", algorithm: "R' U R2 D r' U2 r D' R2 U' R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-06-a3", label: "Balanced", algorithm: "R' U' R U R2 D' R U2 R' D R2 U' R' U R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-06-a4", label: "Alt 4", algorithm: "U2 R' U' R U' R' U R U R' F' R U R' U' R' F R2", source: "Alg Trainer COLL")
        ],
        "coll-07": [
            AlgorithmOption(id: "coll-07-a1", label: "Shortest · Easy", algorithm: "R' U' R U' R' U2 R2 U R' U R U2 R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-07-a2", label: "Fast Alt", algorithm: "U' R U R' U R U2 R2 U' R U' R' U2 R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-07-a3", label: "Balanced", algorithm: "U2 R U R' U R U2 R2 U' R U' R' U2 R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-07-a4", label: "Alt 4", algorithm: "U' R U R' U' R U' R' U2 R U' R' U2 R U R'", source: "Alg Trainer COLL")
        ],
        "coll-08": [
            AlgorithmOption(id: "coll-08-a1", label: "Shortest · Easy", algorithm: "U' R' U' R F R2 D' R U R' D R2 U' F'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-08-a2", label: "Fast Alt", algorithm: "R U' R2 U' R2 U R' F' R U R2 U' R' F R2", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-08-a3", label: "Balanced", algorithm: "R2 F' R U R2 U' R' F R U' R2 U R2 U R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-08-a4", label: "Alt 4", algorithm: "R' F R U' R' U' R U R' F' R U R' U' R' F R F' R", source: "Alg Trainer COLL")
        ],
        "coll-09": [
            AlgorithmOption(id: "coll-09-a1", label: "Shortest · Easy", algorithm: "U2 R2 D R' U2 R D' R' U2 R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-09-a2", label: "Fast Alt", algorithm: "R' U L' U R U' L U2 R' U R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-09-a3", label: "Balanced", algorithm: "x' R U' R' D R U2 R' D' R U' R' x", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-09-a4", label: "Alt 4", algorithm: "U R2 D R' U R D' R2 U R U2 R'", source: "Alg Trainer COLL")
        ],
        "coll-10": [
            AlgorithmOption(id: "coll-10-a1", label: "Shortest · Easy", algorithm: "x' R2 D2 R' U2 R D2 R' U2 R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-10-a2", label: "Fast Alt", algorithm: "U F R2 U' L' U R2 U' L U F'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-10-a3", label: "Balanced", algorithm: "U2 R' F2 R U2 R U2 R' F2 R U2 R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-10-a4", label: "Alt 4", algorithm: "F R U' R' U R U R' U R U' R' F'", source: "Alg Trainer COLL")
        ],
        "coll-11": [
            AlgorithmOption(id: "coll-11-a1", label: "Shortest · Easy", algorithm: "R2 D' R U2 R' D R U2 R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-11-a2", label: "Fast Alt", algorithm: "U2 L2 D' L U2 L' D L U2 L", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-11-a3", label: "Balanced", algorithm: "L U' R U' L' U R' U2 L U' L'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-11-a4", label: "Alt 4", algorithm: "U2 x R' U R D' R' U2 R D R' U R x'", source: "Alg Trainer COLL")
        ],
        "coll-12": [
            AlgorithmOption(id: "coll-12-a1", label: "Shortest · Easy", algorithm: "R' U2 R F U' R' U' R U F'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-12-a2", label: "Fast Alt", algorithm: "R' D R2 U' R' U' R U2 R2 D' R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-12-a3", label: "Balanced", algorithm: "R U' R' U' R U R D R' U R D' R2", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-12-a4", label: "Alt 4", algorithm: "R2 D' R U R' D R U R U' R' U' R", source: "Alg Trainer COLL")
        ],
        "coll-13": [
            AlgorithmOption(id: "coll-13-a1", label: "Shortest · Easy", algorithm: "R' U' R U' R' U2 R U' R U R' U R U2 R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-13-a2", label: "Fast Alt", algorithm: "U' R U R' U R U' R' U R U' R' U R U2 R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-13-a3", label: "Balanced", algorithm: "U' R U2 R' U' R U R' U' R U R' U' R U' R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-13-a4", label: "Alt 4", algorithm: "U2 R' U' R U' R' U R U' R' U R U' R' U2 R", source: "Alg Trainer COLL")
        ],
        "coll-14": [
            AlgorithmOption(id: "coll-14-a1", label: "Shortest · Easy", algorithm: "R' U2 R' D' R U2 R' D R2", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-14-a2", label: "Fast Alt", algorithm: "U2 L' U2 L' D' L U2 L' D L2", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-14-a3", label: "Balanced", algorithm: "R U R' U2 L U' R U L' U R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-14-a4", label: "Alt 4", algorithm: "U' R' U2 R U R2 D' R U R' D R2", source: "Alg Trainer COLL")
        ],
        "coll-15": [
            AlgorithmOption(id: "coll-15-a1", label: "Shortest · Easy", algorithm: "U R U2 R D R' U2 R D' R2", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-15-a2", label: "Fast Alt", algorithm: "F R F' r U R2 U' r' F R F'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-15-a3", label: "Balanced", algorithm: "R' D' r U2 r' D R U2 R U R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-15-a4", label: "Alt 4", algorithm: "R' F' R U R' U' R' F R2 U' R' U2 R", source: "Alg Trainer COLL")
        ],
        "coll-16": [
            AlgorithmOption(id: "coll-16-a1", label: "Shortest · Easy", algorithm: "x' R U' R' D R U R' D' x", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-16-a2", label: "Fast Alt", algorithm: "U F l' U' L U l F' L'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-16-a3", label: "Balanced", algorithm: "U F R' F' r U R U' r'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-16-a4", label: "Alt 4", algorithm: "U2 R2 D R' U R D' R' U' R'", source: "Alg Trainer COLL")
        ],
        "coll-17": [
            AlgorithmOption(id: "coll-17-a1", label: "Shortest · Easy", algorithm: "U x R' U R D' R' U' R D x'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-17-a2", label: "Fast Alt", algorithm: "U2 F' r U R' U' r' F R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-17-a3", label: "Balanced", algorithm: "U2 r U R U' r' F R' F'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-17-a4", label: "Alt 4", algorithm: "U' F R U' R' U' R U2 R' U' F'", source: "Alg Trainer COLL")
        ],
        "coll-18": [
            AlgorithmOption(id: "coll-18-a1", label: "Shortest · Easy", algorithm: "U r U2 R2 F R F' R U2 r'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-18-a2", label: "Fast Alt", algorithm: "U' L' U2 R U' R' U2 L R U' R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-18-a3", label: "Balanced", algorithm: "F R U R' U' R U' R' U2 R U2 R' U' F'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-18-a4", label: "Alt 4", algorithm: "U' R' U' R U R' F' R U R' U' R' F R2", source: "Alg Trainer COLL")
        ],
        "coll-19": [
            AlgorithmOption(id: "coll-19-a1", label: "Shortest · Easy", algorithm: "R U R' U R U' R' U R U2 R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-19-a2", label: "Fast Alt", algorithm: "R' U' R U' R' U R U' R' U2 R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-19-a3", label: "Balanced", algorithm: "U' R U2 R' U' R U R' U' R U' R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-19-a4", label: "Alt 4", algorithm: "U' R U2 R' U' R U' R' U' R' U' R U' R' U2 R", source: "Alg Trainer COLL")
        ],
        "coll-20": [
            AlgorithmOption(id: "coll-20-a1", label: "Shortest · Easy", algorithm: "f R2 S' U' R2 U' R2 U R2 F'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-20-a2", label: "Fast Alt", algorithm: "L' U R U' L U' R' U2 r' F R F' M'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-20-a3", label: "Balanced", algorithm: "F R U' R' U R U2 R' U' R U R' U' F'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-20-a4", label: "Alt 4", algorithm: "R L' U' L U' L' U L U2 R' U L' U2 L", source: "Alg Trainer COLL")
        ],
        "coll-21": [
            AlgorithmOption(id: "coll-21-a1", label: "Shortest · Easy", algorithm: "R U R' U R U L' U R' U' L", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-21-a2", label: "Fast Alt", algorithm: "R U R' U R U r' F R' F' r", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-21-a3", label: "Balanced", algorithm: "R' U' R U' R' U' L U' R U L'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-21-a4", label: "Alt 4", algorithm: "R' F' R U2 R U2 R' F U' R U' R'", source: "Alg Trainer COLL")
        ],
        "coll-22": [
            AlgorithmOption(id: "coll-22-a1", label: "Shortest · Easy", algorithm: "U R U R' U y' R' U R U' R2 F R F' R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-22-a2", label: "Fast Alt", algorithm: "U F R U R' U' R U R' U' R U R' U' F'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-22-a3", label: "Balanced", algorithm: "U F U R U' R' U R U' R' U R U' R' F'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-22-a4", label: "Alt 4", algorithm: "U R' U' R' F R F' R' F R F' R' F R F' U R", source: "Alg Trainer COLL")
        ],
        "coll-23": [
            AlgorithmOption(id: "coll-23-a1", label: "Shortest · Easy", algorithm: "R U2 R2 U' R2 U' R2 U2 R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-23-a2", label: "Fast Alt", algorithm: "R' U2 R2 U R2 U R2 U2 R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-23-a3", label: "Balanced", algorithm: "f R U R' U' S' R U R' U' F'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-23-a4", label: "Alt 4", algorithm: "f R U R' U' f' F R U R' U' F'", source: "Alg Trainer COLL")
        ],
        "coll-24": [
            AlgorithmOption(id: "coll-24-a1", label: "Shortest · Easy", algorithm: "R' F2 R U2 R U2 R' F2 U' R U' R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-24-a2", label: "Fast Alt", algorithm: "R' U2 R U R' U' R U2 L U' R' U R L'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-24-a3", label: "Balanced", algorithm: "U L' U R U' L U R2 U' R U' R' U2 R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-24-a4", label: "Alt 4", algorithm: "U F U R U' R' U R U' R2 F' R U R U' R'", source: "Alg Trainer COLL")
        ],
        "coll-25": [
            AlgorithmOption(id: "coll-25-a1", label: "Shortest · Easy", algorithm: "U F R2 U' R2 U R2 U S R2 f'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-25-a2", label: "Fast Alt", algorithm: "R U2 R' U L' U2 R U R' U' R U' R' L", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-25-a3", label: "Balanced", algorithm: "R' U' F' R U R' U' R' F R2 U2 R' U2 R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-25-a4", label: "Alt 4", algorithm: "U F U R U' R' U R U2 R' U' R U R' F'", source: "Alg Trainer COLL")
        ],
        "coll-26": [
            AlgorithmOption(id: "coll-26-a1", label: "Shortest · Easy", algorithm: "R U2 R' U' R U R' U2 r' F R F' M'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-26-a2", label: "Fast Alt", algorithm: "U' R' U2 R U R' U R2 U' L' U R' U' L", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-26-a3", label: "Balanced", algorithm: "R U R' U R U2 R' U' R U' L' U R' U' L", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-26-a4", label: "Alt 4", algorithm: "R U R' U' R' F R2 U R' U' R U R' U' F'", source: "Alg Trainer COLL")
        ],
        "coll-27": [
            AlgorithmOption(id: "coll-27-a1", label: "Shortest · Easy", algorithm: "R U' L' U R' U L U L' U L", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-27-a2", label: "Fast Alt", algorithm: "U2 L' U R U' L U' R' U' R U' R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-27-a3", label: "Balanced", algorithm: "r U' r' U' r U r' U' x' R2 U' R' U R' x", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-27-a4", label: "Alt 4", algorithm: "U' R U R' U F' R U2 R' U2 R' F R", source: "Alg Trainer COLL")
        ],
        "coll-28": [
            AlgorithmOption(id: "coll-28-a1", label: "Shortest · Easy", algorithm: "F R2 U' R U' R U' R' U2 R' U R2 F'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-28-a2", label: "Fast Alt", algorithm: "R U D' R U R' D R2 U' R' U' R2 U2 R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-28-a3", label: "Balanced", algorithm: "R2 D' R U R' D R U R U' R' U R U R' U R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-28-a4", label: "Alt 4", algorithm: "U R U2 R' U' F' R U2 R' U' R U' R' F R U' R'", source: "Alg Trainer COLL")
        ],
        "coll-29": [
            AlgorithmOption(id: "coll-29-a1", label: "Shortest · Easy", algorithm: "R U R' U R U2 R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-29-a2", label: "Fast Alt", algorithm: "U L' U2 L U L' U L", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-29-a3", label: "Balanced", algorithm: "U' R' U2 R U R' U R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-29-a4", label: "Alt 4", algorithm: "U2 L U L' U L U2 L'", source: "Alg Trainer COLL")
        ],
        "coll-30": [
            AlgorithmOption(id: "coll-30-a1", label: "Shortest · Easy", algorithm: "L' U2 L U2 l F' L' F M'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-30-a2", label: "Fast Alt", algorithm: "L' U2 L U2 R U' L' U M' x'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-30-a3", label: "Balanced", algorithm: "L' U2 L U2 R U' L' U L R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-30-a4", label: "Alt 4", algorithm: "U2 R U R' U R2 D R' U2 R D' R2", source: "Alg Trainer COLL")
        ],
        "coll-31": [
            AlgorithmOption(id: "coll-31-a1", label: "Shortest · Easy", algorithm: "M F R' F' r U2 R U2 R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-31-a2", label: "Fast Alt", algorithm: "L' R U R' U' L U2 R U2 R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-31-a3", label: "Balanced", algorithm: "F R' U' R2 U' R2 U2 R2 U' R' F'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-31-a4", label: "Alt 4", algorithm: "U2 R2 D' R U2 R' D R2 U R' U R", source: "Alg Trainer COLL")
        ],
        "coll-32": [
            AlgorithmOption(id: "coll-32-a1", label: "Shortest · Easy", algorithm: "U' F R' U2 R F' R' F U2 F' R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-32-a2", label: "Fast Alt", algorithm: "U' R U R' U R U' R D R' U' R D' R2", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-32-a3", label: "Balanced", algorithm: "U2 R2 D' R U' R' D R U' R U R' U R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-32-a4", label: "Alt 4", algorithm: "U R' U' R U' R2 F' R U R U' R' F U2 R", source: "Alg Trainer COLL")
        ],
        "coll-33": [
            AlgorithmOption(id: "coll-33-a1", label: "Shortest · Easy", algorithm: "R U' L' U R' U' L", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-33-a2", label: "Fast Alt", algorithm: "U2 L U' R' U L' U' R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-33-a3", label: "Balanced", algorithm: "U' M' U R U' r' F R' F' R", source: "Alg Trainer COLL")
        ],
        "coll-34": [
            AlgorithmOption(id: "coll-34-a1", label: "Shortest · Easy", algorithm: "R' U2 L U' R U L' U R' U R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-34-a2", label: "Fast Alt", algorithm: "F R U' R2 U2 R U R' U R2 U R' F'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-34-a3", label: "Balanced", algorithm: "F' R U2 R' U2 R' F2 R U R U' R' F'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-34-a4", label: "Alt 4", algorithm: "U2 R U R' F' R U R' U R U2 R' F R U' R'", source: "Alg Trainer COLL")
        ],
        "coll-35": [
            AlgorithmOption(id: "coll-35-a1", label: "Shortest · Easy", algorithm: "R' U' R U' R' U2 R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-35-a2", label: "Fast Alt", algorithm: "U R U2 R' U' R U' R'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-35-a3", label: "Balanced", algorithm: "U' L U2 L' U' L U' L'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-35-a4", label: "Alt 4", algorithm: "U2 L' U' L U' L' U2 L", source: "Alg Trainer COLL")
        ],
        "coll-36": [
            AlgorithmOption(id: "coll-36-a1", label: "Shortest · Easy", algorithm: "U' F' L U2 L' F L F' U2 F L'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-36-a2", label: "Fast Alt", algorithm: "U R' U' R U' R' U R' D' R U R' D R2", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-36-a3", label: "Balanced", algorithm: "U' L' U' L U' L' U L' D' L U L' D L2", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-36-a4", label: "Alt 4", algorithm: "U2 R2 D R' U R D' R' U R' U' R U' R'", source: "Alg Trainer COLL")
        ],
        "coll-37": [
            AlgorithmOption(id: "coll-37-a1", label: "Shortest · Easy", algorithm: "L R' U' R U L' U2 R' U2 R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-37-a2", label: "Fast Alt", algorithm: "U' F U R' U' R F' U' R' U2 R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-37-a3", label: "Balanced", algorithm: "U2 R L' U' L U R' U2 L' U2 L", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-37-a4", label: "Alt 4", algorithm: "U2 R2 D R' U2 R D' R2 U' R U' R'", source: "Alg Trainer COLL")
        ],
        "coll-38": [
            AlgorithmOption(id: "coll-38-a1", label: "Shortest · Easy", algorithm: "U2 R U2 R' U2 r' F R F' M'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-38-a2", label: "Fast Alt", algorithm: "U2 R U2 R' U2 L' U R U' R' L", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-38-a3", label: "Balanced", algorithm: "U2 R' U' R U' R2 D' R U2 R' D R2", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-38-a4", label: "Alt 4", algorithm: "R' U' R U R' F R U R' U' R' F' R2", source: "Alg Trainer COLL")
        ],
        "coll-39": [
            AlgorithmOption(id: "coll-39-a1", label: "Shortest · Easy", algorithm: "R' U L U' R U L'", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-39-a2", label: "Fast Alt", algorithm: "U2 L' U R U' L U R'", source: "Alg Trainer COLL")
        ],
        "coll-40": [
            AlgorithmOption(id: "coll-40-a1", label: "Shortest · Easy", algorithm: "L' U' L U' R U' L' U R' U2 L", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-40-a2", label: "Fast Alt", algorithm: "R' U' R U' L U' R' U L' U2 R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-40-a3", label: "Balanced", algorithm: "R D R' U R D' R' U2 R' U' R U2 R' U' R", source: "Alg Trainer COLL"),
            AlgorithmOption(id: "coll-40-a4", label: "Alt 4", algorithm: "R U' R' U2 R U' R' U2 R' D' R U R' D R", source: "Alg Trainer COLL")
        ],
        "lib-zbls-01-01": [
            AlgorithmOption(id: "lib-zbls-01-01-a1", label: "Shortest · Easy", algorithm: "U R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-01-02": [
            AlgorithmOption(id: "lib-zbls-01-02-a1", label: "Shortest · Easy", algorithm: "R' U' F U R2 U' R' F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-01-02-a2", label: "Fast Alt", algorithm: "U R U R' U2 R' F R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-01-02-a3", label: "Balanced", algorithm: "U R U R' U2 M' U R U' r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-01-03": [
            AlgorithmOption(id: "lib-zbls-01-03-a1", label: "Shortest · Easy", algorithm: "R' F R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-01-03-a2", label: "Fast Alt", algorithm: "M' U R U' r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-01-04": [
            AlgorithmOption(id: "lib-zbls-01-04-a1", label: "Shortest · Easy", algorithm: "U S' R U' R' S", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-01-04-a2", label: "Fast Alt", algorithm: "M U R U' R' U' M'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-01-04-a3", label: "Balanced", algorithm: "U2 R U' B U' B' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-01-05": [
            AlgorithmOption(id: "lib-zbls-01-05-a1", label: "Shortest · Easy", algorithm: "U R B U' B' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-01-05-a2", label: "Fast Alt", algorithm: "U2 F2 r U r' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-01-05-a3", label: "Balanced", algorithm: "y' U2 R2 F R F' R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-01-05-a4", label: "Alt 4", algorithm: "U R' F R F2 U F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-01-05-a5", label: "Alt 5", algorithm: "U2 R' F R F' R U2 R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-01-06": [
            AlgorithmOption(id: "lib-zbls-01-06-a1", label: "Shortest · Easy", algorithm: "R' F R2 U R' U' F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-01-06-a2", label: "Fast Alt", algorithm: "U2 R U' R' U' R' F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-01-07": [
            AlgorithmOption(id: "lib-zbls-01-07-a1", label: "Shortest · Easy", algorithm: "U F' L' U' L F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-01-07-a2", label: "Fast Alt", algorithm: "R' U' F U R U' F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-01-07-a3", label: "Balanced", algorithm: "U2 R U2 B U B' U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-01-08": [
            AlgorithmOption(id: "lib-zbls-01-08-a1", label: "Shortest · Easy", algorithm: "y R' F' R U2 M' U' M", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-01-08-a2", label: "Fast Alt", algorithm: "U2 R' F R F' U2 R' F R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-01-08-a3", label: "Balanced", algorithm: "M' U R U' r2 U2 R U R' U r", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-02-01": [
            AlgorithmOption(id: "lib-zbls-02-01-a1", label: "Shortest · Easy", algorithm: "y U' L' U L", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-02-02": [
            AlgorithmOption(id: "lib-zbls-02-02-a1", label: "Shortest · Easy", algorithm: "U R' D' r U' r' D R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-02-02-a2", label: "Fast Alt", algorithm: "U' R2 D r' U r D' R2", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-02-03": [
            AlgorithmOption(id: "lib-zbls-02-03-a1", label: "Shortest · Easy", algorithm: "F R' F' R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-02-03-a2", label: "Fast Alt", algorithm: "r U R' U' M", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-02-04": [
            AlgorithmOption(id: "lib-zbls-02-04-a1", label: "Shortest · Easy", algorithm: "U' F2 r U r' U F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-02-04-a2", label: "Fast Alt", algorithm: "U' R' D' r U r' D R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-02-05": [
            AlgorithmOption(id: "lib-zbls-02-05-a1", label: "Shortest · Easy", algorithm: "U2 R2 B' R' B R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-02-05-a2", label: "Fast Alt", algorithm: "U2 l R U' R' U l'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-02-05-a3", label: "Balanced", algorithm: "U' r U' r' U r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-02-06": [
            AlgorithmOption(id: "lib-zbls-02-06-a1", label: "Shortest · Easy", algorithm: "R U2 R D r' U' r D' R2", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-02-07": [
            AlgorithmOption(id: "lib-zbls-02-07-a1", label: "Shortest · Easy", algorithm: "d' F R U R' F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-02-07-a2", label: "Fast Alt", algorithm: "U2 R U R' U' R' F R F' R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-02-08": [
            AlgorithmOption(id: "lib-zbls-02-08-a1", label: "Shortest · Easy", algorithm: "r U r' U2 M' U M", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-03-01": [
            AlgorithmOption(id: "lib-zbls-03-01-a1", label: "Shortest · Easy", algorithm: "y L' U' L", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-03-02": [
            AlgorithmOption(id: "lib-zbls-03-02-a1", label: "Shortest · Easy", algorithm: "y' S' R' U' R S", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-03-03": [
            AlgorithmOption(id: "lib-zbls-03-03-a1", label: "Shortest · Easy", algorithm: "R U' R' F' r U' r' F2", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-03-04": [
            AlgorithmOption(id: "lib-zbls-03-04-a1", label: "Shortest · Easy", algorithm: "U R2 D r' U' r D' R2", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-03-05": [
            AlgorithmOption(id: "lib-zbls-03-05-a1", label: "Shortest · Easy", algorithm: "F' r U' r' F2 R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-03-06": [
            AlgorithmOption(id: "lib-zbls-03-06-a1", label: "Shortest · Easy", algorithm: "U2 R' D' r U' r' D R2 U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-03-07": [
            AlgorithmOption(id: "lib-zbls-03-07-a1", label: "Shortest · Easy", algorithm: "U' R' F R U R U' R2 F' R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-03-08": [
            AlgorithmOption(id: "lib-zbls-03-08-a1", label: "Shortest · Easy", algorithm: "R' F R2 U' M' U2 r' U' F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-04-01": [
            AlgorithmOption(id: "lib-zbls-04-01-a1", label: "Shortest · Easy", algorithm: "R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-04-02": [
            AlgorithmOption(id: "lib-zbls-04-02-a1", label: "Shortest · Easy", algorithm: "S' R U R' S", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-04-02-a2", label: "Fast Alt", algorithm: "R U y R U R' U' F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-04-02-a3", label: "Balanced", algorithm: "R U R' U' F R U R' U' F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-04-03": [
            AlgorithmOption(id: "lib-zbls-04-03-a1", label: "Shortest · Easy", algorithm: "U M U' R U R' M'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-04-03-a2", label: "Fast Alt", algorithm: "R U R' F R U R' U' F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-04-04": [
            AlgorithmOption(id: "lib-zbls-04-04-a1", label: "Shortest · Easy", algorithm: "U F U R U' R2 F' R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-04-04-a2", label: "Fast Alt", algorithm: "R U R' U' r' U2 R U R' U r", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-04-05": [
            AlgorithmOption(id: "lib-zbls-04-05-a1", label: "Shortest · Easy", algorithm: "U' F' U2 F U R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-04-05-a2", label: "Fast Alt", algorithm: "R U R' F U R U' R' F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-04-06": [
            AlgorithmOption(id: "lib-zbls-04-06-a1", label: "Shortest · Easy", algorithm: "R U' R' F2 r U r' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-04-06-a2", label: "Fast Alt", algorithm: "R U' R2 F R F' R U2 R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-04-07": [
            AlgorithmOption(id: "lib-zbls-04-07-a1", label: "Shortest · Easy", algorithm: "R U' R' U2 R' F R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-04-07-a2", label: "Fast Alt", algorithm: "U2 r U' r' U' r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-04-08": [
            AlgorithmOption(id: "lib-zbls-04-08-a1", label: "Shortest · Easy", algorithm: "R' D' r U' r' D R2 U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-05-01": [
            AlgorithmOption(id: "lib-zbls-05-01-a1", label: "Shortest · Easy", algorithm: "U' R U R' U2 R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-05-02": [
            AlgorithmOption(id: "lib-zbls-05-02-a1", label: "Shortest · Easy", algorithm: "U' R U R' U R' F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-05-03": [
            AlgorithmOption(id: "lib-zbls-05-03-a1", label: "Shortest · Easy", algorithm: "R U' R B2 r' U' r B' R2", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-05-03-a2", label: "Fast Alt", algorithm: "U2 R U' R' U2 R U' R' U R' F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-05-04": [
            AlgorithmOption(id: "lib-zbls-05-04-a1", label: "Shortest · Easy", algorithm: "U' r U R' U' R2 r' U2 R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-05-05": [
            AlgorithmOption(id: "lib-zbls-05-05-a1", label: "Shortest · Easy", algorithm: "y' U r' U R U' R' U' r", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-05-05-a2", label: "Fast Alt", algorithm: "r U' r' U' r U r' F' r U' r' F2", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-05-06": [
            AlgorithmOption(id: "lib-zbls-05-06-a1", label: "Shortest · Easy", algorithm: "U' F R U R' U' F' R U2 R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-05-06-a2", label: "Fast Alt", algorithm: "U R U' R' U' R' F R F' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-05-07": [
            AlgorithmOption(id: "lib-zbls-05-07-a1", label: "Shortest · Easy", algorithm: "R' D' R U R' D F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-05-08": [
            AlgorithmOption(id: "lib-zbls-05-08-a1", label: "Shortest · Easy", algorithm: "U' r U' r' U2 r U r' U' R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-06-01": [
            AlgorithmOption(id: "lib-zbls-06-01-a1", label: "Shortest · Easy", algorithm: "y F2 R U R' U' F2", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-06-02": [
            AlgorithmOption(id: "lib-zbls-06-02-a1", label: "Shortest · Easy", algorithm: "y U L' U' L U' L F' L' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-06-02-a2", label: "Fast Alt", algorithm: "F R U' R' U' R U R' F2 U F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-06-03": [
            AlgorithmOption(id: "lib-zbls-06-03-a1", label: "Shortest · Easy", algorithm: "U2 R' F' U' F U R2 U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-06-03-a2", label: "Fast Alt", algorithm: "R U R' U' R U R' U' F' U' F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-06-04": [
            AlgorithmOption(id: "lib-zbls-06-04-a1", label: "Shortest · Easy", algorithm: "R2 D r' U' r D' R' U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-06-04-a2", label: "Fast Alt", algorithm: "U' R' F R F' R U2 R2 F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-06-05": [
            AlgorithmOption(id: "lib-zbls-06-05-a1", label: "Shortest · Easy", algorithm: "U' r U' R' U R U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-06-06": [
            AlgorithmOption(id: "lib-zbls-06-06-a1", label: "Shortest · Easy", algorithm: "U2 F' L' U' L U2 F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-06-06-a2", label: "Fast Alt", algorithm: "U2 y' R' F' U' F U2 R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-06-06-a3", label: "Balanced", algorithm: "U' R' F2 R U' F U' R U2 R' F2", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-06-06-a4", label: "Alt 4", algorithm: "U R U R2 F R F' r U' r' U' r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-06-07": [
            AlgorithmOption(id: "lib-zbls-06-07-a1", label: "Shortest · Easy", algorithm: "R' D' F r U2 r' F D R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-06-08": [
            AlgorithmOption(id: "lib-zbls-06-08-a1", label: "Shortest · Easy", algorithm: "U M' U M U2 r U R' U M", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-06-08-a2", label: "Fast Alt", algorithm: "U R U' R' d' L' U L2 F' L' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-06-08-a3", label: "Balanced", algorithm: "U R U R D r' U' r D' R2 U' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-07-01": [
            AlgorithmOption(id: "lib-zbls-07-01-a1", label: "Shortest · Easy", algorithm: "U' R U2 R' U2 R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-07-02": [
            AlgorithmOption(id: "lib-zbls-07-02-a1", label: "Shortest · Easy", algorithm: "U' R U2 R' U R' F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-07-03": [
            AlgorithmOption(id: "lib-zbls-07-03-a1", label: "Shortest · Easy", algorithm: "R U R' U R U' R2 F R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-07-03-a2", label: "Fast Alt", algorithm: "U R' F R F' R U' R' U R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-07-04": [
            AlgorithmOption(id: "lib-zbls-07-04-a1", label: "Shortest · Easy", algorithm: "r' F' R2 U R' U2 R U' R2 F r", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-07-04-a2", label: "Fast Alt", algorithm: "F R' F' R U2 R U' R' U R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-07-05": [
            AlgorithmOption(id: "lib-zbls-07-05-a1", label: "Shortest · Easy", algorithm: "R' D' R U2 R' D F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-07-06": [
            AlgorithmOption(id: "lib-zbls-07-06-a1", label: "Shortest · Easy", algorithm: "U' R B r' U r B2 U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-07-06-a2", label: "Fast Alt", algorithm: "U R U' R' U R' F R F' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-07-07": [
            AlgorithmOption(id: "lib-zbls-07-07-a1", label: "Shortest · Easy", algorithm: "R' D' r U2 r' D F R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-07-07-a2", label: "Fast Alt", algorithm: "y' R2 F R F' U R U2 R' U R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-07-07-a3", label: "Balanced", algorithm: "F2 r U r' F R U R' U2 R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-07-08": [
            AlgorithmOption(id: "lib-zbls-07-08-a1", label: "Shortest · Easy", algorithm: "M' U' M U2 r U' r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-08-01": [
            AlgorithmOption(id: "lib-zbls-08-01-a1", label: "Shortest · Easy", algorithm: "y' U R' U2 R U2 R' U R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-08-02": [
            AlgorithmOption(id: "lib-zbls-08-02-a1", label: "Shortest · Easy", algorithm: "r' U2 R2 U R2 F' U F r", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-08-02-a2", label: "Fast Alt", algorithm: "U y L' U2 L U' L F' L' F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-08-03": [
            AlgorithmOption(id: "lib-zbls-08-03-a1", label: "Shortest · Easy", algorithm: "B' R' U' R2 U R' B", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-08-03-a2", label: "Fast Alt", algorithm: "U2 R U' R' F' U' F U' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-08-04": [
            AlgorithmOption(id: "lib-zbls-08-04-a1", label: "Shortest · Easy", algorithm: "x' R2 U' R' U F' l' U R' F R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-08-04-a2", label: "Fast Alt", algorithm: "F R' F' R U' R U R' U' F' U' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-08-04-a3", label: "Balanced", algorithm: "R2 D R' U' R r' U' r D' R' U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-08-05": [
            AlgorithmOption(id: "lib-zbls-08-05-a1", label: "Shortest · Easy", algorithm: "r' U2 R2 U R2 U r", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-08-05-a2", label: "Fast Alt", algorithm: "U2 r' D' r U r' D r2 U' R' U R U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-08-06": [
            AlgorithmOption(id: "lib-zbls-08-06-a1", label: "Shortest · Easy", algorithm: "U' r' F' r U r U' r2 F2 r F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-08-06-a2", label: "Fast Alt", algorithm: "r' U2 R U R' U r2 U' R' U' R U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-08-07": [
            AlgorithmOption(id: "lib-zbls-08-07-a1", label: "Shortest · Easy", algorithm: "r' U2 R2 U R' U' R' U2 r", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-08-07-a2", label: "Fast Alt", algorithm: "R l U' R' U F' l' U2 R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-08-07-a3", label: "Balanced", algorithm: "U R U' R' d R' U R U' R' U R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-08-08": [
            AlgorithmOption(id: "lib-zbls-08-08-a1", label: "Shortest · Easy", algorithm: "r U r' U' R U' M' U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-09-01": [
            AlgorithmOption(id: "lib-zbls-09-01-a1", label: "Shortest · Easy", algorithm: "U y' R' U' R U' R' U' R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-09-01-a2", label: "Fast Alt", algorithm: "y' U2 R' U R U R' U' R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-09-01-a3", label: "Balanced", algorithm: "R' D' R U' R' D R F' U' F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-09-02": [
            AlgorithmOption(id: "lib-zbls-09-02-a1", label: "Shortest · Easy", algorithm: "M' U R2 r' U2 M' U r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-09-02-a2", label: "Fast Alt", algorithm: "F R U R' U' F' U' R' F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-09-03": [
            AlgorithmOption(id: "lib-zbls-09-03-a1", label: "Shortest · Easy", algorithm: "F R U R' U' F' R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-09-04": [
            AlgorithmOption(id: "lib-zbls-09-04-a1", label: "Shortest · Easy", algorithm: "U r U' r' U2 r U r' R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-09-04-a2", label: "Fast Alt", algorithm: "U' r U2 r' U' r U' r' U r U2 r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-09-05": [
            AlgorithmOption(id: "lib-zbls-09-05-a1", label: "Shortest · Easy", algorithm: "U' R U' R' d R' U' R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-09-05-a2", label: "Fast Alt", algorithm: "F2 r U r' U' r' F r U' F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-09-06": [
            AlgorithmOption(id: "lib-zbls-09-06-a1", label: "Shortest · Easy", algorithm: "R' F R2 U' R' U' r U2 r' U' F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-09-07": [
            AlgorithmOption(id: "lib-zbls-09-07-a1", label: "Shortest · Easy", algorithm: "R' F R U2 r U2 r' U2 F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-09-07-a2", label: "Fast Alt", algorithm: "U r U R' U' M R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-09-08": [
            AlgorithmOption(id: "lib-zbls-09-08-a1", label: "Shortest · Easy", algorithm: "U r U r' U2 M' U M R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-09-08-a2", label: "Fast Alt", algorithm: "R' F2 R2 U' R' U' R' F' R2 U R' F2", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-09-08-a3", label: "Balanced", algorithm: "U2 R U R D r' U' r D' R' U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-09-08-a4", label: "Alt 4", algorithm: "U2 R U R' U' R' F R F' R U2 R2 F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-10-01": [
            AlgorithmOption(id: "lib-zbls-10-01-a1", label: "Shortest · Easy", algorithm: "U' R U R' U R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-10-02": [
            AlgorithmOption(id: "lib-zbls-10-02-a1", label: "Shortest · Easy", algorithm: "U F R' F' R U2 R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-10-02-a2", label: "Fast Alt", algorithm: "R U R' F' U F U R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-10-03": [
            AlgorithmOption(id: "lib-zbls-10-03-a1", label: "Shortest · Easy", algorithm: "r' D' r U r' D R r U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-10-03-a2", label: "Fast Alt", algorithm: "F R' F' R U R' F R F' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-10-04": [
            AlgorithmOption(id: "lib-zbls-10-04-a1", label: "Shortest · Easy", algorithm: "R B' R' U' R U B U2 R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-10-04-a2", label: "Fast Alt", algorithm: "U2 R U' R' U r U' r' U' r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-10-05": [
            AlgorithmOption(id: "lib-zbls-10-05-a1", label: "Shortest · Easy", algorithm: "U2 r U' R' U' R U r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-10-05-a2", label: "Fast Alt", algorithm: "R U R2 F R F' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-10-06": [
            AlgorithmOption(id: "lib-zbls-10-06-a1", label: "Shortest · Easy", algorithm: "R' F' R U R U' R' F' r U r' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-10-06-a2", label: "Fast Alt", algorithm: "U' R U R' U' r U' r' U' r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-10-07": [
            AlgorithmOption(id: "lib-zbls-10-07-a1", label: "Shortest · Easy", algorithm: "R' D2 r U' r2 D r D2 R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-10-07-a2", label: "Fast Alt", algorithm: "U' F' U' F r U' r' U' r U r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-10-07-a3", label: "Balanced", algorithm: "R' F R F' U2 R U R' U' R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-10-07-a4", label: "Alt 4", algorithm: "U' r' D' r U' r' D r2 U' r' U' r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-10-08": [
            AlgorithmOption(id: "lib-zbls-10-08-a1", label: "Shortest · Easy", algorithm: "R U' R D r' U' r D' R' U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-10-08-a2", label: "Fast Alt", algorithm: "R' D' R U M' U r' D R2 U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-10-08-a3", label: "Balanced", algorithm: "r U' r' U' r U r' U2 R' F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-11-01": [
            AlgorithmOption(id: "lib-zbls-11-01-a1", label: "Shortest · Easy", algorithm: "y' R U2 R2 U' R2 U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-11-01-a2", label: "Fast Alt", algorithm: "R U2 R' U R U R' F' U' F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-11-02": [
            AlgorithmOption(id: "lib-zbls-11-02-a1", label: "Shortest · Easy", algorithm: "F' U r' F2 r U2 F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-11-03": [
            AlgorithmOption(id: "lib-zbls-11-03-a1", label: "Shortest · Easy", algorithm: "U' R U R' U' R U' R' U' F' U' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-11-03-a2", label: "Fast Alt", algorithm: "R U' R' U R U' R2 F R F' R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-11-04": [
            AlgorithmOption(id: "lib-zbls-11-04-a1", label: "Shortest · Easy", algorithm: "r' U' R2 U' R2 U2 r F' U F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-11-04-a2", label: "Fast Alt", algorithm: "R U2 R' U' r U' r' U2 r U r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-11-04-a3", label: "Balanced", algorithm: "R U' R' U' R U' R2 F R F2 U' F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-11-05": [
            AlgorithmOption(id: "lib-zbls-11-05-a1", label: "Shortest · Easy", algorithm: "R U R' U' R U' R' F' U' F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-11-06": [
            AlgorithmOption(id: "lib-zbls-11-06-a1", label: "Shortest · Easy", algorithm: "F' L' U' L U' L' U L U' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-11-06-a2", label: "Fast Alt", algorithm: "F' U r' F' r U r' F r F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-11-06-a3", label: "Balanced", algorithm: "R' D' r U r U R U' r2 D", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-11-07": [
            AlgorithmOption(id: "lib-zbls-11-07-a1", label: "Shortest · Easy", algorithm: "U' R U2 R' U F' U' F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-11-08": [
            AlgorithmOption(id: "lib-zbls-11-08-a1", label: "Shortest · Easy", algorithm: "R U R' U2 R' F R F2 U' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-11-08-a2", label: "Fast Alt", algorithm: "R U' R' U y r' F2 r2 U' r' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-11-08-a3", label: "Balanced", algorithm: "F R' F' R U' R U' R2 F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-12-01": [
            AlgorithmOption(id: "lib-zbls-12-01-a1", label: "Shortest · Easy", algorithm: "R U' R' U R U' R' U2 R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-12-02": [
            AlgorithmOption(id: "lib-zbls-12-02-a1", label: "Shortest · Easy", algorithm: "R d' R U2 R' U2 F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-12-03": [
            AlgorithmOption(id: "lib-zbls-12-03-a1", label: "Shortest · Easy", algorithm: "R U' r' U R U' R' U' r U2 R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-12-04": [
            AlgorithmOption(id: "lib-zbls-12-04-a1", label: "Shortest · Easy", algorithm: "R U M' U' M U2 M' U' r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-12-04-a2", label: "Fast Alt", algorithm: "U2 R' F2 r U r' F R2 U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-12-05": [
            AlgorithmOption(id: "lib-zbls-12-05-a1", label: "Shortest · Easy", algorithm: "R U' R' U R U' R' U R' F R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-12-05-a2", label: "Fast Alt", algorithm: "U r U' R' U' R U r' U' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-12-06": [
            AlgorithmOption(id: "lib-zbls-12-06-a1", label: "Shortest · Easy", algorithm: "R U R' U R' F R F' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-12-07": [
            AlgorithmOption(id: "lib-zbls-12-07-a1", label: "Shortest · Easy", algorithm: "U F' U2 F U' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-12-08": [
            AlgorithmOption(id: "lib-zbls-12-08-a1", label: "Shortest · Easy", algorithm: "R U2 R' U' M' U' M U2 r U' r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-12-08-a2", label: "Fast Alt", algorithm: "R' D' R U2 M' U r' D R2 U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-13-01": [
            AlgorithmOption(id: "lib-zbls-13-01-a1", label: "Shortest · Easy", algorithm: "U y' R' U R U' R' U' R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-13-01-a2", label: "Fast Alt", algorithm: "R' D' R U R' D R F' U' F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-13-02": [
            AlgorithmOption(id: "lib-zbls-13-02-a1", label: "Shortest · Easy", algorithm: "R' D' r U r' D R U R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-13-02-a2", label: "Fast Alt", algorithm: "R' F R F' U' R' F R F' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-13-03": [
            AlgorithmOption(id: "lib-zbls-13-03-a1", label: "Shortest · Easy", algorithm: "R2 D R' U R D' R2 F' U' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-13-03-a2", label: "Fast Alt", algorithm: "U R U' R' U R U' R' U' y' R' U R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-13-04": [
            AlgorithmOption(id: "lib-zbls-13-04-a1", label: "Shortest · Easy", algorithm: "M' U' R U' r' U2 r U' r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-13-05": [
            AlgorithmOption(id: "lib-zbls-13-05-a1", label: "Shortest · Easy", algorithm: "M' U' R U R' U2 R U' r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-13-05-a2", label: "Fast Alt", algorithm: "R U R' U R U' R' F' U' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-13-05-a3", label: "Balanced", algorithm: "R U' R' U R' F R F' R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-13-06": [
            AlgorithmOption(id: "lib-zbls-13-06-a1", label: "Shortest · Easy", algorithm: "R' F R U2 r U' r' U2 F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-13-06-a2", label: "Fast Alt", algorithm: "U2 r U2 r' U' r U r' U r U2 r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-13-07": [
            AlgorithmOption(id: "lib-zbls-13-07-a1", label: "Shortest · Easy", algorithm: "R' F' r U R U2 r' F2", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-13-08": [
            AlgorithmOption(id: "lib-zbls-13-08-a1", label: "Shortest · Easy", algorithm: "U2 R U R D r' U r D' R' U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-14-01": [
            AlgorithmOption(id: "lib-zbls-14-01-a1", label: "Shortest · Easy", algorithm: "U' R U' R' U R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-14-02": [
            AlgorithmOption(id: "lib-zbls-14-02-a1", label: "Shortest · Easy", algorithm: "R U R' U' R' F R F' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-14-03": [
            AlgorithmOption(id: "lib-zbls-14-03-a1", label: "Shortest · Easy", algorithm: "r' D' r U' r' D r R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-14-03-a2", label: "Fast Alt", algorithm: "U' R' F R2 U R' U' R' F' R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-14-03-a3", label: "Balanced", algorithm: "U F R U R' D R2 U' R2 D' F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-14-04": [
            AlgorithmOption(id: "lib-zbls-14-04-a1", label: "Shortest · Easy", algorithm: "R B r' U r B2 U2 R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-14-04-a2", label: "Fast Alt", algorithm: "R U R' U' F' U' F U R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-14-04-a3", label: "Balanced", algorithm: "U2 r U R' U R U2 r' U R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-14-05": [
            AlgorithmOption(id: "lib-zbls-14-05-a1", label: "Shortest · Easy", algorithm: "M' U' R U' R' U R U R' U' M", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-14-06": [
            AlgorithmOption(id: "lib-zbls-14-06-a1", label: "Shortest · Easy", algorithm: "F' r U' r' F2 U' R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-14-06-a2", label: "Fast Alt", algorithm: "U' R U' R' U' r U' r' U' r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-14-07": [
            AlgorithmOption(id: "lib-zbls-14-07-a1", label: "Shortest · Easy", algorithm: "U2 R U R' U R U2 R2 F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-14-08": [
            AlgorithmOption(id: "lib-zbls-14-08-a1", label: "Shortest · Easy", algorithm: "U2 r U' r' U M' U2 R U r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-14-08-a2", label: "Fast Alt", algorithm: "U R2 D r' U r D' R2 U2 R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-14-08-a3", label: "Balanced", algorithm: "U2 r U' r' U2 r U r' U R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-14-08-a4", label: "Alt 4", algorithm: "R' F R F' R U' R' U R U2 R2 F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-15-01": [
            AlgorithmOption(id: "lib-zbls-15-01-a1", label: "Shortest · Easy", algorithm: "R U R' U2 R U' R' U R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-15-01-a2", label: "Fast Alt", algorithm: "R U2 R' U R U R' U R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-15-01-a3", label: "Balanced", algorithm: "R' D' R U' R' D R U R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-15-02": [
            AlgorithmOption(id: "lib-zbls-15-02-a1", label: "Shortest · Easy", algorithm: "R U R' U2 R U' R2 F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-15-03": [
            AlgorithmOption(id: "lib-zbls-15-03-a1", label: "Shortest · Easy", algorithm: "M U r U' r' U' M'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-15-03-a2", label: "Fast Alt", algorithm: "F D R U R U' R2 D' F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-15-04": [
            AlgorithmOption(id: "lib-zbls-15-04-a1", label: "Shortest · Easy", algorithm: "R U2 R2 F R F' U' R U2 R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-15-05": [
            AlgorithmOption(id: "lib-zbls-15-05-a1", label: "Shortest · Easy", algorithm: "F' U F U2 R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-15-05-a2", label: "Fast Alt", algorithm: "U R' F R F' U R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-15-06": [
            AlgorithmOption(id: "lib-zbls-15-06-a1", label: "Shortest · Easy", algorithm: "M U R U R' U' r U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-15-07": [
            AlgorithmOption(id: "lib-zbls-15-07-a1", label: "Shortest · Easy", algorithm: "R' D' R U' R' D F R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-15-07-a2", label: "Fast Alt", algorithm: "y' R2 F R F' R U2 R' U R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-15-07-a3", label: "Balanced", algorithm: "U' R' F R F' R U R' U2 R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-15-08": [
            AlgorithmOption(id: "lib-zbls-15-08-a1", label: "Shortest · Easy", algorithm: "l U r U' r2 F r U2 l'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-15-08-a2", label: "Fast Alt", algorithm: "r' U' R U M' U' R' F U R U' F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-15-08-a3", label: "Balanced", algorithm: "U R U' R D r' U r D' R' U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-16-01": [
            AlgorithmOption(id: "lib-zbls-16-01-a1", label: "Shortest · Easy", algorithm: "F' U R U R' U R U2 R' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-16-01-a2", label: "Fast Alt", algorithm: "U M' U R U' r' U' R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-16-01-a3", label: "Balanced", algorithm: "r U r' U r U2 r' U' r U' r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-16-01-a4", label: "Alt 4", algorithm: "U F R' F' R2 U' R' U R' F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-16-02": [
            AlgorithmOption(id: "lib-zbls-16-02-a1", label: "Shortest · Easy", algorithm: "r U' r' U l' U2 R U' R' U2 l", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-16-02-a2", label: "Fast Alt", algorithm: "U2 r' F' r U' r' F2 r2 U' r' U2 r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-16-03": [
            AlgorithmOption(id: "lib-zbls-16-03-a1", label: "Shortest · Easy", algorithm: "R U R' U2 R U' R' U' F' U F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-16-04": [
            AlgorithmOption(id: "lib-zbls-16-04-a1", label: "Shortest · Easy", algorithm: "U2 R' D' r U' M U' R' D R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-16-04-a2", label: "Fast Alt", algorithm: "U r U' r' U2 r U r' U' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-16-05": [
            AlgorithmOption(id: "lib-zbls-16-05-a1", label: "Shortest · Easy", algorithm: "R U' R' U2 F' U' F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-16-06": [
            AlgorithmOption(id: "lib-zbls-16-06-a1", label: "Shortest · Easy", algorithm: "F' U R U R' U' R' F2 R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-16-06-a2", label: "Fast Alt", algorithm: "U2 R U R' r U' r' U2 r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-16-07": [
            AlgorithmOption(id: "lib-zbls-16-07-a1", label: "Shortest · Easy", algorithm: "l R U' R' U l' U2 R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-16-07-a2", label: "Fast Alt", algorithm: "U F U R U' R' F' R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-16-07-a3", label: "Balanced", algorithm: "R' D' R U R' D R F R' F' R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-16-08": [
            AlgorithmOption(id: "lib-zbls-16-08-a1", label: "Shortest · Easy", algorithm: "U R U2 R' F' L' U2 L F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-16-08-a2", label: "Fast Alt", algorithm: "U' r U' R' U' M U2 r U r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-16-08-a3", label: "Balanced", algorithm: "U R U2 R' r U' r' U2 r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-17-01": [
            AlgorithmOption(id: "lib-zbls-17-01-a1", label: "Shortest · Easy", algorithm: "R U2 R' U' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-17-02": [
            AlgorithmOption(id: "lib-zbls-17-02-a1", label: "Shortest · Easy", algorithm: "U' F R U R' U' F2 r U' r' F2", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-17-02-a2", label: "Fast Alt", algorithm: "U' R U2 R' U' F' U' F R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-17-02-a3", label: "Balanced", algorithm: "R U' R' U' F R' F' R U2 R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-17-02-a4", label: "Alt 4", algorithm: "U R U2 R' U' R U R' U R' F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-17-03": [
            AlgorithmOption(id: "lib-zbls-17-03-a1", label: "Shortest · Easy", algorithm: "F' U' F U R U' R' U R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-17-03-a2", label: "Fast Alt", algorithm: "R U2 R' U r U' r' U' r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-17-04": [
            AlgorithmOption(id: "lib-zbls-17-04-a1", label: "Shortest · Easy", algorithm: "R U2 R' F U R U' R2 F' R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-17-05": [
            AlgorithmOption(id: "lib-zbls-17-05-a1", label: "Shortest · Easy", algorithm: "R U R' U' F R' F' R2 U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-17-06": [
            AlgorithmOption(id: "lib-zbls-17-06-a1", label: "Shortest · Easy", algorithm: "R U' M' U' R' U' R U r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-17-06-a2", label: "Fast Alt", algorithm: "R U' R' r U' R' U' R U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-17-07": [
            AlgorithmOption(id: "lib-zbls-17-07-a1", label: "Shortest · Easy", algorithm: "B' R U' R U R' U' R2 U B", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-17-07-a2", label: "Fast Alt", algorithm: "F' U2 F R U R' U2 R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-17-07-a3", label: "Balanced", algorithm: "R U l' U R' U' R U R' U' l", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-17-07-a4", label: "Alt 4", algorithm: "y' M U' R' U2 R U' R' U R U2 M'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-17-08": [
            AlgorithmOption(id: "lib-zbls-17-08-a1", label: "Shortest · Easy", algorithm: "F' r U' r' F2 R U2 R2 F R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-17-08-a2", label: "Fast Alt", algorithm: "r' D' r U2 r' D r2 U' R' U2 R U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-18-01": [
            AlgorithmOption(id: "lib-zbls-18-01-a1", label: "Shortest · Easy", algorithm: "y' R' U2 R U R' U' R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-18-01-a2", label: "Fast Alt", algorithm: "R' F R F' R U' R' U R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-18-02": [
            AlgorithmOption(id: "lib-zbls-18-02-a1", label: "Shortest · Easy", algorithm: "M' U2 r' F2 R U2 r U' r' U2 F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-18-02-a2", label: "Fast Alt", algorithm: "U' R2 D' r U' r' D r U R2 U' r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-18-02-a3", label: "Balanced", algorithm: "r U R' U R U r' U M' U2 R U r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-18-02-a4", label: "Alt 4", algorithm: "R U2 R' r U r' U2 r U R' U R r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-18-02-a5", label: "Alt 5", algorithm: "R' D' R U2 R' D R r U' r' U2 r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-18-03": [
            AlgorithmOption(id: "lib-zbls-18-03-a1", label: "Shortest · Easy", algorithm: "R U' R' F' U' F U R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-18-03-a2", label: "Fast Alt", algorithm: "R U R' d' L' U L U' L' U L", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-18-04": [
            AlgorithmOption(id: "lib-zbls-18-04-a1", label: "Shortest · Easy", algorithm: "R' D R2 U2 r' U2 R U r D' R2", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-18-04-a2", label: "Fast Alt", algorithm: "R U' R2 F R F' r U' r' U' r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-18-05": [
            AlgorithmOption(id: "lib-zbls-18-05-a1", label: "Shortest · Easy", algorithm: "R U' R' F' U F U R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-18-05-a2", label: "Fast Alt", algorithm: "U R U' R2 F R F' U R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-18-05-a3", label: "Balanced", algorithm: "U R' F R F' R U' R' U F' U' F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-18-06": [
            AlgorithmOption(id: "lib-zbls-18-06-a1", label: "Shortest · Easy", algorithm: "R U R' F' L' U2 L U' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-18-06-a2", label: "Fast Alt", algorithm: "R U R' d' r' F r2 U' r' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-18-06-a3", label: "Balanced", algorithm: "U F2 r U r' U F R U2 R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-18-06-a4", label: "Alt 4", algorithm: "R U' R D r' U' r D' R2 U' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-18-07": [
            AlgorithmOption(id: "lib-zbls-18-07-a1", label: "Shortest · Easy", algorithm: "R U R' U' R U2 R' F' U2 F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-18-07-a2", label: "Fast Alt", algorithm: "R' F R F' R U' R2 F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-18-08": [
            AlgorithmOption(id: "lib-zbls-18-08-a1", label: "Shortest · Easy", algorithm: "F R U R' U' F' R U2 R2 F R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-18-08-a2", label: "Fast Alt", algorithm: "F R' F' R2 U' R' U R U2 R2 F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-19-01": [
            AlgorithmOption(id: "lib-zbls-19-01-a1", label: "Shortest · Easy", algorithm: "U R U2 R' U R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-19-02": [
            AlgorithmOption(id: "lib-zbls-19-02-a1", label: "Shortest · Easy", algorithm: "F R' F' R2 U2 R' U2 R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-19-02-a2", label: "Fast Alt", algorithm: "U F R' F' R r U' R' U R U r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-19-02-a3", label: "Balanced", algorithm: "U' l R U' R' U x U' R' U2 R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-19-03": [
            AlgorithmOption(id: "lib-zbls-19-03-a1", label: "Shortest · Easy", algorithm: "R' U R U' R2 F R2 U R' U' R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-19-03-a2", label: "Fast Alt", algorithm: "U' R U' R' U r U' R' U2 R U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-19-04": [
            AlgorithmOption(id: "lib-zbls-19-04-a1", label: "Shortest · Easy", algorithm: "U F R U R' U' F' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-19-05": [
            AlgorithmOption(id: "lib-zbls-19-05-a1", label: "Shortest · Easy", algorithm: "U R U2 r' U R U' R' U' M'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-19-05-a2", label: "Fast Alt", algorithm: "F' U R U R' U' R' F R2 U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-19-05-a3", label: "Balanced", algorithm: "U R' F R F' R U' R' U2 R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-19-06": [
            AlgorithmOption(id: "lib-zbls-19-06-a1", label: "Shortest · Easy", algorithm: "U R U2 R2 F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-19-07": [
            AlgorithmOption(id: "lib-zbls-19-07-a1", label: "Shortest · Easy", algorithm: "F' U' F U2 R U' R' U R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-19-07-a2", label: "Fast Alt", algorithm: "U' r U' R' U' R U r' U R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-19-07-a3", label: "Balanced", algorithm: "U R U2 R' U R U R' U2 R' F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-19-08": [
            AlgorithmOption(id: "lib-zbls-19-08-a1", label: "Shortest · Easy", algorithm: "U2 R U R2 r U' M U2 r U' r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-19-08-a2", label: "Fast Alt", algorithm: "R' U' F' U F2 R2 U R' U' R' F' R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-20-01": [
            AlgorithmOption(id: "lib-zbls-20-01-a1", label: "Shortest · Easy", algorithm: "y' U' R' U2 R U' R' U R y", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-20-02": [
            AlgorithmOption(id: "lib-zbls-20-02-a1", label: "Shortest · Easy", algorithm: "R' F2 R U' F U R' F2 R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-20-03": [
            AlgorithmOption(id: "lib-zbls-20-03-a1", label: "Shortest · Easy", algorithm: "R' U' R' F R F' U R2 U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-20-03-a2", label: "Fast Alt", algorithm: "U2 R U' R' U F' r U' r' F2", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-20-03-a3", label: "Balanced", algorithm: "x R' U R U' R' U R U2 x' U' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-20-03-a4", label: "Alt 4", algorithm: "U2 r U' R' U R U r' F' U' F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-20-04": [
            AlgorithmOption(id: "lib-zbls-20-04-a1", label: "Shortest · Easy", algorithm: "F D R2 U' R' U2 R U R2 D' F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-20-04-a2", label: "Fast Alt", algorithm: "U' R U' r' U r U2 r' U' r U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-20-04-a3", label: "Balanced", algorithm: "r' D' r U r' D r2 U' r' U2 r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-20-05": [
            AlgorithmOption(id: "lib-zbls-20-05-a1", label: "Shortest · Easy", algorithm: "R' F2 r U2 R U' r2 F r F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-20-05-a2", label: "Fast Alt", algorithm: "U' R U' R' U R U' R' d R' U R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-20-06": [
            AlgorithmOption(id: "lib-zbls-20-06-a1", label: "Shortest · Easy", algorithm: "U' F' U' r U' r' F2", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-20-06-a2", label: "Fast Alt", algorithm: "y U' L' U2 L2 F' L' F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-20-07": [
            AlgorithmOption(id: "lib-zbls-20-07-a1", label: "Shortest · Easy", algorithm: "U' R U' R2 F R F' R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-20-08": [
            AlgorithmOption(id: "lib-zbls-20-08-a1", label: "Shortest · Easy", algorithm: "U R U' R2 F R F2 U' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-20-08-a2", label: "Fast Alt", algorithm: "U' R U' R2 F R F' U' R' F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-21-01": [
            AlgorithmOption(id: "lib-zbls-21-01-a1", label: "Shortest · Easy", algorithm: "U2 R U R' U R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-21-02": [
            AlgorithmOption(id: "lib-zbls-21-02-a1", label: "Shortest · Easy", algorithm: "r U' R' U2 R U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-21-03": [
            AlgorithmOption(id: "lib-zbls-21-03-a1", label: "Shortest · Easy", algorithm: "U2 F' U' F R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-21-03-a2", label: "Fast Alt", algorithm: "U R' F R F' U' R U2 R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-21-04": [
            AlgorithmOption(id: "lib-zbls-21-04-a1", label: "Shortest · Easy", algorithm: "U2 F R U R' U' F' U' R U2 R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-21-05": [
            AlgorithmOption(id: "lib-zbls-21-05-a1", label: "Shortest · Easy", algorithm: "U2 R B' R B R2", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-21-05-a2", label: "Fast Alt", algorithm: "U2 R U R2 F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-21-06": [
            AlgorithmOption(id: "lib-zbls-21-06-a1", label: "Shortest · Easy", algorithm: "r' U2 R' U R2 U' R U2 r", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-21-06-a2", label: "Fast Alt", algorithm: "U2 R U r' U R U' R' U' M'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-21-06-a3", label: "Balanced", algorithm: "U F R' F' R2 U' R' U R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-21-07": [
            AlgorithmOption(id: "lib-zbls-21-07-a1", label: "Shortest · Easy", algorithm: "R U R' U' F' U F R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-21-07-a2", label: "Fast Alt", algorithm: "U2 F' r U R' U' r' F2 R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-21-07-a3", label: "Balanced", algorithm: "U R U' R' U2 R U' R2 F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-21-08": [
            AlgorithmOption(id: "lib-zbls-21-08-a1", label: "Shortest · Easy", algorithm: "U2 F' r' F2 r2 U' r' F2", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-21-08-a2", label: "Fast Alt", algorithm: "U R' F R F2 U' F R U2 R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-22-01": [
            AlgorithmOption(id: "lib-zbls-22-01-a1", label: "Shortest · Easy", algorithm: "y' R' U R U2 R' U' R y", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-22-01-a2", label: "Fast Alt", algorithm: "U2 R' F R F' R U R' U R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-22-02": [
            AlgorithmOption(id: "lib-zbls-22-02-a1", label: "Shortest · Easy", algorithm: "F' L' U2 L F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-22-02-a2", label: "Fast Alt", algorithm: "r U' r' U2 r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-22-03": [
            AlgorithmOption(id: "lib-zbls-22-03-a1", label: "Shortest · Easy", algorithm: "y' R' F' U F U R y", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-22-03-a2", label: "Fast Alt", algorithm: "U2 R U R' F' U' F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-22-04": [
            AlgorithmOption(id: "lib-zbls-22-04-a1", label: "Shortest · Easy", algorithm: "U2 R' F R F2 U' F R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-22-05": [
            AlgorithmOption(id: "lib-zbls-22-05-a1", label: "Shortest · Easy", algorithm: "U2 F' r U' r' F2", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-22-06": [
            AlgorithmOption(id: "lib-zbls-22-06-a1", label: "Shortest · Easy", algorithm: "r U' r' U2 y' R U R U' R' y", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-22-06-a2", label: "Fast Alt", algorithm: "U2 R' F R F' R U R2 F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-22-07": [
            AlgorithmOption(id: "lib-zbls-22-07-a1", label: "Shortest · Easy", algorithm: "R2 U2 R2 F R F' R U2 R2", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-22-07-a2", label: "Fast Alt", algorithm: "U R U' R' U' R U' R' y' R' U' R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-22-08": [
            AlgorithmOption(id: "lib-zbls-22-08-a1", label: "Shortest · Easy", algorithm: "M' U R U' r' F2 r U r' U2 F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-22-08-a2", label: "Fast Alt", algorithm: "U' R U2 r' U r U2 r' U' r U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-22-08-a3", label: "Balanced", algorithm: "U' F R' F' R U2 r U' r' U r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-23-01": [
            AlgorithmOption(id: "lib-zbls-23-01-a1", label: "Shortest · Easy", algorithm: "U2 R2 U2 R' U' R U' R2", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-23-01-a2", label: "Fast Alt", algorithm: "R U' R2 D' R U2 R' D R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-23-02": [
            AlgorithmOption(id: "lib-zbls-23-02-a1", label: "Shortest · Easy", algorithm: "R U R' F' U F R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-23-02-a2", label: "Fast Alt", algorithm: "U F R' F' R U R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-23-03": [
            AlgorithmOption(id: "lib-zbls-23-03-a1", label: "Shortest · Easy", algorithm: "U2 R U2 R' U' R U' R2 F R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-23-03-a2", label: "Fast Alt", algorithm: "U2 R U R' U' R U' R' U R' F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-23-04": [
            AlgorithmOption(id: "lib-zbls-23-04-a1", label: "Shortest · Easy", algorithm: "R U2 R' F' U F U' R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-23-04-a2", label: "Fast Alt", algorithm: "R U2 R' U r U' R' U' R U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-23-05": [
            AlgorithmOption(id: "lib-zbls-23-05-a1", label: "Shortest · Easy", algorithm: "F' U' F U' R U' R' U R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-23-05-a2", label: "Fast Alt", algorithm: "U R U' R' U' R U' R2 F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-23-06": [
            AlgorithmOption(id: "lib-zbls-23-06-a1", label: "Shortest · Easy", algorithm: "M U2 R U R' U r U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-23-06-a2", label: "Fast Alt", algorithm: "U2 r U' r' U r U r' U R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-23-07": [
            AlgorithmOption(id: "lib-zbls-23-07-a1", label: "Shortest · Easy", algorithm: "F U R U' R' F' U' F' U' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-23-07-a2", label: "Fast Alt", algorithm: "U R' F R F' R U R' U2 R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-23-08": [
            AlgorithmOption(id: "lib-zbls-23-08-a1", label: "Shortest · Easy", algorithm: "U F R' F' R2 r' U R U R' U' M'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-23-08-a2", label: "Fast Alt", algorithm: "U' F2 r U r' U' r' F' r2 U' r' F2", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-23-08-a3", label: "Balanced", algorithm: "U' R' F R F' U2 R U' R' U R' F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-24-01": [
            AlgorithmOption(id: "lib-zbls-24-01-a1", label: "Shortest · Easy", algorithm: "U' R U R2 F R F' R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-24-02": [
            AlgorithmOption(id: "lib-zbls-24-02-a1", label: "Shortest · Easy", algorithm: "F U R U' R' F2 U' F R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-24-02-a2", label: "Fast Alt", algorithm: "U' R U' R' U r U' r' U2 r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-24-03": [
            AlgorithmOption(id: "lib-zbls-24-03-a1", label: "Shortest · Easy", algorithm: "R U' R' U r U' R' U R U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-24-04": [
            AlgorithmOption(id: "lib-zbls-24-04-a1", label: "Shortest · Easy", algorithm: "r U' r' U' r U r' F' U2 F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-24-04-a2", label: "Fast Alt", algorithm: "r U R' U R U r' U' r U r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-24-04-a3", label: "Balanced", algorithm: "r U' r' U' r U r2 D' r U2 r' D r", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-24-05": [
            AlgorithmOption(id: "lib-zbls-24-05-a1", label: "Shortest · Easy", algorithm: "U F' r' F r F R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-24-05-a2", label: "Fast Alt", algorithm: "R U' R2 F' U' F U R2 U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-24-05-a3", label: "Balanced", algorithm: "R U R' d R' U R U' R' U R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-24-06": [
            AlgorithmOption(id: "lib-zbls-24-06-a1", label: "Shortest · Easy", algorithm: "y' M' U2 R' U' R U' r' U R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-24-06-a2", label: "Fast Alt", algorithm: "U' R U' R' F' L' U' L U' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-24-06-a3", label: "Balanced", algorithm: "F' U' r U2 R' U' R U' r' U2 F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-24-06-a4", label: "Alt 4", algorithm: "U2 R' F R y' R U2 R U R' U R2", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-24-06-a5", label: "Alt 5", algorithm: "U' F' U r' F r U r' F r U' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-24-06-a6", label: "Alt 6", algorithm: "U r U' r' U2 r U r' R U2 R' U R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-24-07": [
            AlgorithmOption(id: "lib-zbls-24-07-a1", label: "Shortest · Easy", algorithm: "F U R U' R' F' R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-24-08": [
            AlgorithmOption(id: "lib-zbls-24-08-a1", label: "Shortest · Easy", algorithm: "R U R' U2 F' r' F2 r U' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-24-08-a2", label: "Fast Alt", algorithm: "R U' R2 D' r U M U R' D R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-24-08-a3", label: "Balanced", algorithm: "U2 R U R' U' r U2 r' U' r U' r' U r U2 r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-25-01": [
            AlgorithmOption(id: "lib-zbls-25-01-a1", label: "Shortest · Easy", algorithm: "R' F' R U R U' R' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-25-01-a2", label: "Fast Alt", algorithm: "R' U' R' U' R' U R U R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-25-01-a3", label: "Balanced", algorithm: "U' F' R U R' U' R' F R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-25-02": [
            AlgorithmOption(id: "lib-zbls-25-02-a1", label: "Shortest · Easy", algorithm: "F2 r U2 R' U' r' F2 R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-25-02-a2", label: "Fast Alt", algorithm: "r U r' U2 r U R' U2 R U' r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-25-03": [
            AlgorithmOption(id: "lib-zbls-25-03-a1", label: "Shortest · Easy", algorithm: "U' R' F R F' R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-25-03-a2", label: "Fast Alt", algorithm: "U' M' U R U' r' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-25-04": [
            AlgorithmOption(id: "lib-zbls-25-04-a1", label: "Shortest · Easy", algorithm: "r' U' R' U' R' U R U r", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-25-04-a2", label: "Fast Alt", algorithm: "U2 r U2 R' U R U' R' U2 R U' r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-25-05": [
            AlgorithmOption(id: "lib-zbls-25-05-a1", label: "Shortest · Easy", algorithm: "L D R' F R F' D' L'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-25-05-a2", label: "Fast Alt", algorithm: "U' F' U F U R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-25-06": [
            AlgorithmOption(id: "lib-zbls-25-06-a1", label: "Shortest · Easy", algorithm: "U r U r' U R U M' U r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-25-06-a2", label: "Fast Alt", algorithm: "U2 r U' r' R U' R' U' r U' r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-25-06-a3", label: "Balanced", algorithm: "U2 F' L' U' L U R U R' U' R' F R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-25-07": [
            AlgorithmOption(id: "lib-zbls-25-07-a1", label: "Shortest · Easy", algorithm: "U' F' U' F U R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-25-07-a2", label: "Fast Alt", algorithm: "R2 U R U' R' U F R2 F' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-25-08": [
            AlgorithmOption(id: "lib-zbls-25-08-a1", label: "Shortest · Easy", algorithm: "U R2 D r' U r D' R' U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-25-08-a2", label: "Fast Alt", algorithm: "r U r' U2 r U R' U' R U2 r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-26-01": [
            AlgorithmOption(id: "lib-zbls-26-01-a1", label: "Shortest · Easy", algorithm: "L E' L' U L E L'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-26-01-a2", label: "Fast Alt", algorithm: "r2 U2 R2 F R2 U2 r2 F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-26-01-a3", label: "Balanced", algorithm: "U2 L E' L' U' L E L'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-26-01-a4", label: "Alt 4", algorithm: "U2 R U' R' U' r U' R' U R U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-26-02": [
            AlgorithmOption(id: "lib-zbls-26-02-a1", label: "Shortest · Easy", algorithm: "R' D' R U M' U' r' D R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-26-02-a2", label: "Fast Alt", algorithm: "r U R' U2 R U r' U2 r U' r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-26-03": [
            AlgorithmOption(id: "lib-zbls-26-03-a1", label: "Shortest · Easy", algorithm: "U R U' M' U R' U' M", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-26-03-a2", label: "Fast Alt", algorithm: "U R U' R' F R' F' R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-26-03-a3", label: "Balanced", algorithm: "R2 U R' U' R' F R F' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-26-04": [
            AlgorithmOption(id: "lib-zbls-26-04-a1", label: "Shortest · Easy", algorithm: "R' D' R U' M' U r' D R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-26-04-a2", label: "Fast Alt", algorithm: "y' r U R U R U' R' U' r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-26-04-a3", label: "Balanced", algorithm: "r U r' U2 r U' R' U2 R U' r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-26-05": [
            AlgorithmOption(id: "lib-zbls-26-05-a1", label: "Shortest · Easy", algorithm: "U R U' R' U' F' U F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-26-06": [
            AlgorithmOption(id: "lib-zbls-26-06-a1", label: "Shortest · Easy", algorithm: "r U2 f R f' U2 r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-26-06-a2", label: "Fast Alt", algorithm: "F2 R U' R2 F R2 U R' F2", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-26-06-a3", label: "Balanced", algorithm: "U F R U' R' r U2 r' U' F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-26-06-a4", label: "Alt 4", algorithm: "R' D r2 U r' U' r U' r2 D' R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-26-06-a5", label: "Alt 5", algorithm: "R' D' r U r' D R U' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-26-07": [
            AlgorithmOption(id: "lib-zbls-26-07-a1", label: "Shortest · Easy", algorithm: "U R U R' U' y' R' U' R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-26-07-a2", label: "Fast Alt", algorithm: "F U' r U M U' R' U F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-26-08": [
            AlgorithmOption(id: "lib-zbls-26-08-a1", label: "Shortest · Easy", algorithm: "U R U R D r' U' r D' R2", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-26-08-a2", label: "Fast Alt", algorithm: "r U2 R' U R U' r' U2 r U' r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-27-01": [
            AlgorithmOption(id: "lib-zbls-27-01-a1", label: "Shortest · Easy", algorithm: "R U' R' U R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-27-02": [
            AlgorithmOption(id: "lib-zbls-27-02-a1", label: "Shortest · Easy", algorithm: "R U' R2 F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-27-03": [
            AlgorithmOption(id: "lib-zbls-27-03-a1", label: "Shortest · Easy", algorithm: "R U' R2 F R2 U R' U' F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-27-04": [
            AlgorithmOption(id: "lib-zbls-27-04-a1", label: "Shortest · Easy", algorithm: "R U' R2 U' F U R2 U' R' F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-27-04-a2", label: "Fast Alt", algorithm: "U2 r U' r' U r U r' R U2 R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-27-04-a3", label: "Balanced", algorithm: "R U' R' U R U R' U2 R' F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-27-05": [
            AlgorithmOption(id: "lib-zbls-27-05-a1", label: "Shortest · Easy", algorithm: "R' F2 r U' R U r' F2", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-27-05-a2", label: "Fast Alt", algorithm: "R' D' R U R' D R U' R' F R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-27-05-a3", label: "Balanced", algorithm: "R' D' R U' R' D R U R' F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-27-06": [
            AlgorithmOption(id: "lib-zbls-27-06-a1", label: "Shortest · Easy", algorithm: "R U' R2 U' F U R U' F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-27-06-a2", label: "Fast Alt", algorithm: "U2 R U R' U R U R2 F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-27-07": [
            AlgorithmOption(id: "lib-zbls-27-07-a1", label: "Shortest · Easy", algorithm: "R U' r' U R U' R' U' M'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-27-08": [
            AlgorithmOption(id: "lib-zbls-27-08-a1", label: "Shortest · Easy", algorithm: "R U' R' y R' F' R U2 M' U' M", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-27-08-a2", label: "Fast Alt", algorithm: "U' R U' R2 r U' M U2 r U' r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-28-01": [
            AlgorithmOption(id: "lib-zbls-28-01-a1", label: "Shortest · Easy", algorithm: "y' R' U R U' R' U R y", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-28-02": [
            AlgorithmOption(id: "lib-zbls-28-02-a1", label: "Shortest · Easy", algorithm: "F' U2 r U' r' F2", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-28-02-a2", label: "Fast Alt", algorithm: "y r' F r2 U' r' F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-28-03": [
            AlgorithmOption(id: "lib-zbls-28-03-a1", label: "Shortest · Easy", algorithm: "R U R' d R' U2 R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-28-03-a2", label: "Fast Alt", algorithm: "F U R U' R2 F' R2 U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-28-03-a3", label: "Balanced", algorithm: "R U R' r' D' r U' r' D r", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-28-04": [
            AlgorithmOption(id: "lib-zbls-28-04-a1", label: "Shortest · Easy", algorithm: "R U R' F R U R' U' F2 U' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-28-04-a2", label: "Fast Alt", algorithm: "R U2 R' U R2 D r' U r D' R2", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-28-05": [
            AlgorithmOption(id: "lib-zbls-28-05-a1", label: "Shortest · Easy", algorithm: "R U2 l U' R' U l'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-28-06": [
            AlgorithmOption(id: "lib-zbls-28-06-a1", label: "Shortest · Easy", algorithm: "y L' U L U' F R U R' F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-28-06-a2", label: "Fast Alt", algorithm: "R U2 R' U' F R U R' U' F2 U' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-28-06-a3", label: "Balanced", algorithm: "R U' R' r U' R' U' R r' U' r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-28-07": [
            AlgorithmOption(id: "lib-zbls-28-07-a1", label: "Shortest · Easy", algorithm: "R U2 R' y' R' U2 R y", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-28-07-a2", label: "Fast Alt", algorithm: "U2 R' F R F' r U' r' U2 r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-28-08": [
            AlgorithmOption(id: "lib-zbls-28-08-a1", label: "Shortest · Easy", algorithm: "R U2 R2 F R F2 U2 F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-29-01": [
            AlgorithmOption(id: "lib-zbls-29-01-a1", label: "Shortest · Easy", algorithm: "y' R' U' R U R' U' R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-29-01-a2", label: "Fast Alt", algorithm: "M' U R U' r' U R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-29-02": [
            AlgorithmOption(id: "lib-zbls-29-02-a1", label: "Shortest · Easy", algorithm: "U R' F R F2 U' F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-29-03": [
            AlgorithmOption(id: "lib-zbls-29-03-a1", label: "Shortest · Easy", algorithm: "U2 R U' R' F' U' F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-29-04": [
            AlgorithmOption(id: "lib-zbls-29-04-a1", label: "Shortest · Easy", algorithm: "F' r2 D2 r' U r D2 r' U2 r' F2", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-29-04-a2", label: "Fast Alt", algorithm: "U R2 D r' U' r D' R2 U' R U2 R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-29-05": [
            AlgorithmOption(id: "lib-zbls-29-05-a1", label: "Shortest · Easy", algorithm: "R' F R F' R' F R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-29-05-a2", label: "Fast Alt", algorithm: "x R' U R U' R' U R U' x'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-29-06": [
            AlgorithmOption(id: "lib-zbls-29-06-a1", label: "Shortest · Easy", algorithm: "U' R U R' U' r U' r' U2 r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-29-07": [
            AlgorithmOption(id: "lib-zbls-29-07-a1", label: "Shortest · Easy", algorithm: "R U' R2 D' r U' r' D F R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-29-07-a2", label: "Fast Alt", algorithm: "R' F R F' U R U R' U2 R' F R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-29-07-a3", label: "Balanced", algorithm: "U2 R U' R' U' R' F R U R U' R2 F' R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-29-08": [
            AlgorithmOption(id: "lib-zbls-29-08-a1", label: "Shortest · Easy", algorithm: "M' U' M U2 r U' R' U R U' r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-30-01": [
            AlgorithmOption(id: "lib-zbls-30-01-a1", label: "Shortest · Easy", algorithm: "R U R' U' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-30-02": [
            AlgorithmOption(id: "lib-zbls-30-02-a1", label: "Shortest · Easy", algorithm: "U' F R' F' R2 U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-30-03": [
            AlgorithmOption(id: "lib-zbls-30-03-a1", label: "Shortest · Easy", algorithm: "U2 F' U F R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-30-03-a2", label: "Fast Alt", algorithm: "R U R' F U R U' R2 F' R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-30-04": [
            AlgorithmOption(id: "lib-zbls-30-04-a1", label: "Shortest · Easy", algorithm: "R U r' U' R U R2 r", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-30-05": [
            AlgorithmOption(id: "lib-zbls-30-05-a1", label: "Shortest · Easy", algorithm: "x U R' U' R U R' U' l", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-30-06": [
            AlgorithmOption(id: "lib-zbls-30-06-a1", label: "Shortest · Easy", algorithm: "R U R' U r U' r' U' r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-30-07": [
            AlgorithmOption(id: "lib-zbls-30-07-a1", label: "Shortest · Easy", algorithm: "U2 R' F R F' R U' R' U2 R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-30-08": [
            AlgorithmOption(id: "lib-zbls-30-08-a1", label: "Shortest · Easy", algorithm: "U' F' U2 r' F r2 U' r' F2", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-30-08-a2", label: "Fast Alt", algorithm: "r U R' U' R U r' U2 M' U M", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-30-08-a3", label: "Balanced", algorithm: "R U R' U' R' D' r U r' D R2 U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-31-01": [
            AlgorithmOption(id: "lib-zbls-31-01-a1", label: "Shortest · Easy", algorithm: "R U' R' U y' R' U R y", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-31-02": [
            AlgorithmOption(id: "lib-zbls-31-02-a1", label: "Shortest · Easy", algorithm: "r U' r' U M' U R U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-31-03": [
            AlgorithmOption(id: "lib-zbls-31-03-a1", label: "Shortest · Easy", algorithm: "U' R' F R F' R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-31-04": [
            AlgorithmOption(id: "lib-zbls-31-04-a1", label: "Shortest · Easy", algorithm: "F2 r U r' U2 F R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-31-04-a2", label: "Fast Alt", algorithm: "U' R' F R F' U' R' F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-31-05": [
            AlgorithmOption(id: "lib-zbls-31-05-a1", label: "Shortest · Easy", algorithm: "R U2 R' U' F R' F' R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-31-06": [
            AlgorithmOption(id: "lib-zbls-31-06-a1", label: "Shortest · Easy", algorithm: "R U2 R2 D' r U' r' D R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-31-07": [
            AlgorithmOption(id: "lib-zbls-31-07-a1", label: "Shortest · Easy", algorithm: "F' U F R U2 R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-31-07-a2", label: "Fast Alt", algorithm: "R' F' R U R U' R' U2 F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-31-08": [
            AlgorithmOption(id: "lib-zbls-31-08-a1", label: "Shortest · Easy", algorithm: "r U' R' U' M U' r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-32-01": [
            AlgorithmOption(id: "lib-zbls-32-01-a1", label: "Shortest · Easy", algorithm: "U R U' R' U R U' R' U R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-32-02": [
            AlgorithmOption(id: "lib-zbls-32-02-a1", label: "Shortest · Easy", algorithm: "U2 F' U r' F' r U' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-32-02-a2", label: "Fast Alt", algorithm: "U R' F R F' d R' U' R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-32-02-a3", label: "Balanced", algorithm: "U2 R' F R F2 r U' r' F2", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-32-03": [
            AlgorithmOption(id: "lib-zbls-32-03-a1", label: "Shortest · Easy", algorithm: "R U' R2 F2 r U r' F R2 U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-32-03-a2", label: "Fast Alt", algorithm: "U2 R U r' U R U R' U' r U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-32-03-a3", label: "Balanced", algorithm: "U R U' R' U R U' r' U R U' R' U' M'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-32-04": [
            AlgorithmOption(id: "lib-zbls-32-04-a1", label: "Shortest · Easy", algorithm: "U2 R U' f R f' U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-32-04-a2", label: "Fast Alt", algorithm: "U' F R' F' R U' R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-32-04-a3", label: "Balanced", algorithm: "r U' R2 U' R U' R' U2 R2 U r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-32-04-a4", label: "Alt 4", algorithm: "U' r U r' R' F R F' r U' r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-32-05": [
            AlgorithmOption(id: "lib-zbls-32-05-a1", label: "Shortest · Easy", algorithm: "U R U' R' U R U' R2 F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-32-06": [
            AlgorithmOption(id: "lib-zbls-32-06-a1", label: "Shortest · Easy", algorithm: "R U R' U F' U F R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-32-06-a2", label: "Fast Alt", algorithm: "U2 F R' F' R2 U R' U R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-32-06-a3", label: "Balanced", algorithm: "U2 R U2 R' U2 R U' R2 F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-32-07": [
            AlgorithmOption(id: "lib-zbls-32-07-a1", label: "Shortest · Easy", algorithm: "U' R U R' U' R U R2 F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-32-08": [
            AlgorithmOption(id: "lib-zbls-32-08-a1", label: "Shortest · Easy", algorithm: "r U M U2 r R2 U2 R U r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-32-08-a2", label: "Fast Alt", algorithm: "U2 r U2 r' U2 r U' r' U2 r U2 r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-32-08-a3", label: "Balanced", algorithm: "y U2 R' F2 R U2 R' F R U2 R' F2 R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-32-08-a4", label: "Alt 4", algorithm: "U2 R' F R F' U2 r U' r' U2 r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-33-01": [
            AlgorithmOption(id: "lib-zbls-33-01-a1", label: "Shortest · Easy", algorithm: "U' R U' R' U2 R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-33-02": [
            AlgorithmOption(id: "lib-zbls-33-02-a1", label: "Shortest · Easy", algorithm: "M' U' R U r' U2 r U' r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-33-02-a2", label: "Fast Alt", algorithm: "U r U' r' U r U r' R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-33-03": [
            AlgorithmOption(id: "lib-zbls-33-03-a1", label: "Shortest · Easy", algorithm: "R U M U' R' U r U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-33-04": [
            AlgorithmOption(id: "lib-zbls-33-04-a1", label: "Shortest · Easy", algorithm: "U' R U' R' U M' U R U' r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-33-05": [
            AlgorithmOption(id: "lib-zbls-33-05-a1", label: "Shortest · Easy", algorithm: "r2 D r2 U' R2 r' U r2 D' R2 r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-33-05-a2", label: "Fast Alt", algorithm: "R' F R F' R2 U R' U' R' F R F' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-33-05-a3", label: "Balanced", algorithm: "U' R U' R' U2 R U R' U2 R' F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-33-06": [
            AlgorithmOption(id: "lib-zbls-33-06-a1", label: "Shortest · Easy", algorithm: "U' F' U2 L' U2 L F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-33-06-a2", label: "Fast Alt", algorithm: "y U2 F R U2 R' U2 F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-33-06-a3", label: "Balanced", algorithm: "R U R' U' F' U' F U' R U2 R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-33-07": [
            AlgorithmOption(id: "lib-zbls-33-07-a1", label: "Shortest · Easy", algorithm: "U R U' R2 F R F' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-33-08": [
            AlgorithmOption(id: "lib-zbls-33-08-a1", label: "Shortest · Easy", algorithm: "U' F R' F' R2 U2 R2 F R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-33-08-a2", label: "Fast Alt", algorithm: "D' r U' r' F2 U R' F R F2 D", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-34-01": [
            AlgorithmOption(id: "lib-zbls-34-01-a1", label: "Shortest · Easy", algorithm: "U R' D' R U' R' D R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-34-01-a2", label: "Fast Alt", algorithm: "U' R' D' R U R' D R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-34-02": [
            AlgorithmOption(id: "lib-zbls-34-02-a1", label: "Shortest · Easy", algorithm: "y U L' U L U' L F' L' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-34-02-a2", label: "Fast Alt", algorithm: "r' D' r U2 r' U' F2 U F2 D r", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-34-03": [
            AlgorithmOption(id: "lib-zbls-34-03-a1", label: "Shortest · Easy", algorithm: "r U r' U' R U M' U' r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-34-03-a2", label: "Fast Alt", algorithm: "U' R U R' U' r U' R' U' R U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-34-04": [
            AlgorithmOption(id: "lib-zbls-34-04-a1", label: "Shortest · Easy", algorithm: "U R U M' U' r' U' r U r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-34-04-a2", label: "Fast Alt", algorithm: "F U' R2 D2 R' U' R D2 R2 U F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-34-05": [
            AlgorithmOption(id: "lib-zbls-34-05-a1", label: "Shortest · Easy", algorithm: "U R U' R' F R' F' R2 U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-34-05-a2", label: "Fast Alt", algorithm: "r U r' U R U2 R' U r U' r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-34-05-a3", label: "Balanced", algorithm: "R U' R' U' R' F R F' U R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-34-05-a4", label: "Alt 4", algorithm: "U' R U2 R' U' r U' r' U' r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-34-06": [
            AlgorithmOption(id: "lib-zbls-34-06-a1", label: "Shortest · Easy", algorithm: "R U R' U2 R' F R F' R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-34-06-a2", label: "Fast Alt", algorithm: "U2 R U' R' U r U' R' U' R U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-34-07": [
            AlgorithmOption(id: "lib-zbls-34-07-a1", label: "Shortest · Easy", algorithm: "F U R2 D2 R' U' R D2 R2 F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-34-07-a2", label: "Fast Alt", algorithm: "U R U' R' U' F' U F R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-34-07-a3", label: "Balanced", algorithm: "U r U' R' U R U r' U' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-34-08": [
            AlgorithmOption(id: "lib-zbls-34-08-a1", label: "Shortest · Easy", algorithm: "R U R D r' U r D' R' U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-34-08-a2", label: "Fast Alt", algorithm: "U r U2 r' U2 r U r' U2 r U2 r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-35-01": [
            AlgorithmOption(id: "lib-zbls-35-01-a1", label: "Shortest · Easy", algorithm: "R' D' r U' r' D F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-35-02": [
            AlgorithmOption(id: "lib-zbls-35-02-a1", label: "Shortest · Easy", algorithm: "R2 D r' U' r D' R2 U R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-35-02-a2", label: "Fast Alt", algorithm: "U2 r U' r' U R' F R F' r U2 r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-35-03": [
            AlgorithmOption(id: "lib-zbls-35-03-a1", label: "Shortest · Easy", algorithm: "U M' U R U' M U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-35-03-a2", label: "Fast Alt", algorithm: "U' R U R' d R' U' R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-35-03-a3", label: "Balanced", algorithm: "R U R2 F R F' R' F R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-35-03-a4", label: "Alt 4", algorithm: "R U R' l' U R U' R' U R U' x'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-35-04": [
            AlgorithmOption(id: "lib-zbls-35-04-a1", label: "Shortest · Easy", algorithm: "U2 R U' R D r' U' r D' R2", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-35-05": [
            AlgorithmOption(id: "lib-zbls-35-05-a1", label: "Shortest · Easy", algorithm: "U2 R U' R' U' F' U' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-35-05-a2", label: "Fast Alt", algorithm: "R U R2 F R F' U R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-35-06": [
            AlgorithmOption(id: "lib-zbls-35-06-a1", label: "Shortest · Easy", algorithm: "R' D' r U' r' D R U R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-35-07": [
            AlgorithmOption(id: "lib-zbls-35-07-a1", label: "Shortest · Easy", algorithm: "U2 R U R' F R' F' R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-35-07-a2", label: "Fast Alt", algorithm: "R2 D R' U2 R D' R2 F' U' F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-35-08": [
            AlgorithmOption(id: "lib-zbls-35-08-a1", label: "Shortest · Easy", algorithm: "U R' D' r U r' D R2 U2 R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-35-08-a2", label: "Fast Alt", algorithm: "R' F R F' U2 R' F R F' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-36-01": [
            AlgorithmOption(id: "lib-zbls-36-01-a1", label: "Shortest · Easy", algorithm: "U F' U' F U' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-36-02": [
            AlgorithmOption(id: "lib-zbls-36-02-a1", label: "Shortest · Easy", algorithm: "R2 D r' U r D' R' U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-36-03": [
            AlgorithmOption(id: "lib-zbls-36-03-a1", label: "Shortest · Easy", algorithm: "U2 F' U' F U R U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-36-03-a2", label: "Fast Alt", algorithm: "R U R' F U2 r U r' U2 F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-36-03-a3", label: "Balanced", algorithm: "R U R' U R U' R' d' r' F r", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-36-04": [
            AlgorithmOption(id: "lib-zbls-36-04-a1", label: "Shortest · Easy", algorithm: "U2 R' F R F' r U' r' U' r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-36-05": [
            AlgorithmOption(id: "lib-zbls-36-05-a1", label: "Shortest · Easy", algorithm: "U2 R' F R F' U2 R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-36-05-a2", label: "Fast Alt", algorithm: "R U R2 U' R F' R' U R F", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-36-06": [
            AlgorithmOption(id: "lib-zbls-36-06-a1", label: "Shortest · Easy", algorithm: "F' U2 r' F2 r2 U' r' F U' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-36-06-a2", label: "Fast Alt", algorithm: "R' F' r U2 r' F2 R2 U2 R' U' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-36-06-a3", label: "Balanced", algorithm: "R2 D R' U2 R r' U' r D' R' U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-36-06-a4", label: "Alt 4", algorithm: "U2 R2 D r' U' r D' R2 U' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-36-07": [
            AlgorithmOption(id: "lib-zbls-36-07-a1", label: "Shortest · Easy", algorithm: "F' U' F R U R' U' R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-36-07-a2", label: "Fast Alt", algorithm: "R U R U R' U' R' F R F' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-36-08": [
            AlgorithmOption(id: "lib-zbls-36-08-a1", label: "Shortest · Easy", algorithm: "R U M' U2 f R f' U2 r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-36-08-a2", label: "Fast Alt", algorithm: "U F' U' F2 U R U' R2 F' R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-36-08-a3", label: "Balanced", algorithm: "R' F2 D' F' D R U R U' R2 F' R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-36-08-a4", label: "Alt 4", algorithm: "R U R2 D' r U r' D R U' R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-36-08-a5", label: "Alt 5", algorithm: "R U R2 D' r U' r' D R U R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-37-01": [
            AlgorithmOption(id: "lib-zbls-37-01-a1", label: "Shortest · Easy", algorithm: "R U' R' B' R' U' R2 U R' B", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-37-01-a2", label: "Fast Alt", algorithm: "U' R' F R F' R' U2 R2 U R2 U R", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-37-01-a3", label: "Balanced", algorithm: "U R2 U R' U' R' U2 r U R U' r' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-37-01-a4", label: "Alt 4", algorithm: "U' R' F R F' R U' R' U R U' R' U2 R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-37-02": [
            AlgorithmOption(id: "lib-zbls-37-02-a1", label: "Shortest · Easy", algorithm: "R' F R F' U F' U2 F U' R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-37-02-a2", label: "Fast Alt", algorithm: "R U' R' U R' F R F2 U2 F R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-37-02-a3", label: "Balanced", algorithm: "R' F R F2 U' F U' R U R' U' R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-37-02-a4", label: "Alt 4", algorithm: "U' r U' r' R U R' U r U' r' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-38-01": [
            AlgorithmOption(id: "lib-zbls-38-01-a1", label: "Shortest · Easy", algorithm: "R2 U2 R' U' R U' R' U2 R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-38-02": [
            AlgorithmOption(id: "lib-zbls-38-02-a1", label: "Shortest · Easy", algorithm: "F R' F' R2 U2 R' U' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-38-03": [
            AlgorithmOption(id: "lib-zbls-38-03-a1", label: "Shortest · Easy", algorithm: "R' F R U R U' R2 F' R U' R U2 R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-38-03-a2", label: "Fast Alt", algorithm: "U R U' R' U' R U R' U R' F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-38-04": [
            AlgorithmOption(id: "lib-zbls-38-04-a1", label: "Shortest · Easy", algorithm: "R U2 B2 r' U' r B' R2 F R F'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-38-04-a2", label: "Fast Alt", algorithm: "M' U R U' R' U' R U' r' U2 r U' r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-38-04-a3", label: "Balanced", algorithm: "R U' R' U2 R2 D r' U' r D' R' U' R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-38-04-a4", label: "Alt 4", algorithm: "R U' R' U' r U' r' U2 r U r' R U2 R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-39-01": [
            AlgorithmOption(id: "lib-zbls-39-01-a1", label: "Shortest · Easy", algorithm: "R U2 R' U R U' R' U R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-39-02": [
            AlgorithmOption(id: "lib-zbls-39-02-a1", label: "Shortest · Easy", algorithm: "R U' R' U R U2 R2 F R F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-39-03": [
            AlgorithmOption(id: "lib-zbls-39-03-a1", label: "Shortest · Easy", algorithm: "R U2 R' U R' F R2 U R' U' R' F' R", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-39-04": [
            AlgorithmOption(id: "lib-zbls-39-04-a1", label: "Shortest · Easy", algorithm: "R U2 R' r U' r' U M' U2 R U r'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-39-04-a2", label: "Fast Alt", algorithm: "r' U' R2 U' R2 U2 r F' r' F2 r F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-39-04-a3", label: "Balanced", algorithm: "R U R D r' U r D' R2 U2 R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-40-01": [
            AlgorithmOption(id: "lib-zbls-40-01-a1", label: "Shortest · Easy", algorithm: "F2 r U r' F U2 R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-40-01-a2", label: "Fast Alt", algorithm: "U R U' R' F R U R' U' F' R U' R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-40-02": [
            AlgorithmOption(id: "lib-zbls-40-02-a1", label: "Shortest · Easy", algorithm: "r U' r' U2 r U r' R U R'", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-40-02-a2", label: "Fast Alt", algorithm: "R' F R D R U R U' R2 D' F'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-41-01": [
            AlgorithmOption(id: "lib-zbls-41-01-a1", label: "Shortest · Easy", algorithm: "R U R' U' R U' R' U2 F' U' F", source: "Alg Trainer ZBLS"),
            AlgorithmOption(id: "lib-zbls-41-01-a2", label: "Fast Alt", algorithm: "U' R U R' F U R U' R' F' R U R'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbls-41-02": [
            AlgorithmOption(id: "lib-zbls-41-02-a1", label: "Shortest · Easy", algorithm: "R U' M' U' r' U2 r U r'", source: "Alg Trainer ZBLS")
        ],
        "lib-zbll-t1-01": [
            AlgorithmOption(id: "lib-zbll-t1-01-a1", label: "Shortest · Easy", algorithm: "U r' F' r U' r' F2 r R U R' U R U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t1-01-a2", label: "Fast Alt", algorithm: "U' L' U' L U' L' U2 L R U R' U R U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t1-01-a3", label: "Balanced", algorithm: "U' R U R' U R U2 R' L' U' L U' L' U2 L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t1-01-a4", label: "Alt 4", algorithm: "U' R U R' U R U2 R' U2 R' U' R U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t1-02": [
            AlgorithmOption(id: "lib-zbll-t1-02-a1", label: "Shortest · Easy", algorithm: "x' U' R' D R U R2 U2 R D' R' U2 R2 x", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t1-02-a2", label: "Fast Alt", algorithm: "U2 R' U2 R2 U' R U' R U' R U' R' U2 R2 U R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t1-02-a3", label: "Balanced", algorithm: "R' U R U2 R' U' R U' R U R' U' R' U' R U R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t1-03": [
            AlgorithmOption(id: "lib-zbll-t1-03-a1", label: "Shortest · Easy", algorithm: "U2 R' U2 R U R' U R2 U2 R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t1-04": [
            AlgorithmOption(id: "lib-zbll-t1-04-a1", label: "Shortest · Easy", algorithm: "R U2 R' U' R U' R2 U2 R U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t1-05": [
            AlgorithmOption(id: "lib-zbll-t1-05-a1", label: "Shortest · Easy", algorithm: "R' U R U2 R' U' R U2 R' U' R U' R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t1-05-a2", label: "Fast Alt", algorithm: "U' R U R' U R U2 R' U' R U2 R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t1-06": [
            AlgorithmOption(id: "lib-zbll-t1-06-a1", label: "Shortest · Easy", algorithm: "L U' L' U2 L U L' U2 L U L' U L U' L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t1-06-a2", label: "Fast Alt", algorithm: "U L' U' L U' L' U2 L U' R' U2 R U R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t1-06-a3", label: "Balanced", algorithm: "U' R' U' R U' R' U2 R U R' U2 R U R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t1-06-a4", label: "Alt 4", algorithm: "U2 R U' R' U2 R U R' U2 R U R' U R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t1-07": [
            AlgorithmOption(id: "lib-zbll-t1-07-a1", label: "Shortest · Easy", algorithm: "R' U R2 U R' U R' U' R U' R' U' R U R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t1-08": [
            AlgorithmOption(id: "lib-zbll-t1-08-a1", label: "Shortest · Easy", algorithm: "U' R U R' U R U' R' U R' U' R2 U' R2 U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t1-09": [
            AlgorithmOption(id: "lib-zbll-t1-09-a1", label: "Shortest · Easy", algorithm: "R U2 R2 U R' U2 R2 U R U' R U' R U' R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t1-09-a2", label: "Fast Alt", algorithm: "U2 R' U2 R U R' U R U' R' U' R U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t1-10": [
            AlgorithmOption(id: "lib-zbll-t1-10-a1", label: "Shortest · Easy", algorithm: "R U2 R' U' R U' R' U R U R'U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t1-11": [
            AlgorithmOption(id: "lib-zbll-t1-11-a1", label: "Shortest · Easy", algorithm: "L' U L2 F' L' F r' F U' F U F r", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t1-11-a2", label: "Fast Alt", algorithm: "U' R' U' R2 U R2 U R2 U2 R' U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t1-12": [
            AlgorithmOption(id: "lib-zbll-t1-12-a1", label: "Shortest · Easy", algorithm: "R U' R2 F R F' R U' y R U' R' U' F'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t1-12-a2", label: "Fast Alt", algorithm: "L' U2 L R U2 R' U L' U L U R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t1-12-a3", label: "Balanced", algorithm: "U' R U R2 U' R2 U' R2 U2 R U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t2-01": [
            AlgorithmOption(id: "lib-zbll-t2-01-a1", label: "Shortest · Easy", algorithm: "R' U L U R U2 L' U2 R' U2 R U' L U2 L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t2-01-a2", label: "Fast Alt", algorithm: "U R U R' U R U R2 D' r U2 r' D R2 U R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t2-01-a3", label: "Balanced", algorithm: "U R U R' U' R' U R D R' U' R2 D' R D R2 D' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t2-01-a4", label: "Alt 4", algorithm: "U2 R U R' F' R U R' U' R' F R U' R' F R U R U' R' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t2-02": [
            AlgorithmOption(id: "lib-zbll-t2-02-a1", label: "Shortest · Easy", algorithm: "U R' U' R U' R' U' R2 D r' U2 r D' R2 U' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t2-03": [
            AlgorithmOption(id: "lib-zbll-t2-03-a1", label: "Shortest · Easy", algorithm: "U2 R U' R2 D' r U2 r' D R2 U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t2-04": [
            AlgorithmOption(id: "lib-zbll-t2-04-a1", label: "Shortest · Easy", algorithm: "R' U R2 D r' U2 r D' R2 U' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t2-04-a2", label: "Fast Alt", algorithm: "U R' U' R U R2 D' R U2 R' D R2 U' R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t2-05": [
            AlgorithmOption(id: "lib-zbll-t2-05-a1", label: "Shortest · Easy", algorithm: "R' U' R U2 R D R' U' R D' R2 U R U' R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t2-06": [
            AlgorithmOption(id: "lib-zbll-t2-06-a1", label: "Shortest · Easy", algorithm: "U' R U2 R' U' R U r' F r U2 R' r' F r", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t2-07": [
            AlgorithmOption(id: "lib-zbll-t2-07-a1", label: "Shortest · Easy", algorithm: "R' U' R U R2 D' R U2 R' D R2 U2 R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t2-08": [
            AlgorithmOption(id: "lib-zbll-t2-08-a1", label: "Shortest · Easy", algorithm: "U' R2 U' R U F' U2 R' U2 R F U' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t2-08-a2", label: "Fast Alt", algorithm: "U L' U' L R U2 L' U' L U' R' U R U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t2-08-a3", label: "Balanced", algorithm: "U R U R' U' R U R2 D' R U' R' D R U2 R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t2-09": [
            AlgorithmOption(id: "lib-zbll-t2-09-a1", label: "Shortest · Easy", algorithm: "U R' D' R U' R' D R U' R U' R' U R U' R' U' R U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t2-10": [
            AlgorithmOption(id: "lib-zbll-t2-10-a1", label: "Shortest · Easy", algorithm: "R U' R' U R U R' U' R U R' U R' D' R U R' D R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t2-11": [
            AlgorithmOption(id: "lib-zbll-t2-11-a1", label: "Shortest · Easy", algorithm: "U R U R D R' U R D' R' U L' U R' U' L", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t2-12": [
            AlgorithmOption(id: "lib-zbll-t2-12-a1", label: "Shortest · Easy", algorithm: "U' R U2 R U2 R2 U' R' B' R' U' R' U R B R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t2-12-a2", label: "Fast Alt", algorithm: "U' R' U2 R' U2 R2 U R F R U R U' R' F' R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t2-12-a3", label: "Balanced", algorithm: "U2 R2 F R U R' U' R' F' R' U' R2 U2 R U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t2-12-a4", label: "Alt 4", algorithm: "R U R' U R U' R' U R L' U L U2 R' U' L' U2 L", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t3-01": [
            AlgorithmOption(id: "lib-zbll-t3-01-a1", label: "Shortest · Easy", algorithm: "R' U L' U' R L U2 L' U' L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-01-a2", label: "Fast Alt", algorithm: "R' U R U2 L' R' U R U' L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-01-a3", label: "Balanced", algorithm: "z' U' L D' L' U D z U2 L' U' L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-01-a4", label: "Alt 4", algorithm: "R' U r U2 R2 F R F' R U2 M", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t3-02": [
            AlgorithmOption(id: "lib-zbll-t3-02-a1", label: "Shortest · Easy", algorithm: "R' U2 R U R2 F R U R U' R' F' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t3-03": [
            AlgorithmOption(id: "lib-zbll-t3-03-a1", label: "Shortest · Easy", algorithm: "R U R' U' R' U L' U2 R U' R' U2 L R2 U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-03-a2", label: "Fast Alt", algorithm: "U2 R' U' R2 U R' F' R U R' U' R' F R2 U' R' U' R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t3-04": [
            AlgorithmOption(id: "lib-zbll-t3-04-a1", label: "Shortest · Easy", algorithm: "r' U r' U2 l U' R' F2 r2 U' x", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-04-a2", label: "Fast Alt", algorithm: "U2 r U' r U2 R' F R U2 r2 F", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-04-a3", label: "Balanced", algorithm: "U' R U2 R U2 F2 R F2 L' U2 L U2 R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-04-a4", label: "Alt 4", algorithm: "U' F B' R U R' U' R' F R2 U' R' U' R U R' F2 B", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t3-05": [
            AlgorithmOption(id: "lib-zbll-t3-05-a1", label: "Shortest · Easy", algorithm: "R U R' y' R' U' R U R2 F R F' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-05-a2", label: "Fast Alt", algorithm: "U R' F R' F' R2 U' R' U' F' U' F R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-05-a3", label: "Balanced", algorithm: "U' R' U' R' D' R U R' D R U2 R U R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-05-a4", label: "Alt 4", algorithm: "R U2 R' U' R' F R2 U' R' U' R U R' F' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t3-06": [
            AlgorithmOption(id: "lib-zbll-t3-06-a1", label: "Shortest · Easy", algorithm: "L' R U R U' L U R2 U R U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-06-a2", label: "Fast Alt", algorithm: "R' U' R y R U R' U' R l U' R' U l'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-06-a3", label: "Balanced", algorithm: "U R U R2 F R F' R U' R' F' U F", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-06-a4", label: "Alt 4", algorithm: "U' R U R D R' U' R D' R' U2 R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t3-07": [
            AlgorithmOption(id: "lib-zbll-t3-07-a1", label: "Shortest · Easy", algorithm: "U L' U2 R U2 R' U2 L U R U R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t3-08": [
            AlgorithmOption(id: "lib-zbll-t3-08-a1", label: "Shortest · Easy", algorithm: "F U' R' U2 R U F' R' U' R U R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-08-a2", label: "Fast Alt", algorithm: "U2 r' F' r U r' F r2 U2 r' U F2 U' r U2 r'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-08-a3", label: "Balanced", algorithm: "R' D' R U R' D R U R U' R' U R U' R' U' R U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t3-09": [
            AlgorithmOption(id: "lib-zbll-t3-09-a1", label: "Shortest · Easy", algorithm: "U2 R' U' R U' R' U R F U' R' U2 R U F'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-09-a2", label: "Fast Alt", algorithm: "R U R' D R2 U' R2 U' R2 U2 R2 U' D' R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-09-a3", label: "Balanced", algorithm: "U2 R' U' R U' R' U R U L U2 R' U2 R U2 L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-09-a4", label: "Alt 4", algorithm: "R U' R' U R U R' U' R U R' U' R' D' R U' R' D R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t3-10": [
            AlgorithmOption(id: "lib-zbll-t3-10-a1", label: "Shortest · Easy", algorithm: "R' F R U2 M' U L' U' l y' U' R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-10-a2", label: "Fast Alt", algorithm: "R U R' U R U' R' B' U R U2 R' U' B", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-10-a3", label: "Balanced", algorithm: "R U R' U R U' R' U' L' U2 R U2 R' U2 L", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t3-11": [
            AlgorithmOption(id: "lib-zbll-t3-11-a1", label: "Shortest · Easy", algorithm: "R B L U2 L' U L U2 L2 B L B2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-11-a2", label: "Fast Alt", algorithm: "r' U2 R U R' l' U2 R U R' U2 l U r", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-11-a3", label: "Balanced", algorithm: "R2 U R U' R2 U R U2 L' R U R U' R2 r x'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t3-11-a4", label: "Alt 4", algorithm: "R' U2 R U R' U R F U R U2 R' U R U R' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t3-12": [
            AlgorithmOption(id: "lib-zbll-t3-12-a1", label: "Shortest · Easy", algorithm: "r' U' l' U2 R U' R' U2 l R U' R' U2 r", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t4-01": [
            AlgorithmOption(id: "lib-zbll-t4-01-a1", label: "Shortest · Easy", algorithm: "U' l' U2 R' D2 R U2 R' D2 R2 x'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-01-a2", label: "Fast Alt", algorithm: "U R U2 R' F2 R U2 R' U2 R' F2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-01-a3", label: "Balanced", algorithm: "z R' U' R' F' r U R2 U' r' F R' U", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-01-a4", label: "Alt 4", algorithm: "U2 R U2 R' U2 R' F' R U2 R U2 R' F", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t4-02": [
            AlgorithmOption(id: "lib-zbll-t4-02-a1", label: "Shortest · Easy", algorithm: "U' l U2 R D2 R' U2 R D2 R2 x", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-02-a2", label: "Fast Alt", algorithm: "U' L' U2 L F2 L' U2 L U2 L F2 L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-02-a3", label: "Balanced", algorithm: "R' U2 R U' R' F R U R' U' R' F' R U' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-02-a4", label: "Alt 4", algorithm: "U' R' F R F' R' F R F' R' F R F' R U R' U' R U R' U' R U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t4-03": [
            AlgorithmOption(id: "lib-zbll-t4-03-a1", label: "Shortest · Easy", algorithm: "R' U2 R' D' R U2 R' D R' U R' U R U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-03-a2", label: "Fast Alt", algorithm: "U2 R U' R U D' R U' R' D U2 R2 U' R2 U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-03-a3", label: "Balanced", algorithm: "U' R U R2 D' R U2 R' D R U2 R U R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t4-04": [
            AlgorithmOption(id: "lib-zbll-t4-04-a1", label: "Shortest · Easy", algorithm: "U' R' F2 R U' R2 F2 R2 U' R' U2 R' F2 R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-04-a2", label: "Fast Alt", algorithm: "R' U R' U' D R' U R D' U2 R2 U R2 U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-04-a3", label: "Balanced", algorithm: "U2 R U2 R D R' U2 R D' R U' R U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t4-05": [
            AlgorithmOption(id: "lib-zbll-t4-05-a1", label: "Shortest · Easy", algorithm: "R' D' R U R' D R U2 R U2 R' U R U R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-05-a2", label: "Fast Alt", algorithm: "U R U R D R' U' R D' R' U R' U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t4-06": [
            AlgorithmOption(id: "lib-zbll-t4-06-a1", label: "Shortest · Easy", algorithm: "U R' U' y' R' U l U l' U L y' R U R' U' S z'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-06-a2", label: "Fast Alt", algorithm: "U R' U' R' D' R U R' D R U' R U' R' U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-06-a3", label: "Balanced", algorithm: "U2 R D R' U' R D' R' U2 R' U2 R U' R' U' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t4-07": [
            AlgorithmOption(id: "lib-zbll-t4-07-a1", label: "Shortest · Easy", algorithm: "L' U' L U' R U2 R' U' R U2 L' U M' x'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-07-a2", label: "Fast Alt", algorithm: "x' M' U' R' U L' U' R U' R U R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-07-a3", label: "Balanced", algorithm: "R' U R2 D R' U R D' R' U R' U' R U' R' U' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-07-a4", label: "Alt 4", algorithm: "R' U2 R U R' U R U' R U R D R' U' R D' R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t4-08": [
            AlgorithmOption(id: "lib-zbll-t4-08-a1", label: "Shortest · Easy", algorithm: "U2 R U' R2 D' R U' R' D R U' R U R' U R U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t4-09": [
            AlgorithmOption(id: "lib-zbll-t4-09-a1", label: "Shortest · Easy", algorithm: "U R' U' R U' F U' R' U R U F' R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-09-a2", label: "Fast Alt", algorithm: "U R' U' R U' F U' R' U R U x' D' R' F R x", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-09-a3", label: "Balanced", algorithm: "U' L' U' L R U2 L' U L U2 R' U' L' U L", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t4-10": [
            AlgorithmOption(id: "lib-zbll-t4-10-a1", label: "Shortest · Easy", algorithm: "R' D' R U R' D R2 U R' U2 R U' R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t4-11": [
            AlgorithmOption(id: "lib-zbll-t4-11-a1", label: "Shortest · Easy", algorithm: "U2 F R U R' U' R U' R' U' R U R' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t4-12": [
            AlgorithmOption(id: "lib-zbll-t4-12-a1", label: "Shortest · Easy", algorithm: "U' R U2 x U R' U R2 U' R' U R' U2 x' U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-12-a2", label: "Fast Alt", algorithm: "U' R U2 F U R2 U' R' U R' U' R' F' U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-12-a3", label: "Balanced", algorithm: "U2 R U2 R2 U' R2 U' R' U2 R' U R L' U R' U' R L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t4-12-a4", label: "Alt 4", algorithm: "U' R U R' U2 R U' R' U2 R U' R2 F' R U R U' R' F", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t5-01": [
            AlgorithmOption(id: "lib-zbll-t5-01-a1", label: "Shortest · Easy", algorithm: "R U R D R' U' R D' R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t5-01-a2", label: "Fast Alt", algorithm: "U' r U R' U' r' F R F'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t5-01-a3", label: "Balanced", algorithm: "R' F' R U R' U' R' F R U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t5-01-a4", label: "Alt 4", algorithm: "U' R U R' U' L' U R U' R' L", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t5-02": [
            AlgorithmOption(id: "lib-zbll-t5-02-a1", label: "Shortest · Easy", algorithm: "U' R U2 R' U2 R' F R U R U' R' F'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t5-02-a2", label: "Fast Alt", algorithm: "U R' U' R U2 R' F R U R' U' R' F' R U' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t5-03": [
            AlgorithmOption(id: "lib-zbll-t5-03-a1", label: "Shortest · Easy", algorithm: "L2 F2 L' U2 L' U2 L F2 L' U L U' L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t5-03-a2", label: "Fast Alt", algorithm: "U2 R' U' R U D' R U' R U R U' R2 D", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t5-03-a3", label: "Balanced", algorithm: "U2 R2 B2 R' U2 R' U2 R B2 R' U R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t5-03-a4", label: "Alt 4", algorithm: "U L R U' R' U L' R U R' U R U R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t5-04": [
            AlgorithmOption(id: "lib-zbll-t5-04-a1", label: "Shortest · Easy", algorithm: "U' R' D' R U R' D R2 U' R' U R U R' U' R U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t5-05": [
            AlgorithmOption(id: "lib-zbll-t5-05-a1", label: "Shortest · Easy", algorithm: "U' F' U' r' F2 r U' r' F' r F", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t5-06": [
            AlgorithmOption(id: "lib-zbll-t5-06-a1", label: "Shortest · Easy", algorithm: "U' R U R' U' R U' M' x' U' R U R' L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t5-06-a2", label: "Fast Alt", algorithm: "U2 x' D R U' R' U R' U' D R' U R D2 x", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t5-06-a3", label: "Balanced", algorithm: "U' R U R' U' R U' R' L U' R U R' L'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t5-07": [
            AlgorithmOption(id: "lib-zbll-t5-07-a1", label: "Shortest · Easy", algorithm: "U R U R' U R U L U R' L' U2 L U L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t5-07-a2", label: "Fast Alt", algorithm: "U R U R' U R U R' U2 L R U' R' U L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t5-07-a3", label: "Balanced", algorithm: "U' L U L' U L U R U L' R' U2 R U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t5-08": [
            AlgorithmOption(id: "lib-zbll-t5-08-a1", label: "Shortest · Easy", algorithm: "R' U' R U' R2 F' R U R U' R' F U R U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t5-09": [
            AlgorithmOption(id: "lib-zbll-t5-09-a1", label: "Shortest · Easy", algorithm: "R' U' y' R U l' D l U R' U' R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t5-09-a2", label: "Fast Alt", algorithm: "U2 R L' U R' U' L U R U R' U' R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t5-09-a3", label: "Balanced", algorithm: "U R' U' R U R' U' R2 D R' U2 R D' R' U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t5-10": [
            AlgorithmOption(id: "lib-zbll-t5-10-a1", label: "Shortest · Easy", algorithm: "U2 R U2 R' B' U R U' R' U' B R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t5-10-a2", label: "Fast Alt", algorithm: "U2 R' U2 D R' U R' U' R' U R2 U D' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t5-10-a3", label: "Balanced", algorithm: "U' R U2 R2 D R' U' R D' U R U' R2 U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t5-10-a4", label: "Alt 4", algorithm: "U2 R U R D R' U2 R D' R' U' R' U R U' R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t5-11": [
            AlgorithmOption(id: "lib-zbll-t5-11-a1", label: "Shortest · Easy", algorithm: "U2 F R U R' U' R' F' U2 R U R U' R2 U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t5-11-a2", label: "Fast Alt", algorithm: "U2 R2 U2 R U' R' U R' U2 R' U' L U' R' U L'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t5-12": [
            AlgorithmOption(id: "lib-zbll-t5-12-a1", label: "Shortest · Easy", algorithm: "U L U' R' y' R2 U' R2 U R2 S z'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t5-12-a2", label: "Fast Alt", algorithm: "U' R U' R' U' R U R D R' U2 R D' R' U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t6-01": [
            AlgorithmOption(id: "lib-zbll-t6-01-a1", label: "Shortest · Easy", algorithm: "x' U' R' D R U R' D' R x", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t6-02": [
            AlgorithmOption(id: "lib-zbll-t6-02-a1", label: "Shortest · Easy", algorithm: "U L' U2 L U2 L F' L' U' L' U L F", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t6-02-a2", label: "Fast Alt", algorithm: "U R U R' U' R' F' R U2 R U2 R' F", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t6-02-a3", label: "Balanced", algorithm: "U r' F2 r U2 r U' r' U' r' F r F", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t6-03": [
            AlgorithmOption(id: "lib-zbll-t6-03-a1", label: "Shortest · Easy", algorithm: "L' U' L' D' L U' r' R U2 R' B L2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t6-03-a2", label: "Fast Alt", algorithm: "R U R' U' D R' U R' U' R' U R2 D'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t6-03-a3", label: "Balanced", algorithm: "R2 F2 R U2 R U2 R' F2 R U' R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t6-03-a4", label: "Alt 4", algorithm: "R U R' U' R' U R' U' D R' U R D' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t6-04": [
            AlgorithmOption(id: "lib-zbll-t6-04-a1", label: "Shortest · Easy", algorithm: "U' R D R' U' R D' R2 U R U' R' U' R U R' U' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t6-05": [
            AlgorithmOption(id: "lib-zbll-t6-05-a1", label: "Shortest · Easy", algorithm: "L U2 R' U2 R U2 L' U' R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t6-05-a2", label: "Fast Alt", algorithm: "U F U R U2 R' U R U R' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t6-06": [
            AlgorithmOption(id: "lib-zbll-t6-06-a1", label: "Shortest · Easy", algorithm: "R U R' U' R U' R' U' F R U R' U' R' F' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t6-07": [
            AlgorithmOption(id: "lib-zbll-t6-07-a1", label: "Shortest · Easy", algorithm: "U R' U' R U' R' U' L' U' L R U2 L' U' L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t6-07-a2", label: "Fast Alt", algorithm: "U R' U' R U' R' U' R U2 L' R' U R U' L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t6-07-a3", label: "Balanced", algorithm: "U' L' U' L U' L' U' L U2 R' L' U L U' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t6-07-a4", label: "Alt 4", algorithm: "U' R' U2 R' U' D R' U' R D' R U R U R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t6-08": [
            AlgorithmOption(id: "lib-zbll-t6-08-a1", label: "Shortest · Easy", algorithm: "U F R U R' U' R U R' U' F' R U R' U' R' F R F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t6-09": [
            AlgorithmOption(id: "lib-zbll-t6-09-a1", label: "Shortest · Easy", algorithm: "x' M' U' R U L' U' R' U' R U R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t6-09-a2", label: "Fast Alt", algorithm: "L R' U' R U L' U' R' U' R U R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t6-09-a3", label: "Balanced", algorithm: "L U' R' U L' U R U R' U' R U R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t6-09-a4", label: "Alt 4", algorithm: "U R U R' U' R U R2 D' R U2 R' D R U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t6-10": [
            AlgorithmOption(id: "lib-zbll-t6-10-a1", label: "Shortest · Easy", algorithm: "R U2 D' R U' R U R U' R2 D U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t6-10-a2", label: "Fast Alt", algorithm: "R' U2 R F U' R' U R U F' R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t6-10-a3", label: "Balanced", algorithm: "R' U2 R2 D' R U R' D U' R' U R2 U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t6-11": [
            AlgorithmOption(id: "lib-zbll-t6-11-a1", label: "Shortest · Easy", algorithm: "R2 U2 R' U R U' R U2 R U L' U R U' L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t6-11-a2", label: "Fast Alt", algorithm: "U R' U2 R2 U R' U' R' U2 F' R U2 R U2 R' F", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t6-11-a3", label: "Balanced", algorithm: "U2 F' L' U' L U L F U2 L' U' L' U L2 U2 L'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-t6-12": [
            AlgorithmOption(id: "lib-zbll-t6-12-a1", label: "Shortest · Easy", algorithm: "U r' F R U2 F U2 F' U2 M'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t6-12-a2", label: "Fast Alt", algorithm: "U' R' U L y' R2 U R2 U' R2 S z'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-t6-12-a3", label: "Balanced", algorithm: "U' R' U R U R' U' R' D' R U2 R' D R U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u1-01": [
            AlgorithmOption(id: "lib-zbll-u1-01-a1", label: "Shortest · Easy", algorithm: "U R U2 R' U' R U' R' L' U2 L U L' U L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u1-01-a2", label: "Fast Alt", algorithm: "U R' U2 R U R' U R L U2 L' U' L U' L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u1-01-a3", label: "Balanced", algorithm: "U R U2 R' U' R U' R' U2 R' U2 R U R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u1-01-a4", label: "Alt 4", algorithm: "U r' U2 R U R' U r U2 r U2 R' U' R U' r'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u1-02": [
            AlgorithmOption(id: "lib-zbll-u1-02-a1", label: "Shortest · Easy", algorithm: "x' R2 D2 R' U' R D2 R2 D R U R' D' x", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u1-02-a2", label: "Fast Alt", algorithm: "R U R' U' R U' R U2 R2 U' R U R' U' R2 U' R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u1-02-a3", label: "Balanced", algorithm: "R U R' U' R' U R U R U' R' U R' U R U2 R' U' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u1-03": [
            AlgorithmOption(id: "lib-zbll-u1-03-a1", label: "Shortest · Easy", algorithm: "R' U' R U' R' U2 R2 U R' U R U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u1-03-a2", label: "Fast Alt", algorithm: "U2 L' U' L U' L' U2 L2 U L' U L U2 L'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u1-04": [
            AlgorithmOption(id: "lib-zbll-u1-04-a1", label: "Shortest · Easy", algorithm: "U2 R U R' U R U2 R2 U' R U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u1-05": [
            AlgorithmOption(id: "lib-zbll-u1-05-a1", label: "Shortest · Easy", algorithm: "R' U' R U' R' U2 R U' R' U2 R U R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u1-05-a2", label: "Fast Alt", algorithm: "U' R U R' U' R U' R' U2 R U' R' U2 R U R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u1-05-a3", label: "Balanced", algorithm: "U2 L' U' L U' L' U2 L U' L' U2 L U L' U L", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u1-06": [
            AlgorithmOption(id: "lib-zbll-u1-06-a1", label: "Shortest · Easy", algorithm: "U' R' U' R U R' U R U2 R' U R U2 R' U' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u1-06-a2", label: "Fast Alt", algorithm: "U2 R U R' U R U2 R' U R U2 R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u1-07": [
            AlgorithmOption(id: "lib-zbll-u1-07-a1", label: "Shortest · Easy", algorithm: "U R U2 R2 U' R2 U' R' U R' U' R U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u1-08": [
            AlgorithmOption(id: "lib-zbll-u1-08-a1", label: "Shortest · Easy", algorithm: "U R' U' F R' F' R2 U' R' U F' U F R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u1-08-a2", label: "Fast Alt", algorithm: "U R' U2 R2 U R2 U R U' R U R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u1-09": [
            AlgorithmOption(id: "lib-zbll-u1-09-a1", label: "Shortest · Easy", algorithm: "U R' U2 R U R' U R U R' U' R U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u1-10": [
            AlgorithmOption(id: "lib-zbll-u1-10-a1", label: "Shortest · Easy", algorithm: "U R U2 R' U' R U' R' U' R U R' U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u1-11": [
            AlgorithmOption(id: "lib-zbll-u1-11-a1", label: "Shortest · Easy", algorithm: "R' U' R U' R U2 R2 U' R2 U' R2 U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u1-12": [
            AlgorithmOption(id: "lib-zbll-u1-12-a1", label: "Shortest · Easy", algorithm: "U2 R U R' U R' U2 R2 U R2 U R2 U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u2-01": [
            AlgorithmOption(id: "lib-zbll-u2-01-a1", label: "Shortest · Easy", algorithm: "U2 R' U' R U' F U' R' U R U R' U R U' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u2-02": [
            AlgorithmOption(id: "lib-zbll-u2-02-a1", label: "Shortest · Easy", algorithm: "R U R' U L' U R U' M' x' U' R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u2-02-a2", label: "Fast Alt", algorithm: "F R U R' U' x z' R2 U' R U' R' U2 R U' r' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u2-03": [
            AlgorithmOption(id: "lib-zbll-u2-03-a1", label: "Shortest · Easy", algorithm: "U L U2 L' R' U L U' L' R U' L U' L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u2-03-a2", label: "Fast Alt", algorithm: "U R U R' U R L' U R' U' R L U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u2-03-a3", label: "Balanced", algorithm: "U' R U2 R2 F R F' M' U' R U' R' U M", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u2-03-a4", label: "Alt 4", algorithm: "U' r U2 R2 F R F' U2 r' R U R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u2-04": [
            AlgorithmOption(id: "lib-zbll-u2-04-a1", label: "Shortest · Easy", algorithm: "U R U L' R' U2 R U M' x' z R U' R U z'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u2-04-a2", label: "Fast Alt", algorithm: "U R U R' L' U2 R U R' L U L' U L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u2-04-a3", label: "Balanced", algorithm: "U' R' U2 R F U' R' U R U R' U R U' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u2-05": [
            AlgorithmOption(id: "lib-zbll-u2-05-a1", label: "Shortest · Easy", algorithm: "U2 R2 D R' U' R D' R' U' R' U R U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u2-06": [
            AlgorithmOption(id: "lib-zbll-u2-06-a1", label: "Shortest · Easy", algorithm: "R' U2 R F U' R' U' R U F'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u2-06-a2", label: "Fast Alt", algorithm: "U2 L' U2 L U R U2 L' U' L U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u2-06-a3", label: "Balanced", algorithm: "R2 D' R U R' D R U R U' R' U' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u2-07": [
            AlgorithmOption(id: "lib-zbll-u2-07-a1", label: "Shortest · Easy", algorithm: "R' D R2 U' R' U' R U2 R2 D' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u2-07-a2", label: "Fast Alt", algorithm: "R U' R' U' R U R D R' U R D' R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u2-08": [
            AlgorithmOption(id: "lib-zbll-u2-08-a1", label: "Shortest · Easy", algorithm: "L U2 R' U R U2 L' U' R' U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u2-08-a2", label: "Fast Alt", algorithm: "U' F U' R' U R U F' R' U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u2-08-a3", label: "Balanced", algorithm: "U2 R U2 L' U L U2 R' U' L' U2 L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u2-08-a4", label: "Alt 4", algorithm: "U2 R' U R U R' U' R' D' R U' R' D R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u2-09": [
            AlgorithmOption(id: "lib-zbll-u2-09-a1", label: "Shortest · Easy", algorithm: "M U' M' F R U R' U' F' M U M'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u2-09-a2", label: "Fast Alt", algorithm: "U F R U R' U' F' R' F R2 F' U2 F' U2 F R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u2-09-a3", label: "Balanced", algorithm: "R U R2 U' R2 U R U2 R' U' D R' U' R D' U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u2-09-a4", label: "Alt 4", algorithm: "U R' L' U2 L U2 R U' L' U R' U R2 U' L U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u2-10": [
            AlgorithmOption(id: "lib-zbll-u2-10-a1", label: "Shortest · Easy", algorithm: "R U' L' U R2 U' R U' L U R' U2 L' U2 L R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u2-10-a2", label: "Fast Alt", algorithm: "U' F R U R' U' R U R' U' F' U' R' F' U' F U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u2-10-a3", label: "Balanced", algorithm: "U2 R' U' R U' R' U2 R F U' R' U R U F' R' U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u2-10-a4", label: "Alt 4", algorithm: "U2 R' U' R2 U R2 U' R' U2 R U D' R U R' U2 D R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u2-11": [
            AlgorithmOption(id: "lib-zbll-u2-11-a1", label: "Shortest · Easy", algorithm: "x' R U2 l' L' U2 L2 U R D L2 D' R' U L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u2-11-a2", label: "Fast Alt", algorithm: "F R U' R' U' R U2 R' U' R U' R' U' R U2 R' U' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u2-12": [
            AlgorithmOption(id: "lib-zbll-u2-12-a1", label: "Shortest · Easy", algorithm: "U r' U' R' F R U r F R U' R' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u3-01": [
            AlgorithmOption(id: "lib-zbll-u3-01-a1", label: "Shortest · Easy", algorithm: "R D' R2 U R2 U' R2 D R2 U' R2 U R2 U R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-01-a2", label: "Fast Alt", algorithm: "R U' R2 U' R2 U R' F' R U R2 U' R' F R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-01-a3", label: "Balanced", algorithm: "U' L U2 z' U' L2 U L' z L' U L U R' U L' U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-01-a4", label: "Alt 4", algorithm: "R' F R U' R' U' R U R' F' R U R' U' R' F R F' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u3-02": [
            AlgorithmOption(id: "lib-zbll-u3-02-a1", label: "Shortest · Easy", algorithm: "U2 R' U R U' x' U L' U L U2 R U' R' U x", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-02-a2", label: "Fast Alt", algorithm: "U' F R2 U' R2 U' R2 U R' F' R U R2 U' R' F R F'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-02-a3", label: "Balanced", algorithm: "U' F2 R U' R' U' R U R' F' R U R' U' R' F R F2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u3-03": [
            AlgorithmOption(id: "lib-zbll-u3-03-a1", label: "Shortest · Easy", algorithm: "R U' R' U R U' L U r' F U2 R U2 R2 x", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u3-04": [
            AlgorithmOption(id: "lib-zbll-u3-04-a1", label: "Shortest · Easy", algorithm: "D R' U' R D' F2 R2 U' r U2 r' U R2 F2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-04-a2", label: "Fast Alt", algorithm: "L U R' U L' U2 R U' R' L U L' U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-04-a3", label: "Balanced", algorithm: "U R' U R U R' F' R U R' U' R' F R2 U' R' U2 R U' R' U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-04-a4", label: "Alt 4", algorithm: "U F' R U R' U R U R' F' R U R' U' R' F R2 U' R' U2 R U' R' F", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u3-05": [
            AlgorithmOption(id: "lib-zbll-u3-05-a1", label: "Shortest · Easy", algorithm: "U R U' L U L' U R' U' l U2 R U2 R2 x", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-05-a2", label: "Fast Alt", algorithm: "F L' U L' F L U' L' F U F U' F2 L2 F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u3-06": [
            AlgorithmOption(id: "lib-zbll-u3-06-a1", label: "Shortest · Easy", algorithm: "U R' U L' U' L U' R U l' U2 R' U2 R2 x'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u3-07": [
            AlgorithmOption(id: "lib-zbll-u3-07-a1", label: "Shortest · Easy", algorithm: "R' L U L2 U2 R U' R' U2 R L2 U2 L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-07-a2", label: "Fast Alt", algorithm: "U2 R U R' F R2 U R' D R2 D' R U' R2 F'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-07-a3", label: "Balanced", algorithm: "F R U R U2 R' U' R U' R' U2 R' U2 R U' R' U' F'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-07-a4", label: "Alt 4", algorithm: "U' R2 D R' U2 R D' R' U2 R' U' R U2 R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u3-08": [
            AlgorithmOption(id: "lib-zbll-u3-08-a1", label: "Shortest · Easy", algorithm: "L R' U' R2 U2 L' U L U2 L' R2 U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-08-a2", label: "Fast Alt", algorithm: "U' r U R' U' r' F R2 U' R' U' R U2 R' U' F'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-08-a3", label: "Balanced", algorithm: "U2 R' U2 R' D' R U2 R' D R2 U' R U2 R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u3-09": [
            AlgorithmOption(id: "lib-zbll-u3-09-a1", label: "Shortest · Easy", algorithm: "U' R' U2 R' U' F' U F R2 U' R' F R' F' R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-09-a2", label: "Fast Alt", algorithm: "U F U R U2 R' U R U R2 F' r U R U' r'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-09-a3", label: "Balanced", algorithm: "R U R' U R U2 R' U R2 D' R U2 R' D R U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u3-10": [
            AlgorithmOption(id: "lib-zbll-u3-10-a1", label: "Shortest · Easy", algorithm: "U' R U2 R2 L' U2 L U L' U2 R2 U' M' x'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-10-a2", label: "Fast Alt", algorithm: "U2 F R2 U R' D R2 D' R U' R2 F' R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-10-a3", label: "Balanced", algorithm: "U R U R' U R U2 R' U R U2 R D R' U2 R D' R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-10-a4", label: "Alt 4", algorithm: "U' R U2 R' U2 R' F R U R U2 R' U' R U2 R' U' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u3-11": [
            AlgorithmOption(id: "lib-zbll-u3-11-a1", label: "Shortest · Easy", algorithm: "U' R' U' R F R2 D' R U R' D R2 U' F'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-11-a2", label: "Fast Alt", algorithm: "U' R' U' R U L U' R2 D' R U R' D R2 L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-11-a3", label: "Balanced", algorithm: "U2 R2 L' D R' U R D' R2 U' L U R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-11-a4", label: "Alt 4", algorithm: "U' R' U' R F R' U R U' R' F' r U R U' r'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u3-12": [
            AlgorithmOption(id: "lib-zbll-u3-12-a1", label: "Shortest · Easy", algorithm: "R2 L D' R U' R' D R2 U L' U' R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-12-a2", label: "Fast Alt", algorithm: "U' F U R2 D' R U' R' D R2 F' R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-12-a3", label: "Balanced", algorithm: "U' R U R' B' R2 D R' U' R D' R2 U B", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u3-12-a4", label: "Alt 4", algorithm: "U' r U R' U' r' F R U R' U' R F' R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u4-01": [
            AlgorithmOption(id: "lib-zbll-u4-01-a1", label: "Shortest · Easy", algorithm: "x R2 U2 R' D2 R U2 R' D2 R' x'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u4-02": [
            AlgorithmOption(id: "lib-zbll-u4-02-a1", label: "Shortest · Easy", algorithm: "U2 x R2 D2 R U2 R' D2 R U2 l", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u4-03": [
            AlgorithmOption(id: "lib-zbll-u4-03-a1", label: "Shortest · Easy", algorithm: "U2 L2 F2 L' U2 L' U' L2 F2 L2 U' L F2 L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u4-03-a2", label: "Fast Alt", algorithm: "U' R U2 R' U' R U' R D' R U2 R' D R U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u4-03-a3", label: "Balanced", algorithm: "R U R' U R U' R' U2 R' D' R U2 R' D R2 U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u4-04": [
            AlgorithmOption(id: "lib-zbll-u4-04-a1", label: "Shortest · Easy", algorithm: "U2 R2 F2 R U2 R U R2 F2 R2 U R' F2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u4-04-a2", label: "Fast Alt", algorithm: "U' R' U2 R U R' U R' D R' U2 R D' R' U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u4-04-a3", label: "Balanced", algorithm: "U2 R U R' U' R' U' F U R2 U' R2 F' R U R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u4-05": [
            AlgorithmOption(id: "lib-zbll-u4-05-a1", label: "Shortest · Easy", algorithm: "U L U2 L' U2 R U' R' U2 L U' L' U R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u4-05-a2", label: "Fast Alt", algorithm: "U' R U' R' U' R U' R' U R' D' R U R' D R2 U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u4-06": [
            AlgorithmOption(id: "lib-zbll-u4-06-a1", label: "Shortest · Easy", algorithm: "U L' U2 L U2 R' U R U2 L' U L U' R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u4-06-a2", label: "Fast Alt", algorithm: "U' R' U2 R U2 L' U L U2 R' U R U' L' U L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u4-06-a3", label: "Balanced", algorithm: "U' R' U R U R' U R U' R D R' U' R D' R2 U' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u4-07": [
            AlgorithmOption(id: "lib-zbll-u4-07-a1", label: "Shortest · Easy", algorithm: "L' F' U L U L' U2 L U L' F L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u4-07-a2", label: "Fast Alt", algorithm: "R' U2 R U R' U R' D' R U' R' D R U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u4-08": [
            AlgorithmOption(id: "lib-zbll-u4-08-a1", label: "Shortest · Easy", algorithm: "R U' R' U' R U2 R' U2 R' D' R U' R' D R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u4-09": [
            AlgorithmOption(id: "lib-zbll-u4-09-a1", label: "Shortest · Easy", algorithm: "R' U' R U2 R' F' R U R' U' R' F R2 U2 R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u4-10": [
            AlgorithmOption(id: "lib-zbll-u4-10-a1", label: "Shortest · Easy", algorithm: "U2 R U R' U R U R' U2 R U' R2 D' R U' R' D R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u4-11": [
            AlgorithmOption(id: "lib-zbll-u4-11-a1", label: "Shortest · Easy", algorithm: "F R U' R' U R U R' U R U' R' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u4-12": [
            AlgorithmOption(id: "lib-zbll-u4-12-a1", label: "Shortest · Easy", algorithm: "U R U2 x U2 R U' R U R2 U' R U' x' U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u4-12-a2", label: "Fast Alt", algorithm: "U2 R U' R2 F R U R U' R2 F' R U' F' U F", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u4-12-a3", label: "Balanced", algorithm: "R' L' U R U' R' L U' R U2 R U R2 U R2 U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u4-12-a4", label: "Alt 4", algorithm: "U F' R U R' U' R' F R2 U R' U2 R U R' U2 R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u5-01": [
            AlgorithmOption(id: "lib-zbll-u5-01-a1", label: "Shortest · Easy", algorithm: "R2 D' L F2 L' D R U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u5-01-a2", label: "Fast Alt", algorithm: "R2 D' r U2 r' D R U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u5-02": [
            AlgorithmOption(id: "lib-zbll-u5-02-a1", label: "Shortest · Easy", algorithm: "R2 D' R U2 R' D R U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u5-03": [
            AlgorithmOption(id: "lib-zbll-u5-03-a1", label: "Shortest · Easy", algorithm: "R U' R' D R' U' R D' R2 U R' U' R' U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u5-03-a2", label: "Fast Alt", algorithm: "R' F R U' R' F R U R' F R U' R' F2 R y' R U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u5-04": [
            AlgorithmOption(id: "lib-zbll-u5-04-a1", label: "Shortest · Easy", algorithm: "U2 R U R' U R U2 R2 U z U R' D R U' z'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u5-05": [
            AlgorithmOption(id: "lib-zbll-u5-05-a1", label: "Shortest · Easy", algorithm: "U R2 D' R U' R' D R2 U' R' U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u5-05-a2", label: "Fast Alt", algorithm: "U' L2 D' L U' L' D L2 U' L' U2 L", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u5-06": [
            AlgorithmOption(id: "lib-zbll-u5-06-a1", label: "Shortest · Easy", algorithm: "U' R' U R U R' U2 R U2 y R U' R' U2 R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u5-07": [
            AlgorithmOption(id: "lib-zbll-u5-07-a1", label: "Shortest · Easy", algorithm: "U' R2 D R' U R D' R2 U' R U' R' U2 R U' R' U2 R U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u5-08": [
            AlgorithmOption(id: "lib-zbll-u5-08-a1", label: "Shortest · Easy", algorithm: "U R U L' U R' U' L U' R U R' U R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u5-09": [
            AlgorithmOption(id: "lib-zbll-u5-09-a1", label: "Shortest · Easy", algorithm: "U L' U2 L2 D L' U2 L D' L2 U L U2 L' U2 L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u5-09-a2", label: "Fast Alt", algorithm: "U R' U R U2 L' R U' L U R2 U2 L' U2 L R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u5-09-a3", label: "Balanced", algorithm: "U' R' U2 R2 D R' U2 R D' R2 U R U2 R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u5-10": [
            AlgorithmOption(id: "lib-zbll-u5-10-a1", label: "Shortest · Easy", algorithm: "U' R U R' U2 F2 R U2 R' U2 R' F2 R2 U R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u5-10-a2", label: "Fast Alt", algorithm: "U R2 U' R2 U' R U2 D' R U' R' U' D R U R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u5-10-a3", label: "Balanced", algorithm: "U' R U R' U L' U R U2 L U2 R' U L' U2 L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u5-10-a4", label: "Alt 4", algorithm: "U F R U' R' U' R U2 R' U' F' U R' U' R U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u5-11": [
            AlgorithmOption(id: "lib-zbll-u5-11-a1", label: "Shortest · Easy", algorithm: "R' U L U' R U L' R U R' U R U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u5-11-a2", label: "Fast Alt", algorithm: "U' R' U2 R' D' R U2 R' D R U2 R U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u5-12": [
            AlgorithmOption(id: "lib-zbll-u5-12-a1", label: "Shortest · Easy", algorithm: "U' F R U R U' R y R U R' U F U2 F L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u5-12-a2", label: "Fast Alt", algorithm: "R2 F2 R2 U R2 F2 R2 U' R2 U' R F2 R' U R F2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u5-12-a3", label: "Balanced", algorithm: "U' R' U R U' R' U' R U2 R D R' U' R D' R2 U' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u5-12-a4", label: "Alt 4", algorithm: "U L' U L U' L' U' L U L' U' L U L' U' R' U L U' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u6-01": [
            AlgorithmOption(id: "lib-zbll-u6-01-a1", label: "Shortest · Easy", algorithm: "L2 D l' U2 l D' L' U2 L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u6-01-a2", label: "Fast Alt", algorithm: "L2 D R' F2 R D' L' U2 L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u6-01-a3", label: "Balanced", algorithm: "U2 R2 D r' U2 r D' R' U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u6-01-a4", label: "Alt 4", algorithm: "R' U2 R U R2 F' R U R U' R' F R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u6-02": [
            AlgorithmOption(id: "lib-zbll-u6-02-a1", label: "Shortest · Easy", algorithm: "U2 R2 D R' U2 R D' R' U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u6-03": [
            AlgorithmOption(id: "lib-zbll-u6-03-a1", label: "Shortest · Easy", algorithm: "R' U' R U' R' U2 R2 U' L' U R' U' L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u6-03-a2", label: "Fast Alt", algorithm: "U2 R' U R D' R U R' D R2 U' R U R U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u6-03-a3", label: "Balanced", algorithm: "R' U' R U R U R' U' R' U F R U R U' R' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u6-04": [
            AlgorithmOption(id: "lib-zbll-u6-04-a1", label: "Shortest · Easy", algorithm: "R' U' R U' R' U2 R2 U' L' U R' U' L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u6-04-a2", label: "Fast Alt", algorithm: "R U' R' U' R U2 R' U' R' D' R U2 R' D R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u6-05": [
            AlgorithmOption(id: "lib-zbll-u6-05-a1", label: "Shortest · Easy", algorithm: "U R U R2 D' R U R' D R2 U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u6-06": [
            AlgorithmOption(id: "lib-zbll-u6-06-a1", label: "Shortest · Easy", algorithm: "U' R U' R' U' R U2 R' U2 y' R' U R U2 R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u6-07": [
            AlgorithmOption(id: "lib-zbll-u6-07-a1", label: "Shortest · Easy", algorithm: "U R2 U F' R2 U' R2 U' R2 U2 R2 U' F U' R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u6-07-a2", label: "Fast Alt", algorithm: "U R' U R' U' D' R U' R' U2 R U' R' D R U' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u6-07-a3", label: "Balanced", algorithm: "U' R2 D' R U' R' D R2 U R' U R U2 R' U R U2 R' U' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u6-08": [
            AlgorithmOption(id: "lib-zbll-u6-08-a1", label: "Shortest · Easy", algorithm: "R D' R' U R2 D' r' u2 l' U' R2 U' r2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u6-08-a2", label: "Fast Alt", algorithm: "U R' U' L U' R U L' U R' U' R U' R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u6-08-a3", label: "Balanced", algorithm: "U2 R2 F2 R2 U R U2 R' U' R U R F2 R' U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u6-09": [
            AlgorithmOption(id: "lib-zbll-u6-09-a1", label: "Shortest · Easy", algorithm: "U' R' U' R U R' U R U2 F R' U R U' F' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u6-10": [
            AlgorithmOption(id: "lib-zbll-u6-10-a1", label: "Shortest · Easy", algorithm: "U R U R' U R U' R' U R U' R' U' L' U R U' R' L", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u6-11": [
            AlgorithmOption(id: "lib-zbll-u6-11-a1", label: "Shortest · Easy", algorithm: "L U' R' U L' U L U2 L' U' L U' L' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u6-11-a2", label: "Fast Alt", algorithm: "U2 R U' L' U R' U' L R' U' R U' R' U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u6-11-a3", label: "Balanced", algorithm: "U' R U2 R D R' U2 R D' R' U2 R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-u6-12": [
            AlgorithmOption(id: "lib-zbll-u6-12-a1", label: "Shortest · Easy", algorithm: "R F2 U' R2 U' R U2 R' U' R U' R U F2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u6-12-a2", label: "Fast Alt", algorithm: "U F' L' U' L' U L' y' L' U' L U' F' U2 F' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u6-12-a3", label: "Balanced", algorithm: "U' R U' R' U R U R' U2 R' D' R U R' D R2 U R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-u6-12-a4", label: "Alt 4", algorithm: "U' R U' R' U R U R' U' R U R' U' R U L U' R' U L'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l1-01": [
            AlgorithmOption(id: "lib-zbll-l1-01-a1", label: "Shortest · Easy", algorithm: "R U2 R' U2 R' U' R U R U' R' U2 R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l1-02": [
            AlgorithmOption(id: "lib-zbll-l1-02-a1", label: "Shortest · Easy", algorithm: "R U R' U R U' R' U R U' R' U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l1-03": [
            AlgorithmOption(id: "lib-zbll-l1-03-a1", label: "Shortest · Easy", algorithm: "U2 R U2 R' U' R U' R' U2 R U R' U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l1-04": [
            AlgorithmOption(id: "lib-zbll-l1-04-a1", label: "Shortest · Easy", algorithm: "U2 R U R' U R U2 R' U2 R U2 R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l1-05": [
            AlgorithmOption(id: "lib-zbll-l1-05-a1", label: "Shortest · Easy", algorithm: "R2 U R' U R' U' R U' R' U' R U R U' R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l1-06": [
            AlgorithmOption(id: "lib-zbll-l1-06-a1", label: "Shortest · Easy", algorithm: "U' R2 U' R U' R U R' U R U R' U' R' U R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l1-07": [
            AlgorithmOption(id: "lib-zbll-l1-07-a1", label: "Shortest · Easy", algorithm: "U R' U2 R U R' U R U' R U2 R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l1-08": [
            AlgorithmOption(id: "lib-zbll-l1-08-a1", label: "Shortest · Easy", algorithm: "U2 R U2 R' U' R U' R' U R' U2 R U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l1-09": [
            AlgorithmOption(id: "lib-zbll-l1-09-a1", label: "Shortest · Easy", algorithm: "U R2 U R' U' R' U R U R' U R U' R U' R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l1-10": [
            AlgorithmOption(id: "lib-zbll-l1-10-a1", label: "Shortest · Easy", algorithm: "U2 R2 U' R U R U' R' U' R U' R' U R' U R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l1-11": [
            AlgorithmOption(id: "lib-zbll-l1-11-a1", label: "Shortest · Easy", algorithm: "U2 R U R' U R U2 R' U R' U' R U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l1-12": [
            AlgorithmOption(id: "lib-zbll-l1-12-a1", label: "Shortest · Easy", algorithm: "U R' U' R U' R' U2 R U' R U R' U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l2-01": [
            AlgorithmOption(id: "lib-zbll-l2-01-a1", label: "Shortest · Easy", algorithm: "F R U' R' U' R U R D R' U' R D' R' U2 R' U' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l2-02": [
            AlgorithmOption(id: "lib-zbll-l2-02-a1", label: "Shortest · Easy", algorithm: "U F R U R' U' R U' R' U2 R U2 R' U' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l2-03": [
            AlgorithmOption(id: "lib-zbll-l2-03-a1", label: "Shortest · Easy", algorithm: "L' U2 R U' R' U2 L R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l2-04": [
            AlgorithmOption(id: "lib-zbll-l2-04-a1", label: "Shortest · Easy", algorithm: "R' U' R U R' F' R U R' U' R' F R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l2-05": [
            AlgorithmOption(id: "lib-zbll-l2-05-a1", label: "Shortest · Easy", algorithm: "F R U R' U' R' F R2 U' R' U' R U R' F2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l2-06": [
            AlgorithmOption(id: "lib-zbll-l2-06-a1", label: "Shortest · Easy", algorithm: "R' U' R U R' U' R' F R2 U' R' U' R U R' F' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l2-07": [
            AlgorithmOption(id: "lib-zbll-l2-07-a1", label: "Shortest · Easy", algorithm: "U r U2 R r2 F R' F' r2 U2 r'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l2-08": [
            AlgorithmOption(id: "lib-zbll-l2-08-a1", label: "Shortest · Easy", algorithm: "U2 r U2 r2 F R F' r2 R' U2 r'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l2-09": [
            AlgorithmOption(id: "lib-zbll-l2-09-a1", label: "Shortest · Easy", algorithm: "U2 F R U R' U' F' r U r' U R U' R' r U' r'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l2-10": [
            AlgorithmOption(id: "lib-zbll-l2-10-a1", label: "Shortest · Easy", algorithm: "U r U r' R U R' U' r U' r' F U R U' R' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l2-11": [
            AlgorithmOption(id: "lib-zbll-l2-11-a1", label: "Shortest · Easy", algorithm: "U R U2 R' U' L' U2 R U R' L U L' U L", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l2-12": [
            AlgorithmOption(id: "lib-zbll-l2-12-a1", label: "Shortest · Easy", algorithm: "U R U R' U' R' U2 R' U D R' U' R U2 D' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l3-01": [
            AlgorithmOption(id: "lib-zbll-l3-01-a1", label: "Shortest · Easy", algorithm: "U' F' r U R' U' r' F R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l3-02": [
            AlgorithmOption(id: "lib-zbll-l3-02-a1", label: "Shortest · Easy", algorithm: "R' U' R U R' F2 R U2 R' U2 R' F2 R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l3-03": [
            AlgorithmOption(id: "lib-zbll-l3-03-a1", label: "Shortest · Easy", algorithm: "U' F' R U2 R' U2 R' F R U R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l3-04": [
            AlgorithmOption(id: "lib-zbll-l3-04-a1", label: "Shortest · Easy", algorithm: "U R' U R U' R' U R U R' U' R2 D R' U R D' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l3-05": [
            AlgorithmOption(id: "lib-zbll-l3-05-a1", label: "Shortest · Easy", algorithm: "F R U' R' U' R U2 R' U' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l3-06": [
            AlgorithmOption(id: "lib-zbll-l3-06-a1", label: "Shortest · Easy", algorithm: "U2 R' U' R U2 R' F' R U R' U' R' F R2 U R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l3-07": [
            AlgorithmOption(id: "lib-zbll-l3-07-a1", label: "Shortest · Easy", algorithm: "R' F R U R U' R' F' U R U R' U R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l3-08": [
            AlgorithmOption(id: "lib-zbll-l3-08-a1", label: "Shortest · Easy", algorithm: "R' U R U2 R' L' U R U L U r' F r", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l3-09": [
            AlgorithmOption(id: "lib-zbll-l3-09-a1", label: "Shortest · Easy", algorithm: "U F R' F' R U R U' R' F U R U' R' U R U' R' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l3-10": [
            AlgorithmOption(id: "lib-zbll-l3-10-a1", label: "Shortest · Easy", algorithm: "U' F' R U2 R' U2 R' F U2 R U R U' R2 U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l3-11": [
            AlgorithmOption(id: "lib-zbll-l3-11-a1", label: "Shortest · Easy", algorithm: "U2 R U R' U R' D' R U2 R' D R2 U' R' U R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l3-12": [
            AlgorithmOption(id: "lib-zbll-l3-12-a1", label: "Shortest · Easy", algorithm: "U R' U' R' D' R U2 R' D R U R U' R' U' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l4-01": [
            AlgorithmOption(id: "lib-zbll-l4-01-a1", label: "Shortest · Easy", algorithm: "U2 F R' F' r U R U' r'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l4-02": [
            AlgorithmOption(id: "lib-zbll-l4-02-a1", label: "Shortest · Easy", algorithm: "U' R U R' U' R B2 R' U2 R U2 R B2 R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l4-03": [
            AlgorithmOption(id: "lib-zbll-l4-03-a1", label: "Shortest · Easy", algorithm: "U2 F R U R' U' R' F' R U2 R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l4-04": [
            AlgorithmOption(id: "lib-zbll-l4-04-a1", label: "Shortest · Easy", algorithm: "U2 R U' R' U R U' R' U' R U R2 D' R U' R' D R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l4-05": [
            AlgorithmOption(id: "lib-zbll-l4-05-a1", label: "Shortest · Easy", algorithm: "U F' r' F r U r' F2 r U F", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l4-06": [
            AlgorithmOption(id: "lib-zbll-l4-06-a1", label: "Shortest · Easy", algorithm: "U R U R' U R U R' U' R U R D R' U2 R D' R' U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l4-07": [
            AlgorithmOption(id: "lib-zbll-l4-07-a1", label: "Shortest · Easy", algorithm: "U L R U' R' U R L' U R' U R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l4-08": [
            AlgorithmOption(id: "lib-zbll-l4-08-a1", label: "Shortest · Easy", algorithm: "U L U' R U R' L' U2 R U' R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l4-09": [
            AlgorithmOption(id: "lib-zbll-l4-09-a1", label: "Shortest · Easy", algorithm: "U R' U2 R U R' U' F' R U R' U' R' F R2 U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l4-10": [
            AlgorithmOption(id: "lib-zbll-l4-10-a1", label: "Shortest · Easy", algorithm: "U R' U2 R2 U R' U' R' U2 F R U R U' R' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l4-11": [
            AlgorithmOption(id: "lib-zbll-l4-11-a1", label: "Shortest · Easy", algorithm: "U R U R' U R U' R' U' L' U R U' M' x'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l4-12": [
            AlgorithmOption(id: "lib-zbll-l4-12-a1", label: "Shortest · Easy", algorithm: "U2 R U R D R' U2 R D' R' U' R' U R U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l5-01": [
            AlgorithmOption(id: "lib-zbll-l5-01-a1", label: "Shortest · Easy", algorithm: "U R' U2 R' D' R U2 R' D R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l5-02": [
            AlgorithmOption(id: "lib-zbll-l5-02-a1", label: "Shortest · Easy", algorithm: "U R' U2 R' D' r U2 r' D R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l5-03": [
            AlgorithmOption(id: "lib-zbll-l5-03-a1", label: "Shortest · Easy", algorithm: "U2 R D R' U2 R D' R' U' R' U2 R U' R' U' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l5-04": [
            AlgorithmOption(id: "lib-zbll-l5-04-a1", label: "Shortest · Easy", algorithm: "U2 R U2 R U R U' R2 D R' U R D' R U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l5-05": [
            AlgorithmOption(id: "lib-zbll-l5-05-a1", label: "Shortest · Easy", algorithm: "U R U R' U2 R U R' U2 y' R' U2 R U' R' U' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l5-06": [
            AlgorithmOption(id: "lib-zbll-l5-06-a1", label: "Shortest · Easy", algorithm: "R' U2 R U R2 D' R U R' D R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l5-07": [
            AlgorithmOption(id: "lib-zbll-l5-07-a1", label: "Shortest · Easy", algorithm: "U R U R' U' R U' R' U L' U R U' L U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l5-08": [
            AlgorithmOption(id: "lib-zbll-l5-08-a1", label: "Shortest · Easy", algorithm: "U R U' R' U2 R U R' U2 R U R' U R2 D R' U' R D' R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l5-09": [
            AlgorithmOption(id: "lib-zbll-l5-09-a1", label: "Shortest · Easy", algorithm: "U R' U2 R U2 R' U' R2 D R' U2 R D' R2 U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l5-10": [
            AlgorithmOption(id: "lib-zbll-l5-10-a1", label: "Shortest · Easy", algorithm: "U2 F' R U R' U' R' F R2 U' R' U' R U' R' U R U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l5-11": [
            AlgorithmOption(id: "lib-zbll-l5-11-a1", label: "Shortest · Easy", algorithm: "R U' R2 F2 R U2 R U2 R' F2 U2 R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l5-12": [
            AlgorithmOption(id: "lib-zbll-l5-12-a1", label: "Shortest · Easy", algorithm: "U R' U R2 D R' U R D' R' U2 R' U R U R' U' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l6-01": [
            AlgorithmOption(id: "lib-zbll-l6-01-a1", label: "Shortest · Easy", algorithm: "U2 R U2 R D R' U2 R D' R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l6-02": [
            AlgorithmOption(id: "lib-zbll-l6-02-a1", label: "Shortest · Easy", algorithm: "U R' F' R U R' U' R' F R2 U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l6-03": [
            AlgorithmOption(id: "lib-zbll-l6-03-a1", label: "Shortest · Easy", algorithm: "U' L' U R U' L U R2 U2 R U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l6-04": [
            AlgorithmOption(id: "lib-zbll-l6-04-a1", label: "Shortest · Easy", algorithm: "U' F R U R' U' R' F' U' R U R U' R' U' R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l6-05": [
            AlgorithmOption(id: "lib-zbll-l6-05-a1", label: "Shortest · Easy", algorithm: "U2 R' U' R U2 R' U' R y U2 R U2 R' U R U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l6-06": [
            AlgorithmOption(id: "lib-zbll-l6-06-a1", label: "Shortest · Easy", algorithm: "U' R U2 R' U' R2 D R' U' R D' R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l6-07": [
            AlgorithmOption(id: "lib-zbll-l6-07-a1", label: "Shortest · Easy", algorithm: "U2 R' U' R U R' U R U' L U' R' U L' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l6-08": [
            AlgorithmOption(id: "lib-zbll-l6-08-a1", label: "Shortest · Easy", algorithm: "U2 R' U R' D' R U R' U2 R U R' D U R U' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l6-09": [
            AlgorithmOption(id: "lib-zbll-l6-09-a1", label: "Shortest · Easy", algorithm: "U2 R U2 R' U2 R U R2 D' R U2 R' D R2 U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l6-10": [
            AlgorithmOption(id: "lib-zbll-l6-10-a1", label: "Shortest · Easy", algorithm: "U' R U R' U R U2 R D R' U2 R D' R' U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l6-11": [
            AlgorithmOption(id: "lib-zbll-l6-11-a1", label: "Shortest · Easy", algorithm: "U' R' U R2 B2 R' U2 R' U2 R B2 U2 R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-l6-12": [
            AlgorithmOption(id: "lib-zbll-l6-12-a1", label: "Shortest · Easy", algorithm: "U2 R U' R2 D' R U' R' D R U2 R U' R' U' R U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi1-01": [
            AlgorithmOption(id: "lib-zbll-pi1-01-a1", label: "Shortest · Easy", algorithm: "R' U' R U R U2 R' U' R U' R2 U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-01-a2", label: "Fast Alt", algorithm: "R' U2 R2 U R' U R U2 R' U' R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-01-a3", label: "Balanced", algorithm: "R U R' U R U2 R' U' R U R' U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi1-02": [
            AlgorithmOption(id: "lib-zbll-pi1-02-a1", label: "Shortest · Easy", algorithm: "U2 F U R U' R' S U R U' R' f'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-02-a2", label: "Fast Alt", algorithm: "R U R' U' R' U2 R U R' U R2 U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-02-a3", label: "Balanced", algorithm: "U2 F U R U' R' F' f U R U' R' f'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-02-a4", label: "Alt 4", algorithm: "R' U' R U' R' U2 R U R' U' R U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi1-03": [
            AlgorithmOption(id: "lib-zbll-pi1-03-a1", label: "Shortest · Easy", algorithm: "U R U R' U R U2 R2 U2 R U R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-03-a2", label: "Fast Alt", algorithm: "U' R' U2 R U R' U R2 U R' U R U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-03-a3", label: "Balanced", algorithm: "R U2 R' U' R U' R' U2 R' U' R U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi1-04": [
            AlgorithmOption(id: "lib-zbll-pi1-04-a1", label: "Shortest · Easy", algorithm: "U R U2 R' U' R U' R2 U' R U' R' U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-04-a2", label: "Fast Alt", algorithm: "U' R' U' R U' R' U2 R2 U2 R' U' R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-04-a3", label: "Balanced", algorithm: "R' U2 R U R' U R U2 R U R' U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi1-05": [
            AlgorithmOption(id: "lib-zbll-pi1-05-a1", label: "Shortest · Easy", algorithm: "z U' R' U R U2 R' U R' U' R2 U2 R U' R' U", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-05-a2", label: "Fast Alt", algorithm: "U' R U2 R' U2 R U' R' U2 R U' R' U2 R U R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-05-a3", label: "Balanced", algorithm: "U2 R U R' U' R2 U R' U R' U' R U R U2 R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi1-06": [
            AlgorithmOption(id: "lib-zbll-pi1-06-a1", label: "Shortest · Easy", algorithm: "S R2 S' R' U2 R2 U' R2 U R2 U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-06-a2", label: "Fast Alt", algorithm: "L U L' U' L2 U L' U L U2 L2 U' L U L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-06-a3", label: "Balanced", algorithm: "U R' U2 R U2 R' U R U2 R' U R U2 R' U' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-06-a4", label: "Alt 4", algorithm: "U2 R U R' U' R2 U R' U R U2 R2 U' R U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi1-07": [
            AlgorithmOption(id: "lib-zbll-pi1-07-a1", label: "Shortest · Easy", algorithm: "L' U L U' L2 U2 L U L' U L2 U' L' U L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-07-a2", label: "Fast Alt", algorithm: "U2 R U' R' U2 R U R' U2 R U R' U2 R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi1-08": [
            AlgorithmOption(id: "lib-zbll-pi1-08-a1", label: "Shortest · Easy", algorithm: "L U' L' U L2 U2 L' U' L U' L2 U L U' L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-08-a2", label: "Fast Alt", algorithm: "z U' R U R2 U' R' U R2 U' R' U R2 U' R2 U", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-08-a3", label: "Balanced", algorithm: "U2 R U' R' U R2 U2 R' U' R U' R2 U R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-08-a4", label: "Alt 4", algorithm: "U2 R' U R U2 R' U' R U2 R' U' R U2 R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi1-09": [
            AlgorithmOption(id: "lib-zbll-pi1-09-a1", label: "Shortest · Easy", algorithm: "R' U2 R2 U R2 U R2 U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-09-a2", label: "Fast Alt", algorithm: "U2 L' U2 L2 U L2 U L2 U2 L'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi1-10": [
            AlgorithmOption(id: "lib-zbll-pi1-10-a1", label: "Shortest · Easy", algorithm: "R U2 R2 U' R2 U' R2 U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi1-11": [
            AlgorithmOption(id: "lib-zbll-pi1-11-a1", label: "Shortest · Easy", algorithm: "R U R2 U' R2 U' R2 U2 R2 U' R' U R U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-11-a2", label: "Fast Alt", algorithm: "U' R' U2 R U R' U' R2 U2 R2 U' R2 U' R2 U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-11-a3", label: "Balanced", algorithm: "F R U R' U' R U R' U' F' R U R' U' M' U R U' r'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-11-a4", label: "Alt 4", algorithm: "R U R' U' R' U' R U R U R' U' R' U R U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi1-12": [
            AlgorithmOption(id: "lib-zbll-pi1-12-a1", label: "Shortest · Easy", algorithm: "R U2 R' U' R U' R' U' R U2 R' U' R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-12-a2", label: "Fast Alt", algorithm: "R' U2 R U R' U R U R' U2 R U R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-12-a3", label: "Balanced", algorithm: "z U2 R' U R' U' R U2 R' U' R U' R U R' U", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi1-12-a4", label: "Alt 4", algorithm: "U R U R' U R U2 R' U R U R' U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi2-01": [
            AlgorithmOption(id: "lib-zbll-pi2-01-a1", label: "Shortest · Easy", algorithm: "F R2 U' R U' R U' R' U2 R' U R2 F'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi2-01-a2", label: "Fast Alt", algorithm: "U2 B' R2 U R' U2 R' U' R U' R U' R2 B", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi2-02": [
            AlgorithmOption(id: "lib-zbll-pi2-02-a1", label: "Shortest · Easy", algorithm: "B' R2 U R' U R' U R U2 R U' R2 B", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi2-02-a2", label: "Fast Alt", algorithm: "U2 F R2 U' R U2 R U R' U R' U R2 F'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi2-02-a3", label: "Balanced", algorithm: "R' U' L' U2 R2 U R' U R U2 R2 U2 L U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi2-03": [
            AlgorithmOption(id: "lib-zbll-pi2-03-a1", label: "Shortest · Easy", algorithm: "F U R' U' R2 U' R2 U2 R U2 R U R' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi2-04": [
            AlgorithmOption(id: "lib-zbll-pi2-04-a1", label: "Shortest · Easy", algorithm: "r' U' R U' R' U R U' R' U R' F R F' U r", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi2-05": [
            AlgorithmOption(id: "lib-zbll-pi2-05-a1", label: "Shortest · Easy", algorithm: "U R U2 R2 U' R2 U' M' x' U' R' U L' U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi2-05-a2", label: "Fast Alt", algorithm: "U R U2 R' U' F' R U2 R' U' R U' R' F R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi2-06": [
            AlgorithmOption(id: "lib-zbll-pi2-06-a1", label: "Shortest · Easy", algorithm: "R' U' L' U2 R2 U R' U R U2 R2 U2 L U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi2-06-a2", label: "Fast Alt", algorithm: "U' R U R' U L' U R U' L U' R' U R U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi2-06-a3", label: "Balanced", algorithm: "R' U2 l R U' R' U R U' R' U R U' R' U l' U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi2-06-a4", label: "Alt 4", algorithm: "U R' U' R' D' R U R' D R U2 R' D' R U2 R' D R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi2-07": [
            AlgorithmOption(id: "lib-zbll-pi2-07-a1", label: "Shortest · Easy", algorithm: "R U' R' U2 L' U R U' M' x' U2 R U R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi2-07-a2", label: "Fast Alt", algorithm: "U' r U R' U R' F R F' R U' R' U R U2 r'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi2-07-a3", label: "Balanced", algorithm: "U' R' U' R U R' U' R2 D R' U R D' R' U R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi2-08": [
            AlgorithmOption(id: "lib-zbll-pi2-08-a1", label: "Shortest · Easy", algorithm: "R' U R U2 L U' R' U M x U2 R' U' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi2-08-a2", label: "Fast Alt", algorithm: "U R U R' U' R U R2 D' R U' R' D R U' R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi2-09": [
            AlgorithmOption(id: "lib-zbll-pi2-09-a1", label: "Shortest · Easy", algorithm: "R' U' D R' U' R D' R2 U R U R2 U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi2-09-a2", label: "Fast Alt", algorithm: "U2 R U2 R' U R' D' R U R' D R2 U' R' U R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi2-10": [
            AlgorithmOption(id: "lib-zbll-pi2-10-a1", label: "Shortest · Easy", algorithm: "R U D' R U R' D R2 U' R' U' R2 U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi2-10-a2", label: "Fast Alt", algorithm: "U2 R' U2 R U' R D R' U' R D' R2 U R U' R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi2-11": [
            AlgorithmOption(id: "lib-zbll-pi2-11-a1", label: "Shortest · Easy", algorithm: "R' L U L' U L U R U L' U R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi2-11-a2", label: "Fast Alt", algorithm: "R2 D R' U' R D' R' U' R' U R U' R' U' R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi2-11-a3", label: "Balanced", algorithm: "U2 R U R' U R U R' U' R U R D R' U R D' R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi2-12": [
            AlgorithmOption(id: "lib-zbll-pi2-12-a1", label: "Shortest · Easy", algorithm: "L U L' U R' U L U R U R' U M x", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi2-12-a2", label: "Fast Alt", algorithm: "R2 D' R U R' D R U R U' R' U R U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi3-01": [
            AlgorithmOption(id: "lib-zbll-pi3-01-a1", label: "Shortest · Easy", algorithm: "U R U2 R2 U' R2 U' R D' r U2 r' D R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi3-01-a2", label: "Fast Alt", algorithm: "U' F U R U2 R' U R U R' F' R U2 R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi3-02": [
            AlgorithmOption(id: "lib-zbll-pi3-02-a1", label: "Shortest · Easy", algorithm: "r U' r' U' r U r' U' l R U' R' U l'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi3-03": [
            AlgorithmOption(id: "lib-zbll-pi3-03-a1", label: "Shortest · Easy", algorithm: "r' U r U r' U' r U R2 F R F' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi3-04": [
            AlgorithmOption(id: "lib-zbll-pi3-04-a1", label: "Shortest · Easy", algorithm: "r' U' R U' R' U2 r U' R U2 R' U2 R' F R F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi3-05": [
            AlgorithmOption(id: "lib-zbll-pi3-05-a1", label: "Shortest · Easy", algorithm: "R' U' R U R2 F' R U R U' R' F U' R U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi3-06": [
            AlgorithmOption(id: "lib-zbll-pi3-06-a1", label: "Shortest · Easy", algorithm: "R U2 R D' R U' R' D R' U' R2 U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi3-06-a2", label: "Fast Alt", algorithm: "R U R' U R2 D R' U' R D' R2 U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi3-07": [
            AlgorithmOption(id: "lib-zbll-pi3-07-a1", label: "Shortest · Easy", algorithm: "R' U2 R' D R' U R D' R U R2 U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi3-07-a2", label: "Fast Alt", algorithm: "R' U' R U' R2 D' R U R' D R2 U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi3-08": [
            AlgorithmOption(id: "lib-zbll-pi3-08-a1", label: "Shortest · Easy", algorithm: "U2 L' U R U' L U' R' U' R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi3-08-a2", label: "Fast Alt", algorithm: "U2 r' F R F' r U' R' U' R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi3-08-a3", label: "Balanced", algorithm: "U' R U2 R' U R' D' R U2 R' D R2 U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi3-08-a4", label: "Alt 4", algorithm: "U R' U' R U' R' U R' F R U R U' R' F' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi3-09": [
            AlgorithmOption(id: "lib-zbll-pi3-09-a1", label: "Shortest · Easy", algorithm: "R U' L' U R' U L U L' U L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi3-09-a2", label: "Fast Alt", algorithm: "R U' r' F R' F r U r' F r", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi3-10": [
            AlgorithmOption(id: "lib-zbll-pi3-10-a1", label: "Shortest · Easy", algorithm: "L' U L U' L' U L U L' U2 R' U L U' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi3-10-a2", label: "Fast Alt", algorithm: "U R2 D' R U2 R' D R2 U R2 D' R U R' D R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi3-10-a3", label: "Balanced", algorithm: "U2 R' U R U' R' U R U R' U2 L' U R U' L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi3-10-a4", label: "Alt 4", algorithm: "U R U2 R' U2 F R U' R' U R U R2 F' R2 U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi3-11": [
            AlgorithmOption(id: "lib-zbll-pi3-11-a1", label: "Shortest · Easy", algorithm: "L U2 R' U L' U L U' L' U' L U' R U2 L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi3-11-a2", label: "Fast Alt", algorithm: "U' R2 D R' U2 R D' R2 U' R2 D R' U' R D' R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi3-11-a3", label: "Balanced", algorithm: "U2 R U' R' U R U' R' U' R U2 L U' R' U L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi3-11-a4", label: "Alt 4", algorithm: "U2 R' U2 R' F' R U R U' R' F U R U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi3-12": [
            AlgorithmOption(id: "lib-zbll-pi3-12-a1", label: "Shortest · Easy", algorithm: "R2 U R' U' R' U2 R' U2 R U R' D R' U R D'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi3-12-a2", label: "Fast Alt", algorithm: "U2 R U2 R' U' R U L' U2 L U2 R' U' L' U L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi3-12-a3", label: "Balanced", algorithm: "U2 R U2 R' U' R U r' F2 r U2 R' U' r' F r", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi4-01": [
            AlgorithmOption(id: "lib-zbll-pi4-01-a1", label: "Shortest · Easy", algorithm: "R U2 R2 U' R' D R' U' R D2 L F2 L' D R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi4-01-a2", label: "Fast Alt", algorithm: "U R U2 R2 U' R U' R' U2 F R U R U' R' F'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi4-01-a3", label: "Balanced", algorithm: "R2 F R U R U' R' F' R U' R' U' R U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi4-02": [
            AlgorithmOption(id: "lib-zbll-pi4-02-a1", label: "Shortest · Easy", algorithm: "U' R U R' U R U2 R2 F' r U R U' r' F", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi4-03": [
            AlgorithmOption(id: "lib-zbll-pi4-03-a1", label: "Shortest · Easy", algorithm: "U' r' F' r U' r' F2 r2 U R' U' r' F R F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi4-04": [
            AlgorithmOption(id: "lib-zbll-pi4-04-a1", label: "Shortest · Easy", algorithm: "U R2 F2 r U r' F R2 U2 x' U' R U l'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi4-04-a2", label: "Fast Alt", algorithm: "U' R U L' R' U2 R U2 R' U2 L U' R U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi4-04-a3", label: "Balanced", algorithm: "F R U R' U' R' F' R U2 R' U' R2 U' R2 U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi4-05": [
            AlgorithmOption(id: "lib-zbll-pi4-05-a1", label: "Shortest · Easy", algorithm: "U L U2 R' L' U L U2 R U2 L' U R' U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi4-05-a2", label: "Fast Alt", algorithm: "U R' U' R L U2 R' U2 R U2 L' U R' U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi4-05-a3", label: "Balanced", algorithm: "U' R U2 R' U F2 R U2 R' U2 R' F2 R2 U R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi4-05-a4", label: "Alt 4", algorithm: "R U R' F' U' R U2 R2 U' R U' R' U2 F R2 U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi4-06": [
            AlgorithmOption(id: "lib-zbll-pi4-06-a1", label: "Shortest · Easy", algorithm: "U' F U' R U' R' U R U R' U2 R U2 R' U F' U", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi4-07": [
            AlgorithmOption(id: "lib-zbll-pi4-07-a1", label: "Shortest · Easy", algorithm: "U' R F U R2 U2 R2 U R2 U R2 F' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi4-07-a2", label: "Fast Alt", algorithm: "U L U L2 R U2 L2 U L2 U L2 U R' U' L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi4-07-a3", label: "Balanced", algorithm: "U' R U R' U' D R' U2 R' U' R U R U2 R D' R U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi4-07-a4", label: "Alt 4", algorithm: "U R2 D' R U' R' D R U R' D' R U R' D R U R U' R' U' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi4-08": [
            AlgorithmOption(id: "lib-zbll-pi4-08-a1", label: "Shortest · Easy", algorithm: "R' U' F' R U R' U' R' F R2 U2 R' U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi4-08-a2", label: "Fast Alt", algorithm: "R' U' R U' L U2 R' U' L' U2 L R U2 L'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi4-09": [
            AlgorithmOption(id: "lib-zbll-pi4-09-a1", label: "Shortest · Easy", algorithm: "U F R2 U' R2 U R2 U F' B U2 B'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi4-09-a2", label: "Fast Alt", algorithm: "U F R2 U' R2 U R2 U R2 B' R2 F' B", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi4-09-a3", label: "Balanced", algorithm: "R U R' U L' U2 R U R' U2 L R U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi4-09-a4", label: "Alt 4", algorithm: "U' R U R' U R U' R' U' R' F' R U2 R U2 R' F", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi4-10": [
            AlgorithmOption(id: "lib-zbll-pi4-10-a1", label: "Shortest · Easy", algorithm: "U' L U F' U L2 U' L2 U' F L2 U2 L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi4-10-a2", label: "Fast Alt", algorithm: "U2 R' U' R' D' R U R' D R' U R' U R U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi4-10-a3", label: "Balanced", algorithm: "U2 R2 U2 R' U2 R' F R F' R2 F R F' U R U R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi4-10-a4", label: "Alt 4", algorithm: "U R U R' U R' D R2 U' R' U R U' R D' R' U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi4-11": [
            AlgorithmOption(id: "lib-zbll-pi4-11-a1", label: "Shortest · Easy", algorithm: "U' R' U' F U' R2 U R2 U F' R2 U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi4-11-a2", label: "Fast Alt", algorithm: "U' R' D R2 U2 R2 D' R U R' D R2 U R2 D' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi4-11-a3", label: "Balanced", algorithm: "U2 R U R D R' U' R D' R U' R U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi4-12": [
            AlgorithmOption(id: "lib-zbll-pi4-12-a1", label: "Shortest · Easy", algorithm: "R U y R U' R' U R U2 R' U' R U R' F'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi4-12-a2", label: "Fast Alt", algorithm: "U F U R U' R' U R U2 R' U' R U R' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi5-01": [
            AlgorithmOption(id: "lib-zbll-pi5-01-a1", label: "Shortest · Easy", algorithm: "R' F R U R2 U' F' U R U' R U B U B'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi5-01-a2", label: "Fast Alt", algorithm: "r' F' r U r U2 r' F2 U' R U R' U' R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi5-01-a3", label: "Balanced", algorithm: "U' R' F U R' F' R2 U F U2 R2 U R' U' R2 F'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi5-01-a4", label: "Alt 4", algorithm: "R U R' U' R' U2 R U2 R' D' R U' R' U D R2 U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi5-02": [
            AlgorithmOption(id: "lib-zbll-pi5-02-a1", label: "Shortest · Easy", algorithm: "U' F' r U2 R' U R U r' F r' F2 r", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi5-02-a2", label: "Fast Alt", algorithm: "U2 R U2 R' U2 l' U R' z' R' U' R U' r'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi5-02-a3", label: "Balanced", algorithm: "U2 R U2 R' U' R U2 R' U2 L R U' R' U L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi5-02-a4", label: "Alt 4", algorithm: "U2 R U2 R' U2 R' F R2 U' R' U2 R U2 R' U' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi5-03": [
            AlgorithmOption(id: "lib-zbll-pi5-03-a1", label: "Shortest · Easy", algorithm: "U' R U R' U R2 F2 R' U2 R' U2 R2 F2 R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi5-03-a2", label: "Fast Alt", algorithm: "R' F R U R' U' R' F' R2 U' R' U R U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi5-04": [
            AlgorithmOption(id: "lib-zbll-pi5-04-a1", label: "Shortest · Easy", algorithm: "R' L U2 R2 U R2 U R U L' U' R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi5-05": [
            AlgorithmOption(id: "lib-zbll-pi5-05-a1", label: "Shortest · Easy", algorithm: "l U2 l' U2 R' U2 R B2 U R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi5-05-a2", label: "Fast Alt", algorithm: "R B2 R' U2 R' U2 R B2 U R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi5-05-a3", label: "Balanced", algorithm: "U2 R U2 R' U2 R' F2 R F2 U L' U L", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi5-06": [
            AlgorithmOption(id: "lib-zbll-pi5-06-a1", label: "Shortest · Easy", algorithm: "U' R U R' U F2 R U2 R' U2 R' F2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi5-07": [
            AlgorithmOption(id: "lib-zbll-pi5-07-a1", label: "Shortest · Easy", algorithm: "U' R' U2 R U R' U R2 U' L' U R' U' L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi5-07-a2", label: "Fast Alt", algorithm: "U' R' U2 R U R' U R2 U' r' F R' F' r", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi5-07-a3", label: "Balanced", algorithm: "U' R2 B2 R2 U R U R B2 R2 U' R B2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi5-07-a4", label: "Alt 4", algorithm: "U2 R2 D' R U' R' D R U' R U R' U' R U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi5-08": [
            AlgorithmOption(id: "lib-zbll-pi5-08-a1", label: "Shortest · Easy", algorithm: "U' L U' R' U L' U' R2 U R' U R U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi5-08-a2", label: "Fast Alt", algorithm: "U' R' F2 R U' R2 F2 R U R U R2 F2 R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi5-08-a3", label: "Balanced", algorithm: "U R U R' U R U' R' U R U' R D R' U' R D' R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi5-09": [
            AlgorithmOption(id: "lib-zbll-pi5-09-a1", label: "Shortest · Easy", algorithm: "R U R' U' l' U R2 x' U R' U' R U R' U' F'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi5-09-a2", label: "Fast Alt", algorithm: "R U R' U' R' F R2 U R' U' R U R' U' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi5-10": [
            AlgorithmOption(id: "lib-zbll-pi5-10-a1", label: "Shortest · Easy", algorithm: "U2 R' U' R U' R' U' R U' x' U L' U L U2 R U' R' U x", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi5-11": [
            AlgorithmOption(id: "lib-zbll-pi5-11-a1", label: "Shortest · Easy", algorithm: "R U2 R' U' R U R' U2 L' U R U' M' x'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi5-12": [
            AlgorithmOption(id: "lib-zbll-pi5-12-a1", label: "Shortest · Easy", algorithm: "U' x' M' U' R U L' U2 R' U R U' R' U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi5-12-a2", label: "Fast Alt", algorithm: "U' L R' U' R U L' U2 R' U R U' R' U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi5-12-a3", label: "Balanced", algorithm: "U F' R U2 R' U2 R' F R U2 R U' R' U R U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi5-12-a4", label: "Alt 4", algorithm: "U' R' U' R U' R' U R U' R2 D' R U R' D R U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi6-01": [
            AlgorithmOption(id: "lib-zbll-pi6-01-a1", label: "Shortest · Easy", algorithm: "L' U L' U2 L' U L U' R U' L U L R' U2 L2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi6-01-a2", label: "Fast Alt", algorithm: "U B U' B' U' R' U R' U' F U R2 U' R' F' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi6-01-a3", label: "Balanced", algorithm: "U' R U R' U R U' R' U F2 r U2 r' U' r' F r", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi6-01-a4", label: "Alt 4", algorithm: "R' U' R U R U2 R' U2 R D R' U R D' U' R2 U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi6-02": [
            AlgorithmOption(id: "lib-zbll-pi6-02-a1", label: "Shortest · Easy", algorithm: "L' U2 R U' L U' R' U' R U2 L' U M' x'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi6-02-a2", label: "Fast Alt", algorithm: "L U' R U R' L' U2 R U2 R' U R U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi6-02-a3", label: "Balanced", algorithm: "R U' L' U R' U' L U' R U' L' U R' U' L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi6-02-a4", label: "Alt 4", algorithm: "U F U R U2 R' U2 R U R2 F' R U2 R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi6-03": [
            AlgorithmOption(id: "lib-zbll-pi6-03-a1", label: "Shortest · Easy", algorithm: "U' R U2 R F2 R2 U' R U' R' U R2 F2 R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi6-03-a2", label: "Fast Alt", algorithm: "U' R U2 R' U L U' R' U' R2 U' R2 U2 R L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi6-03-a3", label: "Balanced", algorithm: "R U' R' U' R U' R' U R U R' U R' F' R U R U' R' F", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi6-04": [
            AlgorithmOption(id: "lib-zbll-pi6-04-a1", label: "Shortest · Easy", algorithm: "R L' U2 R2 U' R2 U' R' U' L U R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi6-05": [
            AlgorithmOption(id: "lib-zbll-pi6-05-a1", label: "Shortest · Easy", algorithm: "R' F2 R U2 R U2 R' F2 U' R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi6-05-a2", label: "Fast Alt", algorithm: "R' U' R U' R' U2 R U' L' U R U' L U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi6-06": [
            AlgorithmOption(id: "lib-zbll-pi6-06-a1", label: "Shortest · Easy", algorithm: "U R' U' R U' B2 R' U2 R U2 l U2 l'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi6-06-a2", label: "Fast Alt", algorithm: "U' R U2 R' U2 R2 F2 R2 U R U' R F2 R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi6-07": [
            AlgorithmOption(id: "lib-zbll-pi6-07-a1", label: "Shortest · Easy", algorithm: "U R U2 R' U' R U' R2 U L U' R U L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi6-07-a2", label: "Fast Alt", algorithm: "U R2 F2 R2 U' R' U' R' F2 R2 U R' F2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi6-08": [
            AlgorithmOption(id: "lib-zbll-pi6-08-a1", label: "Shortest · Easy", algorithm: "U L' U R U' L U R2 U' R U' R' U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi6-08-a2", label: "Fast Alt", algorithm: "U R B2 R' U R2 B2 R' U' R' U' R2 B2 R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi6-08-a3", label: "Balanced", algorithm: "U' R' U' R U' R' U R U' R' U R' D' R U R' D R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi6-09": [
            AlgorithmOption(id: "lib-zbll-pi6-09-a1", label: "Shortest · Easy", algorithm: "U F U R U' R' U R U' R2 F' R U R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi6-09-a2", label: "Fast Alt", algorithm: "U' R U' R U2 R U2 R2 U R' F2 R' U R' U' R2 F2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi6-09-a3", label: "Balanced", algorithm: "R U R' U R' F R2 U' R' U' R U R' F' U R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi6-10": [
            AlgorithmOption(id: "lib-zbll-pi6-10-a1", label: "Shortest · Easy", algorithm: "R U R' U R U2 R' U' R L' U R' U' L U2 R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi6-11": [
            AlgorithmOption(id: "lib-zbll-pi6-11-a1", label: "Shortest · Easy", algorithm: "R' U2 R U R' U' R U2 L U' R' U R L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-pi6-11-a2", label: "Fast Alt", algorithm: "U2 L' U2 L U L' U' L U2 R U' L' U M' x'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pi6-12": [
            AlgorithmOption(id: "lib-zbll-pi6-12-a1", label: "Shortest · Easy", algorithm: "U R L' U R' U' L U2 R U' R' U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h1-01": [
            AlgorithmOption(id: "lib-zbll-h1-01-a1", label: "Shortest · Easy", algorithm: "R U2 R' U' R U' R' U' R' U' R U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h1-02": [
            AlgorithmOption(id: "lib-zbll-h1-02-a1", label: "Shortest · Easy", algorithm: "R' U2 R U R' U R U R U R' U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h1-03": [
            AlgorithmOption(id: "lib-zbll-h1-03-a1", label: "Shortest · Easy", algorithm: "U R' U' R U' R' U R U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h1-04": [
            AlgorithmOption(id: "lib-zbll-h1-04-a1", label: "Shortest · Easy", algorithm: "U' R U R' U R U' R' U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h1-05": [
            AlgorithmOption(id: "lib-zbll-h1-05-a1", label: "Shortest · Easy", algorithm: "R' U2 R U R' U' R U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h1-06": [
            AlgorithmOption(id: "lib-zbll-h1-06-a1", label: "Shortest · Easy", algorithm: "R U2 R' U' R U R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h1-07": [
            AlgorithmOption(id: "lib-zbll-h1-07-a1", label: "Shortest · Easy", algorithm: "U R U R' U R U' R' U R U' R' U R' U' R2 U' R' U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h1-08": [
            AlgorithmOption(id: "lib-zbll-h1-08-a1", label: "Shortest · Easy", algorithm: "U R U R' U R U2 R' U' R' U2 R U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h2-01": [
            AlgorithmOption(id: "lib-zbll-h2-01-a1", label: "Shortest · Easy", algorithm: "U x' U' R U' R' U R' F2 R U' R U R' U x", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h2-02": [
            AlgorithmOption(id: "lib-zbll-h2-02-a1", label: "Shortest · Easy", algorithm: "F U R U' R' U R U' R' U R U' R' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h2-03": [
            AlgorithmOption(id: "lib-zbll-h2-03-a1", label: "Shortest · Easy", algorithm: "R U R' y' U R' U R U' R2 F R F' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h2-04": [
            AlgorithmOption(id: "lib-zbll-h2-04-a1", label: "Shortest · Easy", algorithm: "R' U' R y U' R U' R' U R l U' R' U l'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h2-05": [
            AlgorithmOption(id: "lib-zbll-h2-05-a1", label: "Shortest · Easy", algorithm: "F R U R' U' R U R' U' F' U R' F' U' F U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h2-06": [
            AlgorithmOption(id: "lib-zbll-h2-06-a1", label: "Shortest · Easy", algorithm: "R' U' R U' R' U2 R U R' U' R U R' F' R U R' U' R' F R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h2-07": [
            AlgorithmOption(id: "lib-zbll-h2-07-a1", label: "Shortest · Easy", algorithm: "U L' U L U' L' U' L U R' U' R U L' U' L U2 R' U' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h2-08": [
            AlgorithmOption(id: "lib-zbll-h2-08-a1", label: "Shortest · Easy", algorithm: "U R U' R' U R U R' U' L U L' U' R U R' U2 L U L'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h3-01": [
            AlgorithmOption(id: "lib-zbll-h3-01-a1", label: "Shortest · Easy", algorithm: "U2 R U R' U R U2 R' F R U' R' U' R U2 R' U' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h3-02": [
            AlgorithmOption(id: "lib-zbll-h3-02-a1", label: "Shortest · Easy", algorithm: "l U' R U R' l' U r U' r' U r U r'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h3-03": [
            AlgorithmOption(id: "lib-zbll-h3-03-a1", label: "Shortest · Easy", algorithm: "U2 R' F R' F' R2 U' r' U r U' r' U' r", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h3-04": [
            AlgorithmOption(id: "lib-zbll-h3-04-a1", label: "Shortest · Easy", algorithm: "U R' U' R U' R' U' L U' R U L'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h3-05": [
            AlgorithmOption(id: "lib-zbll-h3-05-a1", label: "Shortest · Easy", algorithm: "U R U R' U R U L' U R' U' L", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h3-06": [
            AlgorithmOption(id: "lib-zbll-h3-06-a1", label: "Shortest · Easy", algorithm: "U' R' U' R U' R U R2 U R2 U L' U R' U' L", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h3-07": [
            AlgorithmOption(id: "lib-zbll-h3-07-a1", label: "Shortest · Easy", algorithm: "U' R U R' U R' U' R2 U' R2 U' L U' R U L'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h3-08": [
            AlgorithmOption(id: "lib-zbll-h3-08-a1", label: "Shortest · Easy", algorithm: "R U2 R2 U' R' D R' U' R D' R U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h3-09": [
            AlgorithmOption(id: "lib-zbll-h3-09-a1", label: "Shortest · Easy", algorithm: "R U2 R' U' R2 D R' U R D' R2 U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h3-10": [
            AlgorithmOption(id: "lib-zbll-h3-10-a1", label: "Shortest · Easy", algorithm: "U2 R U R' U' L' U2 R U2 R' U L U' r' F2 r", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h3-11": [
            AlgorithmOption(id: "lib-zbll-h3-11-a1", label: "Shortest · Easy", algorithm: "U' R2 D' R U' R' D R2 U' R2 D' R U2 R' D R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h3-12": [
            AlgorithmOption(id: "lib-zbll-h3-12-a1", label: "Shortest · Easy", algorithm: "U' R2 D R' U R D' R2 U R2 D R' U2 R D' R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h4-01": [
            AlgorithmOption(id: "lib-zbll-h4-01-a1", label: "Shortest · Easy", algorithm: "U2 F R' F' r U R U' r2 F2 r U r' F r", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h4-02": [
            AlgorithmOption(id: "lib-zbll-h4-02-a1", label: "Shortest · Easy", algorithm: "U R U R' U' R' F R U R U' R' F' R U R' U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h4-03": [
            AlgorithmOption(id: "lib-zbll-h4-03-a1", label: "Shortest · Easy", algorithm: "R' U2 R U' L U2 R' U2 R U2 L' R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h4-04": [
            AlgorithmOption(id: "lib-zbll-h4-04-a1", label: "Shortest · Easy", algorithm: "R U2 R' U L' U2 R U2 R' U2 L R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h4-05": [
            AlgorithmOption(id: "lib-zbll-h4-05-a1", label: "Shortest · Easy", algorithm: "U' F U' R U2 R' U2 R U' R' U' R U R' U F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h4-06": [
            AlgorithmOption(id: "lib-zbll-h4-06-a1", label: "Shortest · Easy", algorithm: "U' R' F R U R' U' F' R U' R' U R' F R F' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h4-07": [
            AlgorithmOption(id: "lib-zbll-h4-07-a1", label: "Shortest · Easy", algorithm: "U' R U2 R' U' R U' R D' R U' R' D R U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h4-08": [
            AlgorithmOption(id: "lib-zbll-h4-08-a1", label: "Shortest · Easy", algorithm: "R U2 R2 F U' R2 U' R2 U F' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h4-09": [
            AlgorithmOption(id: "lib-zbll-h4-09-a1", label: "Shortest · Easy", algorithm: "U2 R' U2 R U2 R2 F' R U R U' R' F U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h4-10": [
            AlgorithmOption(id: "lib-zbll-h4-10-a1", label: "Shortest · Easy", algorithm: "U' F B' R2 B R2 U' R2 U' R2 U R2 F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h4-11": [
            AlgorithmOption(id: "lib-zbll-h4-11-a1", label: "Shortest · Easy", algorithm: "U2 F R U R' U' R' F' U2 R U R' U R2 U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-h4-12": [
            AlgorithmOption(id: "lib-zbll-h4-12-a1", label: "Shortest · Easy", algorithm: "U F R U' R' U R U2 R' U' R U R' U' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s1-01": [
            AlgorithmOption(id: "lib-zbll-s1-01-a1", label: "Shortest · Easy", algorithm: "R U R' U R' D' R L F2 L' U2 R2 D R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-s1-01-a2", label: "Fast Alt", algorithm: "U' R' U R2 U R' U R U2 R U2 R U R' U R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-s1-01-a3", label: "Balanced", algorithm: "U' R U2 R' U' R U' R' U' R U2 R2 U' R2 U' R2 U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s1-02": [
            AlgorithmOption(id: "lib-zbll-s1-02-a1", label: "Shortest · Easy", algorithm: "R' U2 R2 U2 R2 U' R2 U' R2 U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-s1-02-a2", label: "Fast Alt", algorithm: "U' R' U2 R2 U R U' R' U R U R2 U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s1-03": [
            AlgorithmOption(id: "lib-zbll-s1-03-a1", label: "Shortest · Easy", algorithm: "R U R' U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s1-04": [
            AlgorithmOption(id: "lib-zbll-s1-04-a1", label: "Shortest · Easy", algorithm: "U' R' U2 R U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s1-05": [
            AlgorithmOption(id: "lib-zbll-s1-05-a1", label: "Shortest · Easy", algorithm: "R U R2 U' R2 U' R2 U2 R2 U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s1-06": [
            AlgorithmOption(id: "lib-zbll-s1-06-a1", label: "Shortest · Easy", algorithm: "L' U' L U' L U L2 U L2 U2 L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-s1-06-a2", label: "Fast Alt", algorithm: "U' R' U2 R2 U R2 U R U' R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-s1-06-a3", label: "Balanced", algorithm: "U2 R' U' R U' R U R2 U R2 U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s1-07": [
            AlgorithmOption(id: "lib-zbll-s1-07-a1", label: "Shortest · Easy", algorithm: "R U R' U R2 U R U R2 U' R' U' R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-s1-07-a2", label: "Fast Alt", algorithm: "U' R U R' U' R' U2 R U R U' R' U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s1-08": [
            AlgorithmOption(id: "lib-zbll-s1-08-a1", label: "Shortest · Easy", algorithm: "U' R' U2 R2 U R U R U' R' U' R2 U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-s1-08-a2", label: "Fast Alt", algorithm: "U' R' U' R U R U R' U' R' U R U R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s1-09": [
            AlgorithmOption(id: "lib-zbll-s1-09-a1", label: "Shortest · Easy", algorithm: "U' R2 U' R2 U' R U2 R U' R' U' R U R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-s1-09-a2", label: "Fast Alt", algorithm: "R U R' U R U' R' U R' U' R2 U' R' U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s1-10": [
            AlgorithmOption(id: "lib-zbll-s1-10-a1", label: "Shortest · Easy", algorithm: "R U R' U R U R U R U R U' R' U' R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s1-11": [
            AlgorithmOption(id: "lib-zbll-s1-11-a1", label: "Shortest · Easy", algorithm: "U R U R' U R' U' R2 U' R' U R' U' R U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s1-12": [
            AlgorithmOption(id: "lib-zbll-s1-12-a1", label: "Shortest · Easy", algorithm: "U' R2 U' R2 U' R' U2 R U' R' U' R' U R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-s1-12-a2", label: "Fast Alt", algorithm: "R U R' U' R' U2 R U R' U R U' R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-s1-12-a3", label: "Balanced", algorithm: "U2 R U' R' U' R U2 R' U2 R U R' U2 R U R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-s1-12-a4", label: "Alt 4", algorithm: "R U R' U R U' R' U R' U' R' U R U' R' U' R2 U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s2-01": [
            AlgorithmOption(id: "lib-zbll-s2-01-a1", label: "Shortest · Easy", algorithm: "F U' R' U R U F' R U R2 U R2 U2 R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-s2-01-a2", label: "Fast Alt", algorithm: "U' R U' L U' L2 U R' U' R L2 U L' U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s2-02": [
            AlgorithmOption(id: "lib-zbll-s2-02-a1", label: "Shortest · Easy", algorithm: "U R' D' R U' R' D R U2 R U R' U2 R U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s2-03": [
            AlgorithmOption(id: "lib-zbll-s2-03-a1", label: "Shortest · Easy", algorithm: "R' U2 R U R' U' R F U' R' U' R U F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s2-04": [
            AlgorithmOption(id: "lib-zbll-s2-04-a1", label: "Shortest · Easy", algorithm: "R' U R U2 R' U R U2 R D R' U' R D' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s2-05": [
            AlgorithmOption(id: "lib-zbll-s2-05-a1", label: "Shortest · Easy", algorithm: "L' U2 R U' R' U2 L U R U' R' U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s2-06": [
            AlgorithmOption(id: "lib-zbll-s2-06-a1", label: "Shortest · Easy", algorithm: "U F R U R' U' R U R2 U' F' U R U R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s2-07": [
            AlgorithmOption(id: "lib-zbll-s2-07-a1", label: "Shortest · Easy", algorithm: "F R U' R2 U2 R U R' U R2 U R' F'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-s2-07-a2", label: "Fast Alt", algorithm: "U2 R U R' F' R U R' U R U2 R' F R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s2-08": [
            AlgorithmOption(id: "lib-zbll-s2-08-a1", label: "Shortest · Easy", algorithm: "U R U2 L' R' U2 R U2 R' U2 L U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s2-09": [
            AlgorithmOption(id: "lib-zbll-s2-09-a1", label: "Shortest · Easy", algorithm: "U' R U' R2 U2 D' R U R' U D R2 U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s2-10": [
            AlgorithmOption(id: "lib-zbll-s2-10-a1", label: "Shortest · Easy", algorithm: "U F U R' F R F' R U' R' U R U' R' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s2-11": [
            AlgorithmOption(id: "lib-zbll-s2-11-a1", label: "Shortest · Easy", algorithm: "R U R' U' L' U R U' L U' L' U R' U' L", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s2-12": [
            AlgorithmOption(id: "lib-zbll-s2-12-a1", label: "Shortest · Easy", algorithm: "U2 r' F2 R F' r U' R' U r' F r U2 R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s3-01": [
            AlgorithmOption(id: "lib-zbll-s3-01-a1", label: "Shortest · Easy", algorithm: "R U' L' U R' U' L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-s3-01-a2", label: "Fast Alt", algorithm: "U' M' U R U' r' F R' F' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-s3-01-a3", label: "Balanced", algorithm: "U' r' R U R U' L' U R' U' R' r2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-s3-01-a4", label: "Alt 4", algorithm: "U2 R U R' F' R U R' U' R' F R U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s3-02": [
            AlgorithmOption(id: "lib-zbll-s3-02-a1", label: "Shortest · Easy", algorithm: "U R' U2 R U R' U' R' D' R U2 R' D R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s3-03": [
            AlgorithmOption(id: "lib-zbll-s3-03-a1", label: "Shortest · Easy", algorithm: "U' R' D U' R' U R U2 D' R2 U R' U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s3-04": [
            AlgorithmOption(id: "lib-zbll-s3-04-a1", label: "Shortest · Easy", algorithm: "U R' U' R' U R2 D' U2 R U R' U' D R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s3-05": [
            AlgorithmOption(id: "lib-zbll-s3-05-a1", label: "Shortest · Easy", algorithm: "R2 D R' U2 R D' R' U' R' U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s3-06": [
            AlgorithmOption(id: "lib-zbll-s3-06-a1", label: "Shortest · Easy", algorithm: "D' R U R' U R U' R' U' D R2 U' R U' R' U R' U R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s3-07": [
            AlgorithmOption(id: "lib-zbll-s3-07-a1", label: "Shortest · Easy", algorithm: "R U R' U R U R' U' R U R D R' U' R D' R' U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s3-08": [
            AlgorithmOption(id: "lib-zbll-s3-08-a1", label: "Shortest · Easy", algorithm: "U' R' U2 R U R' U' R' D' R U' R' D R U R U' R' U' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s3-09": [
            AlgorithmOption(id: "lib-zbll-s3-09-a1", label: "Shortest · Easy", algorithm: "U' R' U2 F' R U R' U' R' F R U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s3-10": [
            AlgorithmOption(id: "lib-zbll-s3-10-a1", label: "Shortest · Easy", algorithm: "R2 U R U R' U' R' U' R' L' U R' U' L", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s3-11": [
            AlgorithmOption(id: "lib-zbll-s3-11-a1", label: "Shortest · Easy", algorithm: "U R U2 R' U2 R' F R2 U R' U' R U R' U' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s3-12": [
            AlgorithmOption(id: "lib-zbll-s3-12-a1", label: "Shortest · Easy", algorithm: "R U R' U R U' R' U' R' F R2 U' R' U' R U R' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s4-01": [
            AlgorithmOption(id: "lib-zbll-s4-01-a1", label: "Shortest · Easy", algorithm: "R' D R2 D' R2 U R2 D R2 D' R2 U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s4-02": [
            AlgorithmOption(id: "lib-zbll-s4-02-a1", label: "Shortest · Easy", algorithm: "U' R U R' U R U' R D R' U' R D' R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s4-03": [
            AlgorithmOption(id: "lib-zbll-s4-03-a1", label: "Shortest · Easy", algorithm: "U2 R U' R' U' R U' R' U2 R U R2 D' R U2 R' D R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s4-04": [
            AlgorithmOption(id: "lib-zbll-s4-04-a1", label: "Shortest · Easy", algorithm: "U F U R U' R' U R U' l U' R2 D' R U R' x", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s4-05": [
            AlgorithmOption(id: "lib-zbll-s4-05-a1", label: "Shortest · Easy", algorithm: "U2 R2 D' R U' R' D R U' R U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s4-06": [
            AlgorithmOption(id: "lib-zbll-s4-06-a1", label: "Shortest · Easy", algorithm: "U R U2 R' L' U2 R U R' U2 L R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s4-07": [
            AlgorithmOption(id: "lib-zbll-s4-07-a1", label: "Shortest · Easy", algorithm: "R' D' R U R' D R2 U' R' U R U R' U' R U2 R' U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s4-08": [
            AlgorithmOption(id: "lib-zbll-s4-08-a1", label: "Shortest · Easy", algorithm: "R U' R' U' R U R D R' U2 R D' R2 U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s4-09": [
            AlgorithmOption(id: "lib-zbll-s4-09-a1", label: "Shortest · Easy", algorithm: "U' R' U2 R' D' R U R' D R U' R U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s4-10": [
            AlgorithmOption(id: "lib-zbll-s4-10-a1", label: "Shortest · Easy", algorithm: "U R' U' R U' R2 F' R U R U' R' F U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s4-11": [
            AlgorithmOption(id: "lib-zbll-s4-11-a1", label: "Shortest · Easy", algorithm: "U2 R U R' U R' D' R U R' D R U' R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s4-12": [
            AlgorithmOption(id: "lib-zbll-s4-12-a1", label: "Shortest · Easy", algorithm: "U2 R U2 R' U' R U R' U' R U R D R' U2 R D' R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s5-01": [
            AlgorithmOption(id: "lib-zbll-s5-01-a1", label: "Shortest · Easy", algorithm: "f R' F' R U2 R U2 R' U2 S'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s5-02": [
            AlgorithmOption(id: "lib-zbll-s5-02-a1", label: "Shortest · Easy", algorithm: "U R' D' R U R' D R2 U R' U2 R U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s5-03": [
            AlgorithmOption(id: "lib-zbll-s5-03-a1", label: "Shortest · Easy", algorithm: "R' D R' U R D' U R U' R' U' R2 U R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s5-04": [
            AlgorithmOption(id: "lib-zbll-s5-04-a1", label: "Shortest · Easy", algorithm: "U R' U2 R U R2 D' R U' R' D R U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s5-05": [
            AlgorithmOption(id: "lib-zbll-s5-05-a1", label: "Shortest · Easy", algorithm: "U2 R2 D' r U2 r' D R2 U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s5-06": [
            AlgorithmOption(id: "lib-zbll-s5-06-a1", label: "Shortest · Easy", algorithm: "R' U2 R U R' U R' D' R U2 R' D R U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s5-07": [
            AlgorithmOption(id: "lib-zbll-s5-07-a1", label: "Shortest · Easy", algorithm: "R L' U R' U' L U2 R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s5-08": [
            AlgorithmOption(id: "lib-zbll-s5-08-a1", label: "Shortest · Easy", algorithm: "U2 R2 D' R U2 R' D R2 U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s5-09": [
            AlgorithmOption(id: "lib-zbll-s5-09-a1", label: "Shortest · Easy", algorithm: "R2 F R U R U' R' F' R U' R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s5-10": [
            AlgorithmOption(id: "lib-zbll-s5-10-a1", label: "Shortest · Easy", algorithm: "U R U R' U R' U' R' D' R U R' D R' U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s5-11": [
            AlgorithmOption(id: "lib-zbll-s5-11-a1", label: "Shortest · Easy", algorithm: "U' R' U' F U' R2 U R2 U F' R U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s5-12": [
            AlgorithmOption(id: "lib-zbll-s5-12-a1", label: "Shortest · Easy", algorithm: "U' R' U' R' D' R U' R' D R' U R2 U R U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s6-01": [
            AlgorithmOption(id: "lib-zbll-s6-01-a1", label: "Shortest · Easy", algorithm: "U2 R U R' U' R U R2 D' R U2 R' D R2 U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s6-02": [
            AlgorithmOption(id: "lib-zbll-s6-02-a1", label: "Shortest · Easy", algorithm: "R U R' U R U' R2 F' R U R U' R' F R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s6-03": [
            AlgorithmOption(id: "lib-zbll-s6-03-a1", label: "Shortest · Easy", algorithm: "U2 R U R' U R2 D r' U2 r D' R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s6-04": [
            AlgorithmOption(id: "lib-zbll-s6-04-a1", label: "Shortest · Easy", algorithm: "R' U R U2 R' U R2 D R' U R D' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-s6-04-a2", label: "Fast Alt", algorithm: "U L' U R U' L U' R2 U' R2 U' R2 U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-s6-04-a3", label: "Balanced", algorithm: "U' R' U' R U R2 F' R U R U' R' F U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s6-05": [
            AlgorithmOption(id: "lib-zbll-s6-05-a1", label: "Shortest · Easy", algorithm: "U' R' U' R U R2 U' R' U' R U D' R U R' D R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s6-06": [
            AlgorithmOption(id: "lib-zbll-s6-06-a1", label: "Shortest · Easy", algorithm: "U2 R U R' U R2 D R' U2 R D' R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s6-07": [
            AlgorithmOption(id: "lib-zbll-s6-07-a1", label: "Shortest · Easy", algorithm: "U2 R' U2 R U2 L U' R' U L' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s6-08": [
            AlgorithmOption(id: "lib-zbll-s6-08-a1", label: "Shortest · Easy", algorithm: "R U2 R D R' U2 R D' R' U R' U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s6-09": [
            AlgorithmOption(id: "lib-zbll-s6-09-a1", label: "Shortest · Easy", algorithm: "F R' U' R2 U' R2 U2 R2 U' R' F'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-s6-09-a2", label: "Fast Alt", algorithm: "R U R2 F' R U2 R U2 R' F R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s6-10": [
            AlgorithmOption(id: "lib-zbll-s6-10-a1", label: "Shortest · Easy", algorithm: "U R U R' U' R U R2 D' R U R' D R U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s6-11": [
            AlgorithmOption(id: "lib-zbll-s6-11-a1", label: "Shortest · Easy", algorithm: "F' R U R' U R U2 R' F U R U' R' U2 R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-s6-12": [
            AlgorithmOption(id: "lib-zbll-s6-12-a1", label: "Shortest · Easy", algorithm: "U R' F R U R' U' R' F' D' R U R' D R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as1-01": [
            AlgorithmOption(id: "lib-zbll-as1-01-a1", label: "Shortest · Easy", algorithm: "U R U' R2 U' R U' R' U2 R' U2 R' U' R U' R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-as1-01-a2", label: "Fast Alt", algorithm: "U R U2 R' U' R U' R' U' R' U R' U' R' U' R' U R U R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as1-02": [
            AlgorithmOption(id: "lib-zbll-as1-02-a1", label: "Shortest · Easy", algorithm: "U R U2 R2 U' R' U R U' R' U' R2 U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as1-03": [
            AlgorithmOption(id: "lib-zbll-as1-03-a1", label: "Shortest · Easy", algorithm: "R' U' R U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as1-04": [
            AlgorithmOption(id: "lib-zbll-as1-04-a1", label: "Shortest · Easy", algorithm: "U R U2 R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as1-05": [
            AlgorithmOption(id: "lib-zbll-as1-05-a1", label: "Shortest · Easy", algorithm: "R' U' R2 U R2 U R2 U2 R2 U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as1-06": [
            AlgorithmOption(id: "lib-zbll-as1-06-a1", label: "Shortest · Easy", algorithm: "U2 R U R' U R' U' R2 U' R2 U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as1-07": [
            AlgorithmOption(id: "lib-zbll-as1-07-a1", label: "Shortest · Easy", algorithm: "R' U' R U' R2 U' R' U' R2 U R U R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-as1-07-a2", label: "Fast Alt", algorithm: "U R' U' R U R U2 R' U' R' U R U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as1-08": [
            AlgorithmOption(id: "lib-zbll-as1-08-a1", label: "Shortest · Easy", algorithm: "U R U2 R2 U' R' U' R' U R U R2 U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-as1-08-a2", label: "Fast Alt", algorithm: "U R U R' U' R' U' R U R U' R' U' R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as1-09": [
            AlgorithmOption(id: "lib-zbll-as1-09-a1", label: "Shortest · Easy", algorithm: "U R U R' U R' U' R U R' U' R2 U' R2 U R U' R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as1-10": [
            AlgorithmOption(id: "lib-zbll-as1-10-a1", label: "Shortest · Easy", algorithm: "U' R2 F2 R' U2 R' U' R U' R F2 R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-as1-10-a2", label: "Fast Alt", algorithm: "R' U' R U' R' U' R' U' R' U' R' U R U R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as1-11": [
            AlgorithmOption(id: "lib-zbll-as1-11-a1", label: "Shortest · Easy", algorithm: "U R2 U' R' U R U R' U2 R' U R2 U R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-as1-11-a2", label: "Fast Alt", algorithm: "U R U R' U' R U R2 U' R2 U' R' U R U' R' U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as1-12": [
            AlgorithmOption(id: "lib-zbll-as1-12-a1", label: "Shortest · Easy", algorithm: "U R2 U R2 U R U2 R' U R U R U' R2", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-as1-12-a2", label: "Fast Alt", algorithm: "U2 R U R' U R' U' R' U R U' R' U' R' U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as2-01": [
            AlgorithmOption(id: "lib-zbll-as2-01-a1", label: "Shortest · Easy", algorithm: "U L U' R U' L' R2 U L U' R2 U R' U L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-as2-01-a2", label: "Fast Alt", algorithm: "U' R U' L U' R' L2 U R U' L2 U L' U R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-as2-01-a3", label: "Balanced", algorithm: "U' R U2 R2 U' R2 U' R' F U' R' U' R U F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as2-02": [
            AlgorithmOption(id: "lib-zbll-as2-02-a1", label: "Shortest · Easy", algorithm: "L' U' L U' R U' L' U R' U2 L", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-as2-02-a2", label: "Fast Alt", algorithm: "U2 R' U' R U' L U' R' U L' U2 R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-as2-02-a3", label: "Balanced", algorithm: "U' R D R' U R D' R' U2 R' U' R U2 R' U' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as2-03": [
            AlgorithmOption(id: "lib-zbll-as2-03-a1", label: "Shortest · Easy", algorithm: "U' R U2 R' U' R U R' L' U R U' L U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as2-04": [
            AlgorithmOption(id: "lib-zbll-as2-04-a1", label: "Shortest · Easy", algorithm: "R U2 L' U R' U' L U' R U' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-as2-04-a2", label: "Fast Alt", algorithm: "R U' R' U2 R U' R' U2 R' D' R U R' D R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as2-05": [
            AlgorithmOption(id: "lib-zbll-as2-05-a1", label: "Shortest · Easy", algorithm: "U' F U' R' U R U F' R' U R U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as2-06": [
            AlgorithmOption(id: "lib-zbll-as2-06-a1", label: "Shortest · Easy", algorithm: "U R U R' U L' U2 R U2 R' U2 R L U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as2-07": [
            AlgorithmOption(id: "lib-zbll-as2-07-a1", label: "Shortest · Easy", algorithm: "U2 F R U' R2 U' R U' R' U2 R2 U R' F'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-as2-07-a2", label: "Fast Alt", algorithm: "R U R' F' R U2 R' U' R U' R' F R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as2-08": [
            AlgorithmOption(id: "lib-zbll-as2-08-a1", label: "Shortest · Easy", algorithm: "R U R' U' R' U' F U R2 U' R' U R U' R' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as2-09": [
            AlgorithmOption(id: "lib-zbll-as2-09-a1", label: "Shortest · Easy", algorithm: "U R' U R2 U2 D R' U' R U' D' R2 U' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as2-10": [
            AlgorithmOption(id: "lib-zbll-as2-10-a1", label: "Shortest · Easy", algorithm: "R' U R U R' U r U' R' U R U r' R' F R F' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as2-11": [
            AlgorithmOption(id: "lib-zbll-as2-11-a1", label: "Shortest · Easy", algorithm: "z D' R' D R U R' D' R U' R U R' D R U' z'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as2-12": [
            AlgorithmOption(id: "lib-zbll-as2-12-a1", label: "Shortest · Easy", algorithm: "R U2 R' U' R U r' F r U2 R' U' r' F2 r", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as3-01": [
            AlgorithmOption(id: "lib-zbll-as3-01-a1", label: "Shortest · Easy", algorithm: "R' U L U' R U L'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-as3-01-a2", label: "Fast Alt", algorithm: "U2 L' U R U' L U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as3-02": [
            AlgorithmOption(id: "lib-zbll-as3-02-a1", label: "Shortest · Easy", algorithm: "U' R U2 R' U' R U R D R' U2 R D' R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as3-03": [
            AlgorithmOption(id: "lib-zbll-as3-03-a1", label: "Shortest · Easy", algorithm: "U R D' U R U' R' U2 D R2 U' R U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as3-04": [
            AlgorithmOption(id: "lib-zbll-as3-04-a1", label: "Shortest · Easy", algorithm: "U' R U R U' R2 D U2 R' U' R U D' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as3-05": [
            AlgorithmOption(id: "lib-zbll-as3-05-a1", label: "Shortest · Easy", algorithm: "R2 D' R U2 R' D R U R U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as3-06": [
            AlgorithmOption(id: "lib-zbll-as3-06-a1", label: "Shortest · Easy", algorithm: "D R' U' R U' R' U R U D' R2 U R' U R U' R U' R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as3-07": [
            AlgorithmOption(id: "lib-zbll-as3-07-a1", label: "Shortest · Easy", algorithm: "R' U' R U' R' U' R U R' U' R' D' R U R' D R U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as3-08": [
            AlgorithmOption(id: "lib-zbll-as3-08-a1", label: "Shortest · Easy", algorithm: "U R U2 R' U' R U R D R' U R D' R' U' R' U R U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as3-09": [
            AlgorithmOption(id: "lib-zbll-as3-09-a1", label: "Shortest · Easy", algorithm: "U2 F U R U' R' U R U' R2 F' R U2 R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as3-10": [
            AlgorithmOption(id: "lib-zbll-as3-10-a1", label: "Shortest · Easy", algorithm: "U2 F R U' R' U R U R2 F' R U R U R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as3-11": [
            AlgorithmOption(id: "lib-zbll-as3-11-a1", label: "Shortest · Easy", algorithm: "U2 R' U2 R' F' R U R U' R' F U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as3-12": [
            AlgorithmOption(id: "lib-zbll-as3-12-a1", label: "Shortest · Easy", algorithm: "U2 L' U R U' L R U R U R U' R' U' R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as4-01": [
            AlgorithmOption(id: "lib-zbll-as4-01-a1", label: "Shortest · Easy", algorithm: "R D' R2 D R2 U' R2 D' R2 D R2 U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as4-02": [
            AlgorithmOption(id: "lib-zbll-as4-02-a1", label: "Shortest · Easy", algorithm: "U R' U' R U' R' U R' D' R U R' D R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as4-03": [
            AlgorithmOption(id: "lib-zbll-as4-03-a1", label: "Shortest · Easy", algorithm: "l U' R' D R2 U l' U R' U' R U R' U' F'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as4-04": [
            AlgorithmOption(id: "lib-zbll-as4-04-a1", label: "Shortest · Easy", algorithm: "U' R' D' R U2 R' D R2 U' R' U2 R U R' U R U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as4-05": [
            AlgorithmOption(id: "lib-zbll-as4-05-a1", label: "Shortest · Easy", algorithm: "U2 L' U R U' L2 U2 R' U R U2 L' R'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-as4-05-a2", label: "Fast Alt", algorithm: "U2 R2 D R' U R D' R' U R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as4-06": [
            AlgorithmOption(id: "lib-zbll-as4-06-a1", label: "Shortest · Easy", algorithm: "U R U2 R' L' U2 R U' R' U2 L R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as4-07": [
            AlgorithmOption(id: "lib-zbll-as4-07-a1", label: "Shortest · Easy", algorithm: "U' R U R' U' R' U' R U R U' R' U' R2 D' R U' R' D R U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as4-08": [
            AlgorithmOption(id: "lib-zbll-as4-08-a1", label: "Shortest · Easy", algorithm: "U' R U2 R' U' R2 D R' U2 R D' R' U' R' U R U R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as4-09": [
            AlgorithmOption(id: "lib-zbll-as4-09-a1", label: "Shortest · Easy", algorithm: "U R U2 R' U R' D' R U' R' D R U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as4-10": [
            AlgorithmOption(id: "lib-zbll-as4-10-a1", label: "Shortest · Easy", algorithm: "U' R2 D R' U2 R D' R' U' R' U R U' R' U R U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as4-11": [
            AlgorithmOption(id: "lib-zbll-as4-11-a1", label: "Shortest · Easy", algorithm: "U2 R' U' R U' R D R' U' R D' R' U R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as4-12": [
            AlgorithmOption(id: "lib-zbll-as4-12-a1", label: "Shortest · Easy", algorithm: "U2 R' U2 F' R U R' U' R' F R2 U R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as5-01": [
            AlgorithmOption(id: "lib-zbll-as5-01-a1", label: "Shortest · Easy", algorithm: "U' R U2 R2 D' R U2 R' D R2 U' R' U R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as5-02": [
            AlgorithmOption(id: "lib-zbll-as5-02-a1", label: "Shortest · Easy", algorithm: "R' U' F' R U R' U' R' F R2 U' R' U R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-as5-02-a2", label: "Fast Alt", algorithm: "U' R D R' U' R D' R2 U' R U2 R' U' R", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-as5-02-a3", label: "Balanced", algorithm: "U' R U' R' U2 L' U R U' L2 U' R' U L'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as5-03": [
            AlgorithmOption(id: "lib-zbll-as5-03-a1", label: "Shortest · Easy", algorithm: "R D' R U' R' D U' R' U R U R2 U' R' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as5-04": [
            AlgorithmOption(id: "lib-zbll-as5-04-a1", label: "Shortest · Easy", algorithm: "R U R' F' R U R' U' R' F R2 U R' U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as5-05": [
            AlgorithmOption(id: "lib-zbll-as5-05-a1", label: "Shortest · Easy", algorithm: "U2 R2 D r' U2 r D' R2 U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as5-06": [
            AlgorithmOption(id: "lib-zbll-as5-06-a1", label: "Shortest · Easy", algorithm: "R U2 R' U' R U' R D R' U2 R D' R' U2 R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as5-07": [
            AlgorithmOption(id: "lib-zbll-as5-07-a1", label: "Shortest · Easy", algorithm: "L R' U' R U L' U2 R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as5-08": [
            AlgorithmOption(id: "lib-zbll-as5-08-a1", label: "Shortest · Easy", algorithm: "U2 R2 D R' U2 R D' R2 U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as5-09": [
            AlgorithmOption(id: "lib-zbll-as5-09-a1", label: "Shortest · Easy", algorithm: "U F R U R2 U2 R2 U R2 U R F'", source: "AlgDB ZBLL"),
            AlgorithmOption(id: "lib-zbll-as5-09-a2", label: "Fast Alt", algorithm: "R U R' F' R U2 R' U2 R' F R2 U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as5-10": [
            AlgorithmOption(id: "lib-zbll-as5-10-a1", label: "Shortest · Easy", algorithm: "U' R' U' R U' R U R D R' U' R D' R U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as5-11": [
            AlgorithmOption(id: "lib-zbll-as5-11-a1", label: "Shortest · Easy", algorithm: "U R U R' U2 R U R' U' F' R U2 R' U' R U' R' F", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as5-12": [
            AlgorithmOption(id: "lib-zbll-as5-12-a1", label: "Shortest · Easy", algorithm: "R2 D' R U' R' D F R U R U' R' F' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as6-01": [
            AlgorithmOption(id: "lib-zbll-as6-01-a1", label: "Shortest · Easy", algorithm: "U' R U2 R' U' F' R U R' U' R' F R2 U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as6-02": [
            AlgorithmOption(id: "lib-zbll-as6-02-a1", label: "Shortest · Easy", algorithm: "U' R' U2 R' D' R U R' D R2 U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as6-03": [
            AlgorithmOption(id: "lib-zbll-as6-03-a1", label: "Shortest · Easy", algorithm: "U2 R' U' R U' R2 D' r U2 r' D R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as6-04": [
            AlgorithmOption(id: "lib-zbll-as6-04-a1", label: "Shortest · Easy", algorithm: "R U' R' U2 R U' R2 D' R U' R' D R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as6-05": [
            AlgorithmOption(id: "lib-zbll-as6-05-a1", label: "Shortest · Easy", algorithm: "U R U R' U' R2 U R U R' U' D R' U' R D' R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as6-06": [
            AlgorithmOption(id: "lib-zbll-as6-06-a1", label: "Shortest · Easy", algorithm: "U2 R' U' R U' R2 D' R U2 R' D R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as6-07": [
            AlgorithmOption(id: "lib-zbll-as6-07-a1", label: "Shortest · Easy", algorithm: "U2 R U2 R' U2 L' U R U' R' L", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as6-08": [
            AlgorithmOption(id: "lib-zbll-as6-08-a1", label: "Shortest · Easy", algorithm: "R' U2 R' D' R U2 R' D R U' R U' R' U2 R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as6-09": [
            AlgorithmOption(id: "lib-zbll-as6-09-a1", label: "Shortest · Easy", algorithm: "R' U' R U R' F R U R' U' R' F' R2", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as6-10": [
            AlgorithmOption(id: "lib-zbll-as6-10-a1", label: "Shortest · Easy", algorithm: "U R U2 R D' R U' R' D R U R U' R U' R'", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as6-11": [
            AlgorithmOption(id: "lib-zbll-as6-11-a1", label: "Shortest · Easy", algorithm: "U R U R' U R' F U' R2 U' R2 U F' U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-as6-12": [
            AlgorithmOption(id: "lib-zbll-as6-12-a1", label: "Shortest · Easy", algorithm: "U' R U R' U R' U' R2 U' R D' R U R' D R U R", source: "AlgDB ZBLL")
        ],
        "lib-zbll-pll-01": [
            AlgorithmOption(id: "lib-zbll-pll-01-a1", label: "Shortest · Easy", algorithm: "M2 U M U2 M' U M2", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-01-a2", label: "Fast Alt", algorithm: "U' R2 U' S' U2 S U' R2", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-01-a3", label: "Balanced", algorithm: "U2 M2 U M' U2 M U M2", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-01-a4", label: "Alt 4", algorithm: "R U' R U R U R U' R' U' R2", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-01-a5", label: "Alt 5", algorithm: "U2 R2 U' R' U' R U R U R U' R", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-01-a6", label: "Alt 6", algorithm: "U2 R U R' U R' U' R2 U' R' U R' U R", source: "Alg Trainer PLL")
        ],
        "lib-zbll-pll-02": [
            AlgorithmOption(id: "lib-zbll-pll-02-a1", label: "Shortest · Easy", algorithm: "M2 U' M' U2 M U' M2", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-02-a2", label: "Fast Alt", algorithm: "U2 M2 U' M U2 M' U' M2", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-02-a3", label: "Balanced", algorithm: "R' U R' U' R' U' R' U R U R2", source: "Alg Trainer PLL")
        ],
        "lib-zbll-pll-03": [
            AlgorithmOption(id: "lib-zbll-pll-03-a1", label: "Shortest · Easy", algorithm: "M2 U M2 U2 M2 U M2", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-03-a2", label: "Fast Alt", algorithm: "M2 U' M2 U2 M2 U' M2", source: "Alg Trainer PLL")
        ],
        "lib-zbll-pll-04": [
            AlgorithmOption(id: "lib-zbll-pll-04-a1", label: "Shortest · Easy", algorithm: "M' U' M2 U' M2 U' M' U2 M2", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-04-a2", label: "Fast Alt", algorithm: "M2 U M2 U M' U2 M2 U2 M'", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-04-a3", label: "Balanced", algorithm: "U M' U M2 U M2 U M' U2 M2", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-04-a4", label: "Alt 4", algorithm: "U M2 U' M2 U' M' U2 M2 U2 M'", source: "Alg Trainer PLL")
        ],
        "lib-zbll-pll-05": [
            AlgorithmOption(id: "lib-zbll-pll-05-a1", label: "Shortest · Easy", algorithm: "l' U R' D2 R U' R' D2 R2 x'", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-05-a2", label: "Fast Alt", algorithm: "U x' R2 D2 R' U' R D2 R' U R' x", source: "Alg Trainer PLL")
        ],
        "lib-zbll-pll-06": [
            AlgorithmOption(id: "lib-zbll-pll-06-a1", label: "Shortest · Easy", algorithm: "x R2 D2 R U R' D2 R U' R x'", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-06-a2", label: "Fast Alt", algorithm: "U x' R U' R D2 R' U R D2 R2 x", source: "Alg Trainer PLL")
        ],
        "lib-zbll-pll-07": [
            AlgorithmOption(id: "lib-zbll-pll-07-a1", label: "Shortest · Easy", algorithm: "x' R U' R' D R U R' D' R U R' D R U' R' D' x", source: "Alg Trainer PLL")
        ],
        "lib-zbll-pll-08": [
            AlgorithmOption(id: "lib-zbll-pll-08-a1", label: "Shortest · Easy", algorithm: "R2 u R' U R' U' R u' R2 y' R' U R", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-08-a2", label: "Fast Alt", algorithm: "R2 U R' U R' U' R U' R2 D U' R' U R D'", source: "Alg Trainer PLL")
        ],
        "lib-zbll-pll-09": [
            AlgorithmOption(id: "lib-zbll-pll-09-a1", label: "Shortest · Easy", algorithm: "R' U' R y R2 u R' U R U' R u' R2", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-09-a2", label: "Fast Alt", algorithm: "U F' U' F R2 u R' U R U' R u' R2", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-09-a3", label: "Balanced", algorithm: "R' U' R U D' R2 U R' U R U' R U' R2 D", source: "Alg Trainer PLL")
        ],
        "lib-zbll-pll-10": [
            AlgorithmOption(id: "lib-zbll-pll-10-a1", label: "Shortest · Easy", algorithm: "R2 u' R U' R U R' D x' U2 r U' r'", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-10-a2", label: "Fast Alt", algorithm: "R2 u' R U' R U R' u R2 y R U' R'", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-10-a3", label: "Balanced", algorithm: "R2 U' R U' R U R' U R2 D' U R U' R' D", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-10-a4", label: "Alt 4", algorithm: "U2 R2 F2 R U2 R U2 R' F R U R' U' R' F R2", source: "Alg Trainer PLL")
        ],
        "lib-zbll-pll-11": [
            AlgorithmOption(id: "lib-zbll-pll-11-a1", label: "Shortest · Easy", algorithm: "R U R' y' R2 u' R U' R' U R' u R2", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-11-a2", label: "Fast Alt", algorithm: "R U R' U' D R2 U' R U' R' U R' U R2 D'", source: "Alg Trainer PLL")
        ],
        "lib-zbll-pll-12": [
            AlgorithmOption(id: "lib-zbll-pll-12-a1", label: "Shortest · Easy", algorithm: "U' L U2 L' U2 L F' L' U' L U L F L2", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-12-a2", label: "Fast Alt", algorithm: "R U R' F' R U2 R' U2 R' F R U R U2 R'", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-12-a3", label: "Balanced", algorithm: "R U' R' U' R U R D R' U' R D' R' U2 R'", source: "Alg Trainer PLL")
        ],
        "lib-zbll-pll-13": [
            AlgorithmOption(id: "lib-zbll-pll-13-a1", label: "Shortest · Easy", algorithm: "R' U2 R U2 R' F R U R' U' R' F' R2", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-13-a2", label: "Fast Alt", algorithm: "R' U2 R' D' R U' R' D R U R U' R' U' R", source: "Alg Trainer PLL")
        ],
        "lib-zbll-pll-14": [
            AlgorithmOption(id: "lib-zbll-pll-14-a1", label: "Shortest · Easy", algorithm: "R' U L' U2 R U' R' U2 R L", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-14-a2", label: "Fast Alt", algorithm: "U x R2 F R F' R U2 r' U r U2 x'", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-14-a3", label: "Balanced", algorithm: "U2 L' U R' z R2 U R' U' R2 U D", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-14-a4", label: "Alt 4", algorithm: "U' L' U' L F L' U' L U L F' L2 U L", source: "Alg Trainer PLL")
        ],
        "lib-zbll-pll-15": [
            AlgorithmOption(id: "lib-zbll-pll-15-a1", label: "Shortest · Easy", algorithm: "R U R' F' R U R' U' R' F R2 U' R' U'", source: "Alg Trainer PLL")
        ],
        "lib-zbll-pll-16": [
            AlgorithmOption(id: "lib-zbll-pll-16-a1", label: "Shortest · Easy", algorithm: "z D R' U R2 D' R U' D R' U R2 D' R U' z'", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-16-a2", label: "Fast Alt", algorithm: "z U R' D R2 U' R D' U R' D R2 U' R D' z'", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-16-a3", label: "Balanced", algorithm: "R U R' U R U R' F' R U R' U' R' F R2 U' R' U2 R U' R'", source: "Alg Trainer PLL")
        ],
        "lib-zbll-pll-17": [
            AlgorithmOption(id: "lib-zbll-pll-17-a1", label: "Shortest · Easy", algorithm: "z D' R U' R2 D R' U D' R U' R2 D R' U z'", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-17-a2", label: "Fast Alt", algorithm: "z U' R D' R2 U R' D U' R D' R2 U R' D z'", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-17-a3", label: "Balanced", algorithm: "R' U R U' R' F' U' F R U R' F R' F' R U' R", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-17-a4", label: "Alt 4", algorithm: "R' U R U' R' F' U' F R U R' U' R U' f R f'", source: "Alg Trainer PLL")
        ],
        "lib-zbll-pll-18": [
            AlgorithmOption(id: "lib-zbll-pll-18-a1", label: "Shortest · Easy", algorithm: "F R' F R2 U' R' U' R U R' F' R U R' U' F'", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-18-a2", label: "Fast Alt", algorithm: "F R U' R' U' R U R' F' R U R' U' R' F R F'", source: "Alg Trainer PLL")
        ],
        "lib-zbll-pll-19": [
            AlgorithmOption(id: "lib-zbll-pll-19-a1", label: "Shortest · Easy", algorithm: "U R' U2 R' d' R' F' R2 U' R' U R' F R U' F", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-19-a2", label: "Fast Alt", algorithm: "R' U' F' R U R' U' R' F R2 U' R' U' R U R' U R", source: "Alg Trainer PLL")
        ],
        "lib-zbll-pll-20": [
            AlgorithmOption(id: "lib-zbll-pll-20-a1", label: "Shortest · Easy", algorithm: "R U R' U' R' F R2 U' R' U' R U R' F'", source: "Alg Trainer PLL")
        ],
        "lib-zbll-pll-21": [
            AlgorithmOption(id: "lib-zbll-pll-21-a1", label: "Shortest · Easy", algorithm: "R' U R' d' R' F' R2 U' R' U R' F R F", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-21-a2", label: "Fast Alt", algorithm: "U2 L' U L' U' y' R' F' R2 U' R' U R' F R F", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-21-a3", label: "Balanced", algorithm: "z D' R2 D R2 U R' D' R U' R U R' D R U' z'", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-21-a4", label: "Alt 4", algorithm: "R' U R' U' R D' R' D R' U D' R2 U' R2 D R2", source: "Alg Trainer PLL"),
            AlgorithmOption(id: "lib-zbll-pll-21-a5", label: "Alt 5", algorithm: "R' U R U' x' U R U2 R' U' R U' R' U2 R U R' U' x", source: "Alg Trainer PLL")
        ],
    ]

    static func options(for lesson: CubeLesson) -> [AlgorithmOption] {
        if let stored = byLessonID[lesson.id], !stored.isEmpty {
            return stored
        }
        return [AlgorithmOption(id: lesson.id + "-primary", label: "Curriculum", algorithm: lesson.algorithm, source: "Curriculum")]
    }

    static var totalOptions: Int {
        byLessonID.values.reduce(0) { $0 + $1.count }
    }
}

extension CubeLesson {
    var completeFingertrickScript: String {
        moves.map { "\($0.notation) · \($0.fingertrick.hand.rawValue) / \($0.fingertrick.finger.rawValue): \($0.fingertrick.summary). \($0.fingertrick.tip)" }.joined(separator: "\n")
    }
}
