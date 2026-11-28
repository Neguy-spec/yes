import Foundation

struct ZBLLFamily: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let caseCount: Int
    let symbol: String
    let recognition: String
    let focus: String

    var subtitle: String {
        "\(caseCount) cases · \(focus)"
    }
}

struct ZBLLAlgorithm: Identifiable, Hashable, Sendable {
    let id: String
    let family: ZBLLFamily
    let setName: String
    let caseNumber: Int
    let algorithm: String

    var title: String {
        "\(family.title) · \(setName) #\(caseNumber)"
    }

    var moves: [CubeMove] {
        AlgorithmParser.parse(algorithm)
    }
}

extension ZBLLFamily {
    static let t = ZBLLFamily(id: "t", title: "T", caseCount: 72, symbol: "crown", recognition: "T cases show two adjacent matching corner pairs and a U-shaped edge cycle. Read the headlights before the edge direction.", focus: "Sexy-trigger variants. Keep the right wrist loose and let U flicks stay small.")
    static let u = ZBLLFamily(id: "u", title: "U", caseCount: 72, symbol: "bolt.fill", recognition: "U cases have a horizontal bar on one side plus the remaining corners in the U shape. The bar direction is the split point.", focus: "Long R/U runs with U2 double flicks. Avoid a regrip before the final trigger.")
    static let l = ZBLLFamily(id: "l", title: "L", caseCount: 72, symbol: "square.grid.2x2.fill", recognition: "L cases show an L-shaped corner block. Find the block first, then trace the edge cycle around it.", focus: "R2 and U2 combos. Finish rotations with both hands so the front reference stays fixed.")
    static let pi = ZBLLFamily(id: "pi", title: "Pi", caseCount: 72, symbol: "arrow.triangle.2.circlepath", recognition: "Pi cases have a Pi shape: three oriented corners in a row with the fourth separated. Watch the headlights direction.", focus: "R2/U2 engines and controlled y2. Do not confuse Pi with U under time pressure.")
    static let sune = ZBLLFamily(id: "sune", title: "Sune", caseCount: 72, symbol: "sun.max.fill", recognition: "Sune cases use the familiar Sune corner shape with all edges already oriented. Headlights point away from the block.", focus: "Sexy, sexy, U2 close. The alg is familiar; the recognition is the real work.")
    static let antiSune = ZBLLFamily(id: "antiSune", title: "Anti-Sune", caseCount: 72, symbol: "moon.fill", recognition: "Anti-Sune mirrors Sune. Headlights point toward you with the oriented edges still up.", focus: "Left- or right-hand antisune rhythm. Drill against Sune until the split is instant.")
    static let h = ZBLLFamily(id: "h", title: "H", caseCount: 40, symbol: "cube.transparent", recognition: "H cases have the opposite edge pattern and 40 total cases. The corner shape is stable, so edge pairing decides the case.", focus: "Short repeated U rhythms. Keep the top layer flat and count the U flicks.")
    static let pll = ZBLLFamily(id: "pll", title: "PLL/O", caseCount: 21, symbol: "list.bullet.rectangle", recognition: "These are the 21 PLL cases with edges already oriented. Recognition is pure permutation: headlights, bars, and block swaps.", focus: "Your existing PLL algs are ZBLL algs here. The only new job is reading them before the first U.")
}

enum ZBLLDatabase {
    static let families: [ZBLLFamily] = [
        .t,
        .u,
        .l,
        .pi,
        .sune,
        .antiSune,
        .h,
        .pll
    ]

    static let all: [ZBLLAlgorithm] = [
        ZBLLAlgorithm(id: "zbll-t-1-01", family: .t, setName: "T1", caseNumber: 1, algorithm: "(U') R U R' U R U2 R' U2 R' U' R U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-t-1-02", family: .t, setName: "T1", caseNumber: 2, algorithm: "R' U R U2 R' U' R U' R U R' U' R' U' R U R U' R'"),
        ZBLLAlgorithm(id: "zbll-t-1-03", family: .t, setName: "T1", caseNumber: 3, algorithm: "(U2) R' U2 R U R' U R2 U2 R' U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-t-1-04", family: .t, setName: "T1", caseNumber: 4, algorithm: "R U2 R' U' R U' R2 U2 R U R' U R"),
        ZBLLAlgorithm(id: "zbll-t-1-05", family: .t, setName: "T1", caseNumber: 5, algorithm: "R' U R U2 R' U' R U2 R' U' R U' R' U R"),
        ZBLLAlgorithm(id: "zbll-t-1-06", family: .t, setName: "T1", caseNumber: 6, algorithm: "(U2) R U' R' U2 R U R' U2 R U R' U R U' R'"),
        ZBLLAlgorithm(id: "zbll-t-1-07", family: .t, setName: "T1", caseNumber: 7, algorithm: "R' U R2 U R' U R' U' R U' R' U' R U R U' R'"),
        ZBLLAlgorithm(id: "zbll-t-1-08", family: .t, setName: "T1", caseNumber: 8, algorithm: "(U') R U R' U R U' R' U R' U' R2 U' R2 U2 R"),
        ZBLLAlgorithm(id: "zbll-t-1-09", family: .t, setName: "T1", caseNumber: 9, algorithm: "(U2) R' U2 R U R' U R U' R' U' R U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-t-1-10", family: .t, setName: "T1", caseNumber: 10, algorithm: "R U2 R' U' R U' R' U R U R' U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-t-1-11", family: .t, setName: "T1", caseNumber: 11, algorithm: "(U') R' U' R2 U R2 U R2 U2 R' U R' U R"),
        ZBLLAlgorithm(id: "zbll-t-1-12", family: .t, setName: "T1", caseNumber: 12, algorithm: "(U') R U R2 U' R2 U' R2 U2 R U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-t-2-01", family: .t, setName: "T2", caseNumber: 1, algorithm: "(U) R U R' U R U R2 D' r U2 r' D R2 U R'"),
        ZBLLAlgorithm(id: "zbll-t-2-02", family: .t, setName: "T2", caseNumber: 2, algorithm: "(U) R' U' R U' R' U' R2 D r' U2 r D' R2 U' R"),
        ZBLLAlgorithm(id: "zbll-t-2-03", family: .t, setName: "T2", caseNumber: 3, algorithm: "(U2) R U' R2 D' r U2 r' D R2 U R'"),
        ZBLLAlgorithm(id: "zbll-t-2-04", family: .t, setName: "T2", caseNumber: 4, algorithm: "R' U R2 D r' U2 r D' R2 U' R"),
        ZBLLAlgorithm(id: "zbll-t-2-05", family: .t, setName: "T2", caseNumber: 5, algorithm: "R' U' R U2 R D R' U' R D' R2 U R U' R' U R"),
        ZBLLAlgorithm(id: "zbll-t-2-06", family: .t, setName: "T2", caseNumber: 6, algorithm: "(U') R U2 R' U' R U r' F r U2 R' r' F r"),
        ZBLLAlgorithm(id: "zbll-t-2-07", family: .t, setName: "T2", caseNumber: 7, algorithm: "R' U' R U R2 D' R U2 R' D R2 U2 R' U2 R"),
        ZBLLAlgorithm(id: "zbll-t-2-08", family: .t, setName: "T2", caseNumber: 8, algorithm: "(U) R U R' U' R U R2 D' R U' R' D R U2 R U' R'"),
        ZBLLAlgorithm(id: "zbll-t-2-09", family: .t, setName: "T2", caseNumber: 9, algorithm: "(U) R' D' R U' R' D R U' R U' R' U R U' R' U' R U R'"),
        ZBLLAlgorithm(id: "zbll-t-2-10", family: .t, setName: "T2", caseNumber: 10, algorithm: "R U' R' U R U R' U' R U R' U R' D' R U R' D R"),
        ZBLLAlgorithm(id: "zbll-t-2-11", family: .t, setName: "T2", caseNumber: 11, algorithm: "(U) R U R D R' U R D' R' U L' U R' U' L"),
        ZBLLAlgorithm(id: "zbll-t-2-12", family: .t, setName: "T2", caseNumber: 12, algorithm: "(U2) R2 F R U R' U' R' F' R' U' R2 U2 R U2 R"),
        ZBLLAlgorithm(id: "zbll-t-3-01", family: .t, setName: "T3", caseNumber: 1, algorithm: "R' U R U2 L' R' U R U' L"),
        ZBLLAlgorithm(id: "zbll-t-3-02", family: .t, setName: "T3", caseNumber: 2, algorithm: "R' U2 R U R2 F R U R U' R' F' R"),
        ZBLLAlgorithm(id: "zbll-t-3-03", family: .t, setName: "T3", caseNumber: 3, algorithm: "(U2) R' U' R2 U R' F' R U R' U' R' F R2 U' R' U' R' U R"),
        ZBLLAlgorithm(id: "zbll-t-3-04", family: .t, setName: "T3", caseNumber: 4, algorithm: "(U2) r U' r U2 R' F R U2 r2 F"),
        ZBLLAlgorithm(id: "zbll-t-3-05", family: .t, setName: "T3", caseNumber: 5, algorithm: "(U') R' U' R' D' R U R' D R U2 R U R' U R"),
        ZBLLAlgorithm(id: "zbll-t-3-06", family: .t, setName: "T3", caseNumber: 6, algorithm: "R' U' R y R U R' U' R l U' R' U l'"),
        ZBLLAlgorithm(id: "zbll-t-3-07", family: .t, setName: "T3", caseNumber: 7, algorithm: "(U) L' U2 R U2 R' U2 L U R U R' U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-t-3-08", family: .t, setName: "T3", caseNumber: 8, algorithm: "F U' R' U2 R U F' R' U' R U R' U R"),
        ZBLLAlgorithm(id: "zbll-t-3-09", family: .t, setName: "T3", caseNumber: 9, algorithm: "(U2) R' U' R U' R' U R F U' R' U2 R U F'"),
        ZBLLAlgorithm(id: "zbll-t-3-10", family: .t, setName: "T3", caseNumber: 10, algorithm: "R U R' U R U' R' U' L' U2 R U2 R' U2 L"),
        ZBLLAlgorithm(id: "zbll-t-3-11", family: .t, setName: "T3", caseNumber: 11, algorithm: "R' U2 R U R' U R F U R U2 R' U R U R' F'"),
        ZBLLAlgorithm(id: "zbll-t-3-12", family: .t, setName: "T3", caseNumber: 12, algorithm: "r' U' l' U2 R U' R' U2 l R U' R' U2 r"),
        ZBLLAlgorithm(id: "zbll-t-4-01", family: .t, setName: "T4", caseNumber: 1, algorithm: "(U') l' U2 R' D2 R U2 R' D2 R2 x'"),
        ZBLLAlgorithm(id: "zbll-t-4-02", family: .t, setName: "T4", caseNumber: 2, algorithm: "R' U2 R U' R' F R U R' U' R' F' R U' R"),
        ZBLLAlgorithm(id: "zbll-t-4-03", family: .t, setName: "T4", caseNumber: 3, algorithm: "R' U2 R' D' R U2 R' D R' U R' U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-t-4-04", family: .t, setName: "T4", caseNumber: 4, algorithm: "(U2) R U2 R D R' U2 R D' R U' R U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-t-4-05", family: .t, setName: "T4", caseNumber: 5, algorithm: "R' D' R U R' D R U2 R U2 R' U R U R'"),
        ZBLLAlgorithm(id: "zbll-t-4-06", family: .t, setName: "T4", caseNumber: 6, algorithm: "(U) R' U' R' D' R U R' D R U' R U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-t-4-07", family: .t, setName: "T4", caseNumber: 7, algorithm: "R' U R2 D R' U R D' R' U R' U' R U' R' U' R"),
        ZBLLAlgorithm(id: "zbll-t-4-08", family: .t, setName: "T4", caseNumber: 8, algorithm: "(U2) R U' R2 D' R U' R' D R U' R U R' U R U R'"),
        ZBLLAlgorithm(id: "zbll-t-4-09", family: .t, setName: "T4", caseNumber: 9, algorithm: "(U) R' U' R U' F U' R' U R U F' R' U R"),
        ZBLLAlgorithm(id: "zbll-t-4-10", family: .t, setName: "T4", caseNumber: 10, algorithm: "R' D' R U R' D R2 U R' U2 R U' R' U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-t-4-11", family: .t, setName: "T4", caseNumber: 11, algorithm: "(U2) F R U R' U' R U' R' U' R U R' F'"),
        ZBLLAlgorithm(id: "zbll-t-4-12", family: .t, setName: "T4", caseNumber: 12, algorithm: "(U') R U R' U2 R U' R' U2 R U' R2 F' R U R U' R' F"),
        ZBLLAlgorithm(id: "zbll-t-5-01", family: .t, setName: "T5", caseNumber: 1, algorithm: "R U R D R' U' R D' R2"),
        ZBLLAlgorithm(id: "zbll-t-5-02", family: .t, setName: "T5", caseNumber: 2, algorithm: "(U') R U2 R' U2 R' F R U R U' R' F'"),
        ZBLLAlgorithm(id: "zbll-t-5-03", family: .t, setName: "T5", caseNumber: 3, algorithm: "(U2) R2 B2 R' U2 R' U2 R B2 R' U R U' R'"),
        ZBLLAlgorithm(id: "zbll-t-5-04", family: .t, setName: "T5", caseNumber: 4, algorithm: "(U') R' D' R U R' D R2 U' R' U R U R' U' R U R'"),
        ZBLLAlgorithm(id: "zbll-t-5-05", family: .t, setName: "T5", caseNumber: 5, algorithm: "(U') F' U' r' F2 r U' r' F' r F"),
        ZBLLAlgorithm(id: "zbll-t-5-06", family: .t, setName: "T5", caseNumber: 6, algorithm: "(U') R U R' U' R U' R' L U' R U R' L'"),
        ZBLLAlgorithm(id: "zbll-t-5-07", family: .t, setName: "T5", caseNumber: 7, algorithm: "(U) R U R' U R U R' U2 L R U' R' U L'"),
        ZBLLAlgorithm(id: "zbll-t-5-08", family: .t, setName: "T5", caseNumber: 8, algorithm: "R' U' R U' R2 F' R U R U' R' F U R U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-t-5-09", family: .t, setName: "T5", caseNumber: 9, algorithm: "(U) R' U' R U R' U' R2 D R' U2 R D' R' U R' U R"),
        ZBLLAlgorithm(id: "zbll-t-5-10", family: .t, setName: "T5", caseNumber: 10, algorithm: "(U2) R U R D R' U2 R D' R' U' R' U R U' R' U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-t-5-11", family: .t, setName: "T5", caseNumber: 11, algorithm: "(U2) F R U R' U' R' F' U2 R U R U' R2 U2 R"),
        ZBLLAlgorithm(id: "zbll-t-5-12", family: .t, setName: "T5", caseNumber: 12, algorithm: "(U') R U' R' U' R U R D R' U2 R D' R' U' R'"),
        ZBLLAlgorithm(id: "zbll-t-6-01", family: .t, setName: "T6", caseNumber: 1, algorithm: "x' U' R' D R U R' D' R x"),
        ZBLLAlgorithm(id: "zbll-t-6-02", family: .t, setName: "T6", caseNumber: 2, algorithm: "(U) R U R' U' R' F' R U2 R U2 R' F"),
        ZBLLAlgorithm(id: "zbll-t-6-03", family: .t, setName: "T6", caseNumber: 3, algorithm: "R2 F2 R U2 R U2 R' F2 R U' R' U R"),
        ZBLLAlgorithm(id: "zbll-t-6-04", family: .t, setName: "T6", caseNumber: 4, algorithm: "(U') R D R' U' R D' R2 U R U' R' U' R U R' U' R"),
        ZBLLAlgorithm(id: "zbll-t-6-05", family: .t, setName: "T6", caseNumber: 5, algorithm: "(U) F U R U2 R' U R U R' F'"),
        ZBLLAlgorithm(id: "zbll-t-6-06", family: .t, setName: "T6", caseNumber: 6, algorithm: "R U R' U' R U' R' U' F R U R' U' R' F' R"),
        ZBLLAlgorithm(id: "zbll-t-6-07", family: .t, setName: "T6", caseNumber: 7, algorithm: "(U) R' U' R U' R' U' R U2 L' R' U R U' L"),
        ZBLLAlgorithm(id: "zbll-t-6-08", family: .t, setName: "T6", caseNumber: 8, algorithm: "(U) F R U R' U' R U R' U' F' R U R' U' R' F R F'"),
        ZBLLAlgorithm(id: "zbll-t-6-09", family: .t, setName: "T6", caseNumber: 9, algorithm: "(U) R U R' U' R U R2 D' R U2 R' D R U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-t-6-10", family: .t, setName: "T6", caseNumber: 10, algorithm: "R' U2 R F U' R' U R U F' R' U R"),
        ZBLLAlgorithm(id: "zbll-t-6-11", family: .t, setName: "T6", caseNumber: 11, algorithm: "(U) R' U2 R2 U R' U' R' U2 F' R U2 R U2 R' F"),
        ZBLLAlgorithm(id: "zbll-t-6-12", family: .t, setName: "T6", caseNumber: 12, algorithm: "(U') R' U R U R' U' R' D' R U2 R' D R U R"),
        ZBLLAlgorithm(id: "zbll-u-1-01", family: .u, setName: "U1", caseNumber: 1, algorithm: "(U) R U2 R' U' R U' R' U2 R' U2 R U R' U R"),
        ZBLLAlgorithm(id: "zbll-u-1-02", family: .u, setName: "U1", caseNumber: 2, algorithm: "R U R' U' R U' R U2 R2 U' R U R' U' R2 U' R2"),
        ZBLLAlgorithm(id: "zbll-u-1-03", family: .u, setName: "U1", caseNumber: 3, algorithm: "R' U' R U' R' U2 R2 U R' U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-u-1-04", family: .u, setName: "U1", caseNumber: 4, algorithm: "(U2) R U R' U R U2 R2 U' R U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-u-1-05", family: .u, setName: "U1", caseNumber: 5, algorithm: "(U') R U R' U' R U' R' U2 R U' R' U2 R U R'"),
        ZBLLAlgorithm(id: "zbll-u-1-06", family: .u, setName: "U1", caseNumber: 6, algorithm: "(U') R' U' R U R' U R U2 R' U R U2 R' U' R"),
        ZBLLAlgorithm(id: "zbll-u-1-07", family: .u, setName: "U1", caseNumber: 7, algorithm: "(U) R U2 R2 U' R2 U' R' U R' U' R U R' U R"),
        ZBLLAlgorithm(id: "zbll-u-1-08", family: .u, setName: "U1", caseNumber: 8, algorithm: "(U) R' U2 R2 U R2 U R U' R U R' U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-u-1-09", family: .u, setName: "U1", caseNumber: 9, algorithm: "(U) R' U2 R U R' U R U R' U' R U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-u-1-10", family: .u, setName: "U1", caseNumber: 10, algorithm: "(U) R U2 R' U' R U' R' U' R U R' U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-u-1-11", family: .u, setName: "U1", caseNumber: 11, algorithm: "R' U' R U' R U2 R2 U' R2 U' R2 U R"),
        ZBLLAlgorithm(id: "zbll-u-1-12", family: .u, setName: "U1", caseNumber: 12, algorithm: "(U2) R U R' U R' U2 R2 U R2 U R2 U' R'"),
        ZBLLAlgorithm(id: "zbll-u-2-01", family: .u, setName: "U2", caseNumber: 1, algorithm: "(U2) R' U' R U' F U' R' U R U R' U R U' F'"),
        ZBLLAlgorithm(id: "zbll-u-2-02", family: .u, setName: "U2", caseNumber: 2, algorithm: "R U R' U L' U R U' M' x' U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-u-2-03", family: .u, setName: "U2", caseNumber: 3, algorithm: "(U') R U2 R2 F R F' M' U' R U' R' U M"),
        ZBLLAlgorithm(id: "zbll-u-2-04", family: .u, setName: "U2", caseNumber: 4, algorithm: "(U') R' U2 R F U' R' U R U R' U R U' F'"),
        ZBLLAlgorithm(id: "zbll-u-2-05", family: .u, setName: "U2", caseNumber: 5, algorithm: "(U2) R2 D R' U' R D' R' U' R' U R U R'"),
        ZBLLAlgorithm(id: "zbll-u-2-06", family: .u, setName: "U2", caseNumber: 6, algorithm: "R2 D' R U R' D R U R U' R' U' R"),
        ZBLLAlgorithm(id: "zbll-u-2-07", family: .u, setName: "U2", caseNumber: 7, algorithm: "R U' R' U' R U R D R' U R D' R2"),
        ZBLLAlgorithm(id: "zbll-u-2-08", family: .u, setName: "U2", caseNumber: 8, algorithm: "(U2) R' U R U R' U' R' D' R U' R' D R2"),
        ZBLLAlgorithm(id: "zbll-u-2-09", family: .u, setName: "U2", caseNumber: 9, algorithm: "M U' M' F R U R' U' F' M U M'"),
        ZBLLAlgorithm(id: "zbll-u-2-10", family: .u, setName: "U2", caseNumber: 10, algorithm: "(U') F R U R' U' R U R' U' F' U' R' F' U' F U R"),
        ZBLLAlgorithm(id: "zbll-u-2-11", family: .u, setName: "U2", caseNumber: 11, algorithm: "F R U' R' U' R U2 R' U' R U' R' U' R U2 R' U' F'"),
        ZBLLAlgorithm(id: "zbll-u-2-12", family: .u, setName: "U2", caseNumber: 12, algorithm: "(U) r' U' R' F R U r F R U' R' F'"),
        ZBLLAlgorithm(id: "zbll-u-3-01", family: .u, setName: "U3", caseNumber: 1, algorithm: "R' F R U' R' U' R U R' F' R U R' U' R' F R F' R"),
        ZBLLAlgorithm(id: "zbll-u-3-02", family: .u, setName: "U3", caseNumber: 2, algorithm: "(U') F2 R U' R' U' R U R' F' R U R' U' R' F R F2"),
        ZBLLAlgorithm(id: "zbll-u-3-03", family: .u, setName: "U3", caseNumber: 3, algorithm: "R U' R' U R U' L U r' F U2 R U2 R2 x"),
        ZBLLAlgorithm(id: "zbll-u-3-04", family: .u, setName: "U3", caseNumber: 4, algorithm: "(U) R' U R U R' F' R U R' U' R' F R2 U' R' U2 R U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-u-3-05", family: .u, setName: "U3", caseNumber: 5, algorithm: "(U) R U' L U L' U R' U' l U2 R U2 R2 x"),
        ZBLLAlgorithm(id: "zbll-u-3-06", family: .u, setName: "U3", caseNumber: 6, algorithm: "(U) R' U L' U' L U' R U l' U2 R' U2 R2 x'"),
        ZBLLAlgorithm(id: "zbll-u-3-07", family: .u, setName: "U3", caseNumber: 7, algorithm: "F R U R U2 R' U' R U' R' U2 R' U2 R U' R' U' F'"),
        ZBLLAlgorithm(id: "zbll-u-3-08", family: .u, setName: "U3", caseNumber: 8, algorithm: "(U') r U R' U' r' F R2 U' R' U' R U2 R' U' F'"),
        ZBLLAlgorithm(id: "zbll-u-3-09", family: .u, setName: "U3", caseNumber: 9, algorithm: "(U) F U R U2 R' U R U R2 F' r U R U' r'"),
        ZBLLAlgorithm(id: "zbll-u-3-10", family: .u, setName: "U3", caseNumber: 10, algorithm: "(U') R U2 R' U2 R' F R U R U2 R' U' R U2 R' U' F'"),
        ZBLLAlgorithm(id: "zbll-u-3-11", family: .u, setName: "U3", caseNumber: 11, algorithm: "(U') R' U' R F R2 D' R U R' D R2 U' F'"),
        ZBLLAlgorithm(id: "zbll-u-3-12", family: .u, setName: "U3", caseNumber: 12, algorithm: "(U') r U R' U' r' F R U R' U' R F' R' U R"),
        ZBLLAlgorithm(id: "zbll-u-4-01", family: .u, setName: "U4", caseNumber: 1, algorithm: "x R2 U2 R' D2 R U2 R' D2 R' x'"),
        ZBLLAlgorithm(id: "zbll-u-4-02", family: .u, setName: "U4", caseNumber: 2, algorithm: "(U2) x R2 D2 R U2 R' D2 R U2 l"),
        ZBLLAlgorithm(id: "zbll-u-4-03", family: .u, setName: "U4", caseNumber: 3, algorithm: "R U R' U R U' R' U2 R' D' R U2 R' D R2 U' R'"),
        ZBLLAlgorithm(id: "zbll-u-4-04", family: .u, setName: "U4", caseNumber: 4, algorithm: "(U') R' U2 R U R' U R' D R' U2 R D' R' U2 R'"),
        ZBLLAlgorithm(id: "zbll-u-4-05", family: .u, setName: "U4", caseNumber: 5, algorithm: "(U') R U' R' U' R U' R' U R' D' R U R' D R2 U R'"),
        ZBLLAlgorithm(id: "zbll-u-4-06", family: .u, setName: "U4", caseNumber: 6, algorithm: "(U') R' U R U R' U R U' R D R' U' R D' R2 U' R"),
        ZBLLAlgorithm(id: "zbll-u-4-07", family: .u, setName: "U4", caseNumber: 7, algorithm: "R' U2 R U R' U R' D' R U' R' D R U R"),
        ZBLLAlgorithm(id: "zbll-u-4-08", family: .u, setName: "U4", caseNumber: 8, algorithm: "R U' R' U' R U2 R' U2 R' D' R U' R' D R"),
        ZBLLAlgorithm(id: "zbll-u-4-09", family: .u, setName: "U4", caseNumber: 9, algorithm: "R' U' R U2 R' F' R U R' U' R' F R2 U2 R' U R"),
        ZBLLAlgorithm(id: "zbll-u-4-10", family: .u, setName: "U4", caseNumber: 10, algorithm: "(U2) R U R' U R U R' U2 R U' R2 D' R U' R' D R"),
        ZBLLAlgorithm(id: "zbll-u-4-11", family: .u, setName: "U4", caseNumber: 11, algorithm: "F R U' R' U R U R' U R U' R' F'"),
        ZBLLAlgorithm(id: "zbll-u-4-12", family: .u, setName: "U4", caseNumber: 12, algorithm: "(U) F' R U R' U' R' F R2 U R' U2 R U R' U2 R U' R'"),
        ZBLLAlgorithm(id: "zbll-u-5-01", family: .u, setName: "U5", caseNumber: 1, algorithm: "R2 D' r U2 r' D R U2 R"),
        ZBLLAlgorithm(id: "zbll-u-5-02", family: .u, setName: "U5", caseNumber: 2, algorithm: "R2 D' R U2 R' D R U2 R"),
        ZBLLAlgorithm(id: "zbll-u-5-03", family: .u, setName: "U5", caseNumber: 3, algorithm: "R U' R' D R' U' R D' R2 U R' U' R' U2 R'"),
        ZBLLAlgorithm(id: "zbll-u-5-04", family: .u, setName: "U5", caseNumber: 4, algorithm: "(U2) R U R' U R U2 R2 U z U R' D R U' z'"),
        ZBLLAlgorithm(id: "zbll-u-5-05", family: .u, setName: "U5", caseNumber: 5, algorithm: "(U) R2 D' R U' R' D R2 U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-u-5-06", family: .u, setName: "U5", caseNumber: 6, algorithm: "(U') R' U R U R' U2 R U2 y R U' R' U2 R U' R'"),
        ZBLLAlgorithm(id: "zbll-u-5-07", family: .u, setName: "U5", caseNumber: 7, algorithm: "(U') R2 D R' U R D' R2 U' R U' R' U2 R U' R' U2 R U R'"),
        ZBLLAlgorithm(id: "zbll-u-5-08", family: .u, setName: "U5", caseNumber: 8, algorithm: "(U) R U L' U R' U' L U' R U R' U R U' R'"),
        ZBLLAlgorithm(id: "zbll-u-5-09", family: .u, setName: "U5", caseNumber: 9, algorithm: "(U') R' U2 R2 D R' U2 R D' R2 U R U2 R' U2 R"),
        ZBLLAlgorithm(id: "zbll-u-5-10", family: .u, setName: "U5", caseNumber: 10, algorithm: "(U') R U R' U2 F2 R U2 R' U2 R' F2 R2 U R'"),
        ZBLLAlgorithm(id: "zbll-u-5-11", family: .u, setName: "U5", caseNumber: 11, algorithm: "(U') R' U2 R' D' R U2 R' D R U2 R U R' U R"),
        ZBLLAlgorithm(id: "zbll-u-5-12", family: .u, setName: "U5", caseNumber: 12, algorithm: "(U') R' U R U' R' U' R U2 R D R' U' R D' R2 U' R"),
        ZBLLAlgorithm(id: "zbll-u-6-01", family: .u, setName: "U6", caseNumber: 1, algorithm: "R' U2 R U R2 F' R U R U' R' F R"),
        ZBLLAlgorithm(id: "zbll-u-6-02", family: .u, setName: "U6", caseNumber: 2, algorithm: "(U2) R2 D R' U2 R D' R' U2 R'"),
        ZBLLAlgorithm(id: "zbll-u-6-03", family: .u, setName: "U6", caseNumber: 3, algorithm: "R' U' R U R U R' U' R' U F R U R U' R' F'"),
        ZBLLAlgorithm(id: "zbll-u-6-04", family: .u, setName: "U6", caseNumber: 4, algorithm: "R U' R' U' R U2 R' U' R' D' R U2 R' D R"),
        ZBLLAlgorithm(id: "zbll-u-6-05", family: .u, setName: "U6", caseNumber: 5, algorithm: "(U) R U R2 D' R U R' D R2 U2 R'"),
        ZBLLAlgorithm(id: "zbll-u-6-06", family: .u, setName: "U6", caseNumber: 6, algorithm: "(U') R U' R' U' R U2 R' U2 y' R' U R U2 R' U R"),
        ZBLLAlgorithm(id: "zbll-u-6-07", family: .u, setName: "U6", caseNumber: 7, algorithm: "(U) R' U R' U' D' R U' R' U2 R U' R' D R U' R"),
        ZBLLAlgorithm(id: "zbll-u-6-08", family: .u, setName: "U6", caseNumber: 8, algorithm: "(U) R' U' L U' R U L' U R' U' R U' R' U R"),
        ZBLLAlgorithm(id: "zbll-u-6-09", family: .u, setName: "U6", caseNumber: 9, algorithm: "(U') R' U' R U R' U R U2 F R' U R U' F' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-u-6-10", family: .u, setName: "U6", caseNumber: 10, algorithm: "(U) R U R' U R U' R' U R U' R' U' L' U R U' R' L"),
        ZBLLAlgorithm(id: "zbll-u-6-11", family: .u, setName: "U6", caseNumber: 11, algorithm: "(U') R U2 R D R' U2 R D' R' U2 R' U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-u-6-12", family: .u, setName: "U6", caseNumber: 12, algorithm: "(U') R U' R' U R U R' U2 R' D' R U R' D R2 U R'"),
        ZBLLAlgorithm(id: "zbll-l-1-01", family: .l, setName: "L1", caseNumber: 1, algorithm: "R U2 R' U2 R' U' R U R U' R' U2 R' U2 R"),
        ZBLLAlgorithm(id: "zbll-l-1-02", family: .l, setName: "L1", caseNumber: 2, algorithm: "R U R' U R U' R' U R U' R' U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-l-1-03", family: .l, setName: "L1", caseNumber: 3, algorithm: "(U2) R U2 R' U' R U' R' U2 R U R' U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-l-1-04", family: .l, setName: "L1", caseNumber: 4, algorithm: "(U2) R U R' U R U2 R' U2 R U2 R' U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-l-1-05", family: .l, setName: "L1", caseNumber: 5, algorithm: "R2 U R' U R' U' R U' R' U' R U R U' R2"),
        ZBLLAlgorithm(id: "zbll-l-1-06", family: .l, setName: "L1", caseNumber: 6, algorithm: "(U') R2 U' R U' R U R' U R U R' U' R' U R2"),
        ZBLLAlgorithm(id: "zbll-l-1-07", family: .l, setName: "L1", caseNumber: 7, algorithm: "(U) R' U2 R U R' U R U' R U2 R' U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-l-1-08", family: .l, setName: "L1", caseNumber: 8, algorithm: "(U2) R U2 R' U' R U' R' U R' U2 R U R' U R"),
        ZBLLAlgorithm(id: "zbll-l-1-09", family: .l, setName: "L1", caseNumber: 9, algorithm: "(U) R2 U R' U' R' U R U R' U R U' R U' R2"),
        ZBLLAlgorithm(id: "zbll-l-1-10", family: .l, setName: "L1", caseNumber: 10, algorithm: "(U2) R2 U' R U R U' R' U' R U' R' U R' U R2"),
        ZBLLAlgorithm(id: "zbll-l-1-11", family: .l, setName: "L1", caseNumber: 11, algorithm: "(U2) R U R' U R U2 R' U R' U' R U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-l-1-12", family: .l, setName: "L1", caseNumber: 12, algorithm: "(U) R' U' R U' R' U2 R U' R U R' U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-l-2-01", family: .l, setName: "L2", caseNumber: 1, algorithm: "F R U' R' U' R U R D R' U' R D' R' U2 R' U' F'"),
        ZBLLAlgorithm(id: "zbll-l-2-02", family: .l, setName: "L2", caseNumber: 2, algorithm: "(U) F R U R' U' R U' R' U2 R U2 R' U' F'"),
        ZBLLAlgorithm(id: "zbll-l-2-03", family: .l, setName: "L2", caseNumber: 3, algorithm: "L' U2 R U' R' U2 L R U' R'"),
        ZBLLAlgorithm(id: "zbll-l-2-04", family: .l, setName: "L2", caseNumber: 4, algorithm: "R' U' R U R' F' R U R' U' R' F R2"),
        ZBLLAlgorithm(id: "zbll-l-2-05", family: .l, setName: "L2", caseNumber: 5, algorithm: "F R U R' U' R' F R2 U' R' U' R U R' F2"),
        ZBLLAlgorithm(id: "zbll-l-2-06", family: .l, setName: "L2", caseNumber: 6, algorithm: "R' U' R U R' U' R' F R2 U' R' U' R U R' F' U R"),
        ZBLLAlgorithm(id: "zbll-l-2-07", family: .l, setName: "L2", caseNumber: 7, algorithm: "(U) r U2 R r2 F R' F' r2 U2 r'"),
        ZBLLAlgorithm(id: "zbll-l-2-08", family: .l, setName: "L2", caseNumber: 8, algorithm: "(U2) r U2 r2 F R F' r2 R' U2 r'"),
        ZBLLAlgorithm(id: "zbll-l-2-09", family: .l, setName: "L2", caseNumber: 9, algorithm: "(U2) F R U R' U' F' r U r' U R U' R' r U' r'"),
        ZBLLAlgorithm(id: "zbll-l-2-10", family: .l, setName: "L2", caseNumber: 10, algorithm: "(U) r U r' R U R' U' r U' r' F U R U' R' F'"),
        ZBLLAlgorithm(id: "zbll-l-2-11", family: .l, setName: "L2", caseNumber: 11, algorithm: "(U) R U2 R' U' L' U2 R U R' L U L' U L"),
        ZBLLAlgorithm(id: "zbll-l-2-12", family: .l, setName: "L2", caseNumber: 12, algorithm: "(U) R U R' U' R' U2 R' U D R' U' R U2 D' R"),
        ZBLLAlgorithm(id: "zbll-l-3-01", family: .l, setName: "L3", caseNumber: 1, algorithm: "(U') F' r U R' U' r' F R"),
        ZBLLAlgorithm(id: "zbll-l-3-02", family: .l, setName: "L3", caseNumber: 2, algorithm: "R' U' R U R' F2 R U2 R' U2 R' F2 R2"),
        ZBLLAlgorithm(id: "zbll-l-3-03", family: .l, setName: "L3", caseNumber: 3, algorithm: "(U') F' R U2 R' U2 R' F R U R U' R'"),
        ZBLLAlgorithm(id: "zbll-l-3-04", family: .l, setName: "L3", caseNumber: 4, algorithm: "(U) R' U R U' R' U R U R' U' R2 D R' U R D' R'"),
        ZBLLAlgorithm(id: "zbll-l-3-05", family: .l, setName: "L3", caseNumber: 5, algorithm: "F R U' R' U' R U2 R' U' F'"),
        ZBLLAlgorithm(id: "zbll-l-3-06", family: .l, setName: "L3", caseNumber: 6, algorithm: "(U2) R' U' R U2 R' F' R U R' U' R' F R2 U R' U2 R"),
        ZBLLAlgorithm(id: "zbll-l-3-07", family: .l, setName: "L3", caseNumber: 7, algorithm: "R' F R U R U' R' F' U R U R' U R U' R'"),
        ZBLLAlgorithm(id: "zbll-l-3-08", family: .l, setName: "L3", caseNumber: 8, algorithm: "R' U R U2 R' L' U R U L U r' F r"),
        ZBLLAlgorithm(id: "zbll-l-3-09", family: .l, setName: "L3", caseNumber: 9, algorithm: "(U) F R' F' R U R U' R' F U R U' R' U R U' R' F'"),
        ZBLLAlgorithm(id: "zbll-l-3-10", family: .l, setName: "L3", caseNumber: 10, algorithm: "(U') F' R U2 R' U2 R' F U2 R U R U' R2 U2 R"),
        ZBLLAlgorithm(id: "zbll-l-3-11", family: .l, setName: "L3", caseNumber: 11, algorithm: "(U2) R U R' U R' D' R U2 R' D R2 U' R' U R U' R'"),
        ZBLLAlgorithm(id: "zbll-l-3-12", family: .l, setName: "L3", caseNumber: 12, algorithm: "(U) R' U' R' D' R U2 R' D R U R U' R' U' R"),
        ZBLLAlgorithm(id: "zbll-l-4-01", family: .l, setName: "L4", caseNumber: 1, algorithm: "(U2) F R' F' r U R U' r'"),
        ZBLLAlgorithm(id: "zbll-l-4-02", family: .l, setName: "L4", caseNumber: 2, algorithm: "(U') R U R' U' R B2 R' U2 R U2 R B2 R2"),
        ZBLLAlgorithm(id: "zbll-l-4-03", family: .l, setName: "L4", caseNumber: 3, algorithm: "(U2) F R U R' U' R' F' R U2 R U2 R'"),
        ZBLLAlgorithm(id: "zbll-l-4-04", family: .l, setName: "L4", caseNumber: 4, algorithm: "(U2) R U' R' U R U' R' U' R U R2 D' R U' R' D R"),
        ZBLLAlgorithm(id: "zbll-l-4-05", family: .l, setName: "L4", caseNumber: 5, algorithm: "(U) F' r' F r U r' F2 r U F"),
        ZBLLAlgorithm(id: "zbll-l-4-06", family: .l, setName: "L4", caseNumber: 6, algorithm: "(U) R U R' U R U R' U' R U R D R' U2 R D' R' U' R'"),
        ZBLLAlgorithm(id: "zbll-l-4-07", family: .l, setName: "L4", caseNumber: 7, algorithm: "(U) L R U' R' U R L' U R' U R U' R'"),
        ZBLLAlgorithm(id: "zbll-l-4-08", family: .l, setName: "L4", caseNumber: 8, algorithm: "(U) L U' R U R' L' U2 R U' R' U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-l-4-09", family: .l, setName: "L4", caseNumber: 9, algorithm: "(U) R' U2 R U R' U' F' R U R' U' R' F R2 U R' U R"),
        ZBLLAlgorithm(id: "zbll-l-4-10", family: .l, setName: "L4", caseNumber: 10, algorithm: "(U) R' U2 R2 U R' U' R' U2 F R U R U' R' F'"),
        ZBLLAlgorithm(id: "zbll-l-4-11", family: .l, setName: "L4", caseNumber: 11, algorithm: "(U) R U R' U R U' R' U' L' U R U' M' x'"),
        ZBLLAlgorithm(id: "zbll-l-4-12", family: .l, setName: "L4", caseNumber: 12, algorithm: "(U2) R U R D R' U2 R D' R' U' R' U R U R'"),
        ZBLLAlgorithm(id: "zbll-l-5-01", family: .l, setName: "L5", caseNumber: 1, algorithm: "(U) R' U2 R' D' R U2 R' D R2"),
        ZBLLAlgorithm(id: "zbll-l-5-02", family: .l, setName: "L5", caseNumber: 2, algorithm: "(U) R' U2 R' D' r U2 r' D R2"),
        ZBLLAlgorithm(id: "zbll-l-5-03", family: .l, setName: "L5", caseNumber: 3, algorithm: "(U2) R D R' U2 R D' R' U' R' U2 R U' R' U' R"),
        ZBLLAlgorithm(id: "zbll-l-5-04", family: .l, setName: "L5", caseNumber: 4, algorithm: "(U2) R U2 R U R U' R2 D R' U R D' R U R'"),
        ZBLLAlgorithm(id: "zbll-l-5-05", family: .l, setName: "L5", caseNumber: 5, algorithm: "(U) R U R' U2 R U R' U2 y' R' U2 R U' R' U' R"),
        ZBLLAlgorithm(id: "zbll-l-5-06", family: .l, setName: "L5", caseNumber: 6, algorithm: "R' U2 R U R2 D' R U R' D R2"),
        ZBLLAlgorithm(id: "zbll-l-5-07", family: .l, setName: "L5", caseNumber: 7, algorithm: "(U) R U R' U' R U' R' U L' U R U' L U' R'"),
        ZBLLAlgorithm(id: "zbll-l-5-08", family: .l, setName: "L5", caseNumber: 8, algorithm: "(U) R U' R' U2 R U R' U2 R U R' U R2 D R' U' R D' R2"),
        ZBLLAlgorithm(id: "zbll-l-5-09", family: .l, setName: "L5", caseNumber: 9, algorithm: "(U) R' U2 R U2 R' U' R2 D R' U2 R D' R2 U2 R"),
        ZBLLAlgorithm(id: "zbll-l-5-10", family: .l, setName: "L5", caseNumber: 10, algorithm: "(U2) F' R U R' U' R' F R2 U' R' U' R U' R' U R U R'"),
        ZBLLAlgorithm(id: "zbll-l-5-11", family: .l, setName: "L5", caseNumber: 11, algorithm: "R U' R2 F2 R U2 R U2 R' F2 U2 R U' R'"),
        ZBLLAlgorithm(id: "zbll-l-5-12", family: .l, setName: "L5", caseNumber: 12, algorithm: "(U) R' U R2 D R' U R D' R' U2 R' U R U R' U' R"),
        ZBLLAlgorithm(id: "zbll-l-6-01", family: .l, setName: "L6", caseNumber: 1, algorithm: "(U2) R U2 R D R' U2 R D' R2"),
        ZBLLAlgorithm(id: "zbll-l-6-02", family: .l, setName: "L6", caseNumber: 2, algorithm: "(U) R' F' R U R' U' R' F R2 U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-l-6-03", family: .l, setName: "L6", caseNumber: 3, algorithm: "(U') L' U R U' L U R2 U2 R U R' U R"),
        ZBLLAlgorithm(id: "zbll-l-6-04", family: .l, setName: "L6", caseNumber: 4, algorithm: "(U') F R U R' U' R' F' U' R U R U' R' U' R' U R"),
        ZBLLAlgorithm(id: "zbll-l-6-05", family: .l, setName: "L6", caseNumber: 5, algorithm: "(U2) R' U' R U2 R' U' R y U2 R U2 R' U R U R'"),
        ZBLLAlgorithm(id: "zbll-l-6-06", family: .l, setName: "L6", caseNumber: 6, algorithm: "(U') R U2 R' U' R2 D R' U' R D' R2"),
        ZBLLAlgorithm(id: "zbll-l-6-07", family: .l, setName: "L6", caseNumber: 7, algorithm: "(U2) R' U' R U R' U R U' L U' R' U L' U R"),
        ZBLLAlgorithm(id: "zbll-l-6-08", family: .l, setName: "L6", caseNumber: 8, algorithm: "(U2) R' U R' D' R U R' U2 R U R' D U R U' R"),
        ZBLLAlgorithm(id: "zbll-l-6-09", family: .l, setName: "L6", caseNumber: 9, algorithm: "(U2) R U2 R' U2 R U R2 D' R U2 R' D R2 U2 R'"),
        ZBLLAlgorithm(id: "zbll-l-6-10", family: .l, setName: "L6", caseNumber: 10, algorithm: "(U') R U R' U R U2 R D R' U2 R D' R' U2 R'"),
        ZBLLAlgorithm(id: "zbll-l-6-11", family: .l, setName: "L6", caseNumber: 11, algorithm: "(U') R' U R2 B2 R' U2 R' U2 R B2 U2 R' U R"),
        ZBLLAlgorithm(id: "zbll-l-6-12", family: .l, setName: "L6", caseNumber: 12, algorithm: "(U2) R U' R2 D' R U' R' D R U2 R U' R' U' R U R'"),
        ZBLLAlgorithm(id: "zbll-pi-1-01", family: .pi, setName: "Pi1", caseNumber: 1, algorithm: "R' U' R U R U2 R' U' R U' R2 U2 R"),
        ZBLLAlgorithm(id: "zbll-pi-1-02", family: .pi, setName: "Pi1", caseNumber: 2, algorithm: "R U R' U' R' U2 R U R' U R2 U2 R'"),
        ZBLLAlgorithm(id: "zbll-pi-1-03", family: .pi, setName: "Pi1", caseNumber: 3, algorithm: "(U') R' U2 R U R' U R2 U R' U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-pi-1-04", family: .pi, setName: "Pi1", caseNumber: 4, algorithm: "(U) R U2 R' U' R U' R2 U' R U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-pi-1-05", family: .pi, setName: "Pi1", caseNumber: 5, algorithm: "(U') R U2 R' U2 R U' R' U2 R U' R' U2 R U R'"),
        ZBLLAlgorithm(id: "zbll-pi-1-06", family: .pi, setName: "Pi1", caseNumber: 6, algorithm: "(U) R' U2 R U2 R' U R U2 R' U R U2 R' U' R"),
        ZBLLAlgorithm(id: "zbll-pi-1-07", family: .pi, setName: "Pi1", caseNumber: 7, algorithm: "(U2) R U' R' U2 R U R' U2 R U R' U2 R U2 R'"),
        ZBLLAlgorithm(id: "zbll-pi-1-08", family: .pi, setName: "Pi1", caseNumber: 8, algorithm: "(U2) R' U R U2 R' U' R U2 R' U' R U2 R' U2 R"),
        ZBLLAlgorithm(id: "zbll-pi-1-09", family: .pi, setName: "Pi1", caseNumber: 9, algorithm: "R' U2 R2 U R2 U R2 U2 R'"),
        ZBLLAlgorithm(id: "zbll-pi-1-10", family: .pi, setName: "Pi1", caseNumber: 10, algorithm: "R U2 R2 U' R2 U' R2 U2 R"),
        ZBLLAlgorithm(id: "zbll-pi-1-11", family: .pi, setName: "Pi1", caseNumber: 11, algorithm: "R U R' U' R' U' R U R U R' U' R' U R U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-pi-1-12", family: .pi, setName: "Pi1", caseNumber: 12, algorithm: "R U2 R' U' R U' R' U' R U2 R' U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-pi-2-01", family: .pi, setName: "Pi2", caseNumber: 1, algorithm: "F R2 U' R U' R U' R' U2 R' U R2 F'"),
        ZBLLAlgorithm(id: "zbll-pi-2-02", family: .pi, setName: "Pi2", caseNumber: 2, algorithm: "(U2) F R2 U' R U2 R U R' U R' U R2 F'"),
        ZBLLAlgorithm(id: "zbll-pi-2-03", family: .pi, setName: "Pi2", caseNumber: 3, algorithm: "F U R' U' R2 U' R2 U2 R U2 R U R' F'"),
        ZBLLAlgorithm(id: "zbll-pi-2-04", family: .pi, setName: "Pi2", caseNumber: 4, algorithm: "r' U' R U' R' U R U' R' U R' F R F' U r"),
        ZBLLAlgorithm(id: "zbll-pi-2-05", family: .pi, setName: "Pi2", caseNumber: 5, algorithm: "(U) R U2 R' U' F' R U2 R' U' R U' R' F R U' R'"),
        ZBLLAlgorithm(id: "zbll-pi-2-06", family: .pi, setName: "Pi2", caseNumber: 6, algorithm: "(U) R' U' R' D' R U R' D R U2 R' D' R U2 R' D R2"),
        ZBLLAlgorithm(id: "zbll-pi-2-07", family: .pi, setName: "Pi2", caseNumber: 7, algorithm: "(U') R' U' R U R' U' R2 D R' U R D' R' U R' U2 R"),
        ZBLLAlgorithm(id: "zbll-pi-2-08", family: .pi, setName: "Pi2", caseNumber: 8, algorithm: "(U) R U R' U' R U R2 D' R U' R' D R U' R U2 R'"),
        ZBLLAlgorithm(id: "zbll-pi-2-09", family: .pi, setName: "Pi2", caseNumber: 9, algorithm: "(U2) R U2 R' U R' D' R U R' D R2 U' R' U R U' R'"),
        ZBLLAlgorithm(id: "zbll-pi-2-10", family: .pi, setName: "Pi2", caseNumber: 10, algorithm: "(U2) R' U2 R U' R D R' U' R D' R2 U R U' R' U R"),
        ZBLLAlgorithm(id: "zbll-pi-2-11", family: .pi, setName: "Pi2", caseNumber: 11, algorithm: "R2 D R' U' R D' R' U' R' U R U' R' U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-pi-2-12", family: .pi, setName: "Pi2", caseNumber: 12, algorithm: "R2 D' R U R' D R U R U' R' U R U R' U R"),
        ZBLLAlgorithm(id: "zbll-pi-3-01", family: .pi, setName: "Pi3", caseNumber: 1, algorithm: "(U') F U R U2 R' U R U R' F' R U2 R' U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-pi-3-02", family: .pi, setName: "Pi3", caseNumber: 2, algorithm: "r U' r' U' r U r' U' l R U' R' U l'"),
        ZBLLAlgorithm(id: "zbll-pi-3-03", family: .pi, setName: "Pi3", caseNumber: 3, algorithm: "r' U r U r' U' r U R2 F R F' R"),
        ZBLLAlgorithm(id: "zbll-pi-3-04", family: .pi, setName: "Pi3", caseNumber: 4, algorithm: "r' U' R U' R' U2 r U' R U2 R' U2 R' F R F'"),
        ZBLLAlgorithm(id: "zbll-pi-3-05", family: .pi, setName: "Pi3", caseNumber: 5, algorithm: "R' U' R U R2 F' R U R U' R' F U' R U R' U R"),
        ZBLLAlgorithm(id: "zbll-pi-3-06", family: .pi, setName: "Pi3", caseNumber: 6, algorithm: "R U2 R D' R U' R' D R' U' R2 U2 R"),
        ZBLLAlgorithm(id: "zbll-pi-3-07", family: .pi, setName: "Pi3", caseNumber: 7, algorithm: "R' U' R U' R2 D' R U R' D R2 U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-pi-3-08", family: .pi, setName: "Pi3", caseNumber: 8, algorithm: "(U2) L' U R U' L U' R' U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-pi-3-09", family: .pi, setName: "Pi3", caseNumber: 9, algorithm: "R U' L' U R' U L U L' U L"),
        ZBLLAlgorithm(id: "zbll-pi-3-10", family: .pi, setName: "Pi3", caseNumber: 10, algorithm: "(U) R2 D' R U2 R' D R2 U R2 D' R U R' D R2"),
        ZBLLAlgorithm(id: "zbll-pi-3-11", family: .pi, setName: "Pi3", caseNumber: 11, algorithm: "(U') R2 D R' U2 R D' R2 U' R2 D R' U' R D' R2"),
        ZBLLAlgorithm(id: "zbll-pi-3-12", family: .pi, setName: "Pi3", caseNumber: 12, algorithm: "(U2) R U2 R' U' R U r' F2 r U2 R' U' r' F r"),
        ZBLLAlgorithm(id: "zbll-pi-4-01", family: .pi, setName: "Pi4", caseNumber: 1, algorithm: "(U) R U2 R2 U' R U' R' U2 F R U R U' R' F'"),
        ZBLLAlgorithm(id: "zbll-pi-4-02", family: .pi, setName: "Pi4", caseNumber: 2, algorithm: "(U') R U R' U R U2 R2 F' r U R U' r' F"),
        ZBLLAlgorithm(id: "zbll-pi-4-03", family: .pi, setName: "Pi4", caseNumber: 3, algorithm: "(U') r' F' r U' r' F2 r2 U R' U' r' F R F'"),
        ZBLLAlgorithm(id: "zbll-pi-4-04", family: .pi, setName: "Pi4", caseNumber: 4, algorithm: "F R U R' U' R' F' R U2 R' U' R2 U' R2 U2 R"),
        ZBLLAlgorithm(id: "zbll-pi-4-05", family: .pi, setName: "Pi4", caseNumber: 5, algorithm: "(U) R' U' R L U2 R' U2 R U2 L' U R' U2 R"),
        ZBLLAlgorithm(id: "zbll-pi-4-06", family: .pi, setName: "Pi4", caseNumber: 6, algorithm: "(U') F U' R U' R' U R U R' U2 R U2 R' U F' U"),
        ZBLLAlgorithm(id: "zbll-pi-4-07", family: .pi, setName: "Pi4", caseNumber: 7, algorithm: "(U) R2 D' R U' R' D R U R' D' R U R' D R U R U' R' U' R"),
        ZBLLAlgorithm(id: "zbll-pi-4-08", family: .pi, setName: "Pi4", caseNumber: 8, algorithm: "R' U' F' R U R' U' R' F R2 U2 R' U2 R"),
        ZBLLAlgorithm(id: "zbll-pi-4-09", family: .pi, setName: "Pi4", caseNumber: 9, algorithm: "(U') R U R' U R U' R' U' R' F' R U2 R U2 R' F"),
        ZBLLAlgorithm(id: "zbll-pi-4-10", family: .pi, setName: "Pi4", caseNumber: 10, algorithm: "(U2) R' U' R' D' R U R' D R' U R' U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-pi-4-11", family: .pi, setName: "Pi4", caseNumber: 11, algorithm: "(U2) R U R D R' U' R D' R U' R U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-pi-4-12", family: .pi, setName: "Pi4", caseNumber: 12, algorithm: "(U) F U R U' R' U R U2 R' U' R U R' F'"),
        ZBLLAlgorithm(id: "zbll-pi-5-01", family: .pi, setName: "Pi5", caseNumber: 1, algorithm: "r' F' r U r U2 r' F2 U' R U R' U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-pi-5-02", family: .pi, setName: "Pi5", caseNumber: 2, algorithm: "(U2) R U2 R' U2 R' F R2 U' R' U2 R U2 R' U' F'"),
        ZBLLAlgorithm(id: "zbll-pi-5-03", family: .pi, setName: "Pi5", caseNumber: 3, algorithm: "R' F R U R' U' R' F' R2 U' R' U R U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-pi-5-04", family: .pi, setName: "Pi5", caseNumber: 4, algorithm: "R' L U2 R2 U R2 U R U L' U' R U2 R'"),
        ZBLLAlgorithm(id: "zbll-pi-5-05", family: .pi, setName: "Pi5", caseNumber: 5, algorithm: "l U2 l' U2 R' U2 R B2 U R' U R"),
        ZBLLAlgorithm(id: "zbll-pi-5-06", family: .pi, setName: "Pi5", caseNumber: 6, algorithm: "(U') R U R' U F2 R U2 R' U2 R' F2 R"),
        ZBLLAlgorithm(id: "zbll-pi-5-07", family: .pi, setName: "Pi5", caseNumber: 7, algorithm: "(U') R' U2 R U R' U R2 U' L' U R' U' L"),
        ZBLLAlgorithm(id: "zbll-pi-5-08", family: .pi, setName: "Pi5", caseNumber: 8, algorithm: "(U) R U R' U R U' R' U R U' R D R' U' R D' R2"),
        ZBLLAlgorithm(id: "zbll-pi-5-09", family: .pi, setName: "Pi5", caseNumber: 9, algorithm: "R U R' U' R' F R2 U R' U' R U R' U' F'"),
        ZBLLAlgorithm(id: "zbll-pi-5-10", family: .pi, setName: "Pi5", caseNumber: 10, algorithm: "(U2) R' U' R U' R' U' R U' x' U L' U L U2 R U' R' U x"),
        ZBLLAlgorithm(id: "zbll-pi-5-11", family: .pi, setName: "Pi5", caseNumber: 11, algorithm: "R U2 R' U' R U R' U2 L' U R U' M' x'"),
        ZBLLAlgorithm(id: "zbll-pi-5-12", family: .pi, setName: "Pi5", caseNumber: 12, algorithm: "(U') L R' U' R U L' U2 R' U R U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-pi-6-01", family: .pi, setName: "Pi6", caseNumber: 1, algorithm: "(U') R U R' U R U' R' U F2 r U2 r' U' r' F r"),
        ZBLLAlgorithm(id: "zbll-pi-6-02", family: .pi, setName: "Pi6", caseNumber: 2, algorithm: "(U) F U R U2 R' U2 R U R2 F' R U2 R U2 R'"),
        ZBLLAlgorithm(id: "zbll-pi-6-03", family: .pi, setName: "Pi6", caseNumber: 3, algorithm: "R U' R' U' R U' R' U R U R' U R' F' R U R U' R' F"),
        ZBLLAlgorithm(id: "zbll-pi-6-04", family: .pi, setName: "Pi6", caseNumber: 4, algorithm: "R L' U2 R2 U' R2 U' R' U' L U R' U2 R"),
        ZBLLAlgorithm(id: "zbll-pi-6-05", family: .pi, setName: "Pi6", caseNumber: 5, algorithm: "R' F2 R U2 R U2 R' F2 U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-pi-6-06", family: .pi, setName: "Pi6", caseNumber: 6, algorithm: "(U) R' U' R U' B2 R' U2 R U2 l U2 l'"),
        ZBLLAlgorithm(id: "zbll-pi-6-07", family: .pi, setName: "Pi6", caseNumber: 7, algorithm: "(U) R U2 R' U' R U' R2 U L U' R U L'"),
        ZBLLAlgorithm(id: "zbll-pi-6-08", family: .pi, setName: "Pi6", caseNumber: 8, algorithm: "(U') R' U' R U' R' U R U' R' U R' D' R U R' D R2"),
        ZBLLAlgorithm(id: "zbll-pi-6-09", family: .pi, setName: "Pi6", caseNumber: 9, algorithm: "(U) F U R U' R' U R U' R2 F' R U R U' R'"),
        ZBLLAlgorithm(id: "zbll-pi-6-10", family: .pi, setName: "Pi6", caseNumber: 10, algorithm: "R U R' U R U2 R' U' R L' U R' U' L U2 R U2 R'"),
        ZBLLAlgorithm(id: "zbll-pi-6-11", family: .pi, setName: "Pi6", caseNumber: 11, algorithm: "R' U2 R U R' U' R U2 L U' R' U R L'"),
        ZBLLAlgorithm(id: "zbll-pi-6-12", family: .pi, setName: "Pi6", caseNumber: 12, algorithm: "(U) R L' U R' U' L U2 R U' R' U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-h-1-01", family: .h, setName: "H1", caseNumber: 1, algorithm: "R U2 R' U' R U' R' U' R' U' R U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-h-1-02", family: .h, setName: "H1", caseNumber: 2, algorithm: "R' U2 R U R' U R U R U R' U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-h-1-03", family: .h, setName: "H1", caseNumber: 3, algorithm: "(U) R' U' R U' R' U R U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-h-1-04", family: .h, setName: "H1", caseNumber: 4, algorithm: "(U') R U R' U R U' R' U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-h-1-05", family: .h, setName: "H1", caseNumber: 5, algorithm: "R' U2 R U R' U' R U R' U R"),
        ZBLLAlgorithm(id: "zbll-h-1-06", family: .h, setName: "H1", caseNumber: 6, algorithm: "R U2 R' U' R U R' U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-h-1-07", family: .h, setName: "H1", caseNumber: 7, algorithm: "(U) R U R' U R U' R' U R U' R' U R' U' R2 U' R' U R' U R"),
        ZBLLAlgorithm(id: "zbll-h-1-08", family: .h, setName: "H1", caseNumber: 8, algorithm: "(U) R U R' U R U2 R' U' R' U2 R U R' U R"),
        ZBLLAlgorithm(id: "zbll-h-2-01", family: .h, setName: "H2", caseNumber: 1, algorithm: "(U) x' U' R U' R' U R' F2 R U' R U R' U x"),
        ZBLLAlgorithm(id: "zbll-h-2-02", family: .h, setName: "H2", caseNumber: 2, algorithm: "F U R U' R' U R U' R' U R U' R' F'"),
        ZBLLAlgorithm(id: "zbll-h-2-03", family: .h, setName: "H2", caseNumber: 3, algorithm: "R U R' y' U R' U R U' R2 F R F' R"),
        ZBLLAlgorithm(id: "zbll-h-2-04", family: .h, setName: "H2", caseNumber: 4, algorithm: "R' U' R y U' R U' R' U R l U' R' U l'"),
        ZBLLAlgorithm(id: "zbll-h-2-05", family: .h, setName: "H2", caseNumber: 5, algorithm: "F R U R' U' R U R' U' F' U R' F' U' F U R"),
        ZBLLAlgorithm(id: "zbll-h-2-06", family: .h, setName: "H2", caseNumber: 6, algorithm: "R' U' R U' R' U2 R U R' U' R U R' F' R U R' U' R' F R2"),
        ZBLLAlgorithm(id: "zbll-h-2-07", family: .h, setName: "H2", caseNumber: 7, algorithm: "(U) L' U L U' L' U' L U R' U' R U L' U' L U2 R' U' R"),
        ZBLLAlgorithm(id: "zbll-h-2-08", family: .h, setName: "H2", caseNumber: 8, algorithm: "(U) R U' R' U R U R' U' L U L' U' R U R' U2 L U L'"),
        ZBLLAlgorithm(id: "zbll-h-3-01", family: .h, setName: "H3", caseNumber: 1, algorithm: "(U2) R U R' U R U2 R' F R U' R' U' R U2 R' U' F'"),
        ZBLLAlgorithm(id: "zbll-h-3-02", family: .h, setName: "H3", caseNumber: 2, algorithm: "l U' R U R' l' U r U' r' U r U r'"),
        ZBLLAlgorithm(id: "zbll-h-3-03", family: .h, setName: "H3", caseNumber: 3, algorithm: "(U2) R' F R' F' R2 U' r' U r U' r' U' r"),
        ZBLLAlgorithm(id: "zbll-h-3-04", family: .h, setName: "H3", caseNumber: 4, algorithm: "(U) R' U' R U' R' U' L U' R U L'"),
        ZBLLAlgorithm(id: "zbll-h-3-05", family: .h, setName: "H3", caseNumber: 5, algorithm: "(U) R U R' U R U L' U R' U' L"),
        ZBLLAlgorithm(id: "zbll-h-3-06", family: .h, setName: "H3", caseNumber: 6, algorithm: "(U') R' U' R U' R U R2 U R2 U L' U R' U' L"),
        ZBLLAlgorithm(id: "zbll-h-3-07", family: .h, setName: "H3", caseNumber: 7, algorithm: "(U') R U R' U R' U' R2 U' R2 U' L U' R U L'"),
        ZBLLAlgorithm(id: "zbll-h-3-08", family: .h, setName: "H3", caseNumber: 8, algorithm: "R U2 R2 U' R' D R' U' R D' R U2 R"),
        ZBLLAlgorithm(id: "zbll-h-3-09", family: .h, setName: "H3", caseNumber: 9, algorithm: "R U2 R' U' R2 D R' U R D' R2 U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-h-3-10", family: .h, setName: "H3", caseNumber: 10, algorithm: "(U2) R U R' U' L' U2 R U2 R' U L U' r' F2 r"),
        ZBLLAlgorithm(id: "zbll-h-3-11", family: .h, setName: "H3", caseNumber: 11, algorithm: "(U') R2 D' R U' R' D R2 U' R2 D' R U2 R' D R2"),
        ZBLLAlgorithm(id: "zbll-h-3-12", family: .h, setName: "H3", caseNumber: 12, algorithm: "(U') R2 D R' U R D' R2 U R2 D R' U2 R D' R2"),
        ZBLLAlgorithm(id: "zbll-h-4-01", family: .h, setName: "H4", caseNumber: 1, algorithm: "(U2) F R' F' r U R U' r2 F2 r U r' F r"),
        ZBLLAlgorithm(id: "zbll-h-4-02", family: .h, setName: "H4", caseNumber: 2, algorithm: "(U) R U R' U' R' F R U R U' R' F' R U R' U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-h-4-03", family: .h, setName: "H4", caseNumber: 3, algorithm: "R' U2 R U' L U2 R' U2 R U2 L' R' U R"),
        ZBLLAlgorithm(id: "zbll-h-4-04", family: .h, setName: "H4", caseNumber: 4, algorithm: "R U2 R' U L' U2 R U2 R' U2 L R U' R'"),
        ZBLLAlgorithm(id: "zbll-h-4-05", family: .h, setName: "H4", caseNumber: 5, algorithm: "(U') F U' R U2 R' U2 R U' R' U' R U R' U F'"),
        ZBLLAlgorithm(id: "zbll-h-4-06", family: .h, setName: "H4", caseNumber: 6, algorithm: "(U') R' F R U R' U' F' R U' R' U R' F R F' U R"),
        ZBLLAlgorithm(id: "zbll-h-4-07", family: .h, setName: "H4", caseNumber: 7, algorithm: "(U') R U2 R' U' R U' R D' R U' R' D R U R"),
        ZBLLAlgorithm(id: "zbll-h-4-08", family: .h, setName: "H4", caseNumber: 8, algorithm: "R U2 R2 F U' R2 U' R2 U F' U R"),
        ZBLLAlgorithm(id: "zbll-h-4-09", family: .h, setName: "H4", caseNumber: 9, algorithm: "(U2) R' U2 R U2 R2 F' R U R U' R' F U R"),
        ZBLLAlgorithm(id: "zbll-h-4-10", family: .h, setName: "H4", caseNumber: 10, algorithm: "(U') F B' R2 B R2 U' R2 U' R2 U R2 F'"),
        ZBLLAlgorithm(id: "zbll-h-4-11", family: .h, setName: "H4", caseNumber: 11, algorithm: "(U2) F R U R' U' R' F' U2 R U R' U R2 U2 R'"),
        ZBLLAlgorithm(id: "zbll-h-4-12", family: .h, setName: "H4", caseNumber: 12, algorithm: "(U) F R U' R' U R U2 R' U' R U R' U' F'"),
        ZBLLAlgorithm(id: "zbll-s-1-01", family: .sune, setName: "S1", caseNumber: 1, algorithm: "(U') R' U R2 U R' U R U2 R U2 R U R' U R2"),
        ZBLLAlgorithm(id: "zbll-s-1-02", family: .sune, setName: "S1", caseNumber: 2, algorithm: "(U') R' U2 R2 U R U' R' U R U R2 U' R'"),
        ZBLLAlgorithm(id: "zbll-s-1-03", family: .sune, setName: "S1", caseNumber: 3, algorithm: "R U R' U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-s-1-04", family: .sune, setName: "S1", caseNumber: 4, algorithm: "(U') R' U2 R U R' U R"),
        ZBLLAlgorithm(id: "zbll-s-1-05", family: .sune, setName: "S1", caseNumber: 5, algorithm: "R U R2 U' R2 U' R2 U2 R2 U2 R'"),
        ZBLLAlgorithm(id: "zbll-s-1-06", family: .sune, setName: "S1", caseNumber: 6, algorithm: "(U2) R' U' R U' R U R2 U R2 U2 R'"),
        ZBLLAlgorithm(id: "zbll-s-1-07", family: .sune, setName: "S1", caseNumber: 7, algorithm: "(U') R U R' U' R' U2 R U R U' R' U R' U R"),
        ZBLLAlgorithm(id: "zbll-s-1-08", family: .sune, setName: "S1", caseNumber: 8, algorithm: "(U') R' U' R U R U R' U' R' U R U R U' R'"),
        ZBLLAlgorithm(id: "zbll-s-1-09", family: .sune, setName: "S1", caseNumber: 9, algorithm: "R U R' U R U' R' U R' U' R2 U' R' U R' U R"),
        ZBLLAlgorithm(id: "zbll-s-1-10", family: .sune, setName: "S1", caseNumber: 10, algorithm: "R U R' U R U R U R U R U' R' U' R2"),
        ZBLLAlgorithm(id: "zbll-s-1-11", family: .sune, setName: "S1", caseNumber: 11, algorithm: "(U) R U R' U R' U' R2 U' R' U R' U' R U R' U R"),
        ZBLLAlgorithm(id: "zbll-s-1-12", family: .sune, setName: "S1", caseNumber: 12, algorithm: "R U R' U R U' R' U R' U' R' U R U' R' U' R2 U R"),
        ZBLLAlgorithm(id: "zbll-s-2-01", family: .sune, setName: "S2", caseNumber: 1, algorithm: "F U' R' U R U F' R U R2 U R2 U2 R'"),
        ZBLLAlgorithm(id: "zbll-s-2-02", family: .sune, setName: "S2", caseNumber: 2, algorithm: "(U) R' D' R U' R' D R U2 R U R' U2 R U R'"),
        ZBLLAlgorithm(id: "zbll-s-2-03", family: .sune, setName: "S2", caseNumber: 3, algorithm: "R' U2 R U R' U' R F U' R' U' R U F'"),
        ZBLLAlgorithm(id: "zbll-s-2-04", family: .sune, setName: "S2", caseNumber: 4, algorithm: "R' U R U2 R' U R U2 R D R' U' R D' R'"),
        ZBLLAlgorithm(id: "zbll-s-2-05", family: .sune, setName: "S2", caseNumber: 5, algorithm: "L' U2 R U' R' U2 L U R U' R' U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-s-2-06", family: .sune, setName: "S2", caseNumber: 6, algorithm: "(U) F R U R' U' R U R2 U' F' U R U R U' R'"),
        ZBLLAlgorithm(id: "zbll-s-2-07", family: .sune, setName: "S2", caseNumber: 7, algorithm: "(U2) R U R' F' R U R' U R U2 R' F R U' R'"),
        ZBLLAlgorithm(id: "zbll-s-2-08", family: .sune, setName: "S2", caseNumber: 8, algorithm: "(U) R U2 L' R' U2 R U2 R' U2 L U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-s-2-09", family: .sune, setName: "S2", caseNumber: 9, algorithm: "(U') R U' R2 U2 D' R U R' U D R2 U R'"),
        ZBLLAlgorithm(id: "zbll-s-2-10", family: .sune, setName: "S2", caseNumber: 10, algorithm: "(U) F U R' F R F' R U' R' U R U' R' F'"),
        ZBLLAlgorithm(id: "zbll-s-2-11", family: .sune, setName: "S2", caseNumber: 11, algorithm: "R U R' U' L' U R U' L U' L' U R' U' L"),
        ZBLLAlgorithm(id: "zbll-s-2-12", family: .sune, setName: "S2", caseNumber: 12, algorithm: "(U2) r' F2 R F' r U' R' U r' F r U2 R U2 R'"),
        ZBLLAlgorithm(id: "zbll-s-3-01", family: .sune, setName: "S3", caseNumber: 1, algorithm: "R U' L' U R' U' L"),
        ZBLLAlgorithm(id: "zbll-s-3-02", family: .sune, setName: "S3", caseNumber: 2, algorithm: "(U) R' U2 R U R' U' R' D' R U2 R' D R2"),
        ZBLLAlgorithm(id: "zbll-s-3-03", family: .sune, setName: "S3", caseNumber: 3, algorithm: "(U') R' D U' R' U R U2 D' R2 U R' U' R'"),
        ZBLLAlgorithm(id: "zbll-s-3-04", family: .sune, setName: "S3", caseNumber: 4, algorithm: "(U) R' U' R' U R2 D' U2 R U R' U' D R'"),
        ZBLLAlgorithm(id: "zbll-s-3-05", family: .sune, setName: "S3", caseNumber: 5, algorithm: "R2 D R' U2 R D' R' U' R' U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-s-3-06", family: .sune, setName: "S3", caseNumber: 6, algorithm: "D' R U R' U R U' R' U' D R2 U' R U' R' U R' U R2"),
        ZBLLAlgorithm(id: "zbll-s-3-07", family: .sune, setName: "S3", caseNumber: 7, algorithm: "R U R' U R U R' U' R U R D R' U' R D' R' U2 R'"),
        ZBLLAlgorithm(id: "zbll-s-3-08", family: .sune, setName: "S3", caseNumber: 8, algorithm: "(U') R' U2 R U R' U' R' D' R U' R' D R U R U' R' U' R"),
        ZBLLAlgorithm(id: "zbll-s-3-09", family: .sune, setName: "S3", caseNumber: 9, algorithm: "(U') R' U2 F' R U R' U' R' F R U2 R"),
        ZBLLAlgorithm(id: "zbll-s-3-10", family: .sune, setName: "S3", caseNumber: 10, algorithm: "R2 U R U R' U' R' U' R' L' U R' U' L"),
        ZBLLAlgorithm(id: "zbll-s-3-11", family: .sune, setName: "S3", caseNumber: 11, algorithm: "(U) R U2 R' U2 R' F R2 U R' U' R U R' U' F'"),
        ZBLLAlgorithm(id: "zbll-s-3-12", family: .sune, setName: "S3", caseNumber: 12, algorithm: "R U R' U R U' R' U' R' F R2 U' R' U' R U R' F'"),
        ZBLLAlgorithm(id: "zbll-s-4-01", family: .sune, setName: "S4", caseNumber: 1, algorithm: "R' D R2 D' R2 U R2 D R2 D' R2 U' R'"),
        ZBLLAlgorithm(id: "zbll-s-4-02", family: .sune, setName: "S4", caseNumber: 2, algorithm: "(U') R U R' U R U' R D R' U' R D' R2"),
        ZBLLAlgorithm(id: "zbll-s-4-03", family: .sune, setName: "S4", caseNumber: 3, algorithm: "(U2) R U' R' U' R U' R' U2 R U R2 D' R U2 R' D R"),
        ZBLLAlgorithm(id: "zbll-s-4-04", family: .sune, setName: "S4", caseNumber: 4, algorithm: "(U) F U R U' R' U R U' l U' R2 D' R U R' x"),
        ZBLLAlgorithm(id: "zbll-s-4-05", family: .sune, setName: "S4", caseNumber: 5, algorithm: "(U2) R2 D' R U' R' D R U' R U R' U R"),
        ZBLLAlgorithm(id: "zbll-s-4-06", family: .sune, setName: "S4", caseNumber: 6, algorithm: "(U) R U2 R' L' U2 R U R' U2 L R U2 R'"),
        ZBLLAlgorithm(id: "zbll-s-4-07", family: .sune, setName: "S4", caseNumber: 7, algorithm: "R' D' R U R' D R2 U' R' U R U R' U' R U2 R' U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-s-4-08", family: .sune, setName: "S4", caseNumber: 8, algorithm: "R U' R' U' R U R D R' U2 R D' R2 U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-s-4-09", family: .sune, setName: "S4", caseNumber: 9, algorithm: "(U') R' U2 R' D' R U R' D R U' R U R' U R"),
        ZBLLAlgorithm(id: "zbll-s-4-10", family: .sune, setName: "S4", caseNumber: 10, algorithm: "(U) R' U' R U' R2 F' R U R U' R' F U2 R"),
        ZBLLAlgorithm(id: "zbll-s-4-11", family: .sune, setName: "S4", caseNumber: 11, algorithm: "(U2) R U R' U R' D' R U R' D R U' R U2 R'"),
        ZBLLAlgorithm(id: "zbll-s-4-12", family: .sune, setName: "S4", caseNumber: 12, algorithm: "(U2) R U2 R' U' R U R' U' R U R D R' U2 R D' R2"),
        ZBLLAlgorithm(id: "zbll-s-5-01", family: .sune, setName: "S5", caseNumber: 1, algorithm: "f R' F' R U2 R U2 R' U2 S'"),
        ZBLLAlgorithm(id: "zbll-s-5-02", family: .sune, setName: "S5", caseNumber: 2, algorithm: "(U) R' D' R U R' D R2 U R' U2 R U R'"),
        ZBLLAlgorithm(id: "zbll-s-5-03", family: .sune, setName: "S5", caseNumber: 3, algorithm: "R' D R' U R D' U R U' R' U' R2 U R U' R'"),
        ZBLLAlgorithm(id: "zbll-s-5-04", family: .sune, setName: "S5", caseNumber: 4, algorithm: "(U) R' U2 R U R2 D' R U' R' D R U2 R"),
        ZBLLAlgorithm(id: "zbll-s-5-05", family: .sune, setName: "S5", caseNumber: 5, algorithm: "(U2) R2 D' r U2 r' D R2 U R' U R"),
        ZBLLAlgorithm(id: "zbll-s-5-06", family: .sune, setName: "S5", caseNumber: 6, algorithm: "R' U2 R U R' U R' D' R U2 R' D R U2 R"),
        ZBLLAlgorithm(id: "zbll-s-5-07", family: .sune, setName: "S5", caseNumber: 7, algorithm: "R L' U R' U' L U2 R U2 R'"),
        ZBLLAlgorithm(id: "zbll-s-5-08", family: .sune, setName: "S5", caseNumber: 8, algorithm: "(U2) R2 D' R U2 R' D R2 U R' U R"),
        ZBLLAlgorithm(id: "zbll-s-5-09", family: .sune, setName: "S5", caseNumber: 9, algorithm: "R2 F R U R U' R' F' R U' R' U R"),
        ZBLLAlgorithm(id: "zbll-s-5-10", family: .sune, setName: "S5", caseNumber: 10, algorithm: "(U) R U R' U R' U' R' D' R U R' D R' U2 R'"),
        ZBLLAlgorithm(id: "zbll-s-5-11", family: .sune, setName: "S5", caseNumber: 11, algorithm: "(U') R' U' F U' R2 U R2 U F' R U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-s-5-12", family: .sune, setName: "S5", caseNumber: 12, algorithm: "(U') R' U' R' D' R U' R' D R' U R2 U R U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-s-6-01", family: .sune, setName: "S6", caseNumber: 1, algorithm: "(U2) R U R' U' R U R2 D' R U2 R' D R2 U2 R'"),
        ZBLLAlgorithm(id: "zbll-s-6-02", family: .sune, setName: "S6", caseNumber: 2, algorithm: "R U R' U R U' R2 F' R U R U' R' F R U' R'"),
        ZBLLAlgorithm(id: "zbll-s-6-03", family: .sune, setName: "S6", caseNumber: 3, algorithm: "(U2) R U R' U R2 D r' U2 r D' R2"),
        ZBLLAlgorithm(id: "zbll-s-6-04", family: .sune, setName: "S6", caseNumber: 4, algorithm: "R' U R U2 R' U R2 D R' U R D' R'"),
        ZBLLAlgorithm(id: "zbll-s-6-05", family: .sune, setName: "S6", caseNumber: 5, algorithm: "(U') R' U' R U R2 U' R' U' R U D' R U R' D R'"),
        ZBLLAlgorithm(id: "zbll-s-6-06", family: .sune, setName: "S6", caseNumber: 6, algorithm: "(U2) R U R' U R2 D R' U2 R D' R2"),
        ZBLLAlgorithm(id: "zbll-s-6-07", family: .sune, setName: "S6", caseNumber: 7, algorithm: "(U2) R' U2 R U2 L U' R' U L' R"),
        ZBLLAlgorithm(id: "zbll-s-6-08", family: .sune, setName: "S6", caseNumber: 8, algorithm: "R U2 R D R' U2 R D' R' U R' U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-s-6-09", family: .sune, setName: "S6", caseNumber: 9, algorithm: "R U R2 F' R U2 R U2 R' F R U' R'"),
        ZBLLAlgorithm(id: "zbll-s-6-10", family: .sune, setName: "S6", caseNumber: 10, algorithm: "(U) R U R' U' R U R2 D' R U R' D R U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-s-6-11", family: .sune, setName: "S6", caseNumber: 11, algorithm: "F' R U R' U R U2 R' F U R U' R' U2 R U' R'"),
        ZBLLAlgorithm(id: "zbll-s-6-12", family: .sune, setName: "S6", caseNumber: 12, algorithm: "(U) R' F R U R' U' R' F' D' R U R' D R2"),
        ZBLLAlgorithm(id: "zbll-as-1-01", family: .antiSune, setName: "AS1", caseNumber: 1, algorithm: "(U) R U' R2 U' R U' R' U2 R' U2 R' U' R U' R2"),
        ZBLLAlgorithm(id: "zbll-as-1-02", family: .antiSune, setName: "AS1", caseNumber: 2, algorithm: "(U) R U2 R2 U' R' U R U' R' U' R2 U R"),
        ZBLLAlgorithm(id: "zbll-as-1-03", family: .antiSune, setName: "AS1", caseNumber: 3, algorithm: "R' U' R U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-as-1-04", family: .antiSune, setName: "AS1", caseNumber: 4, algorithm: "(U) R U2 R' U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-as-1-05", family: .antiSune, setName: "AS1", caseNumber: 5, algorithm: "R' U' R2 U R2 U R2 U2 R2 U2 R"),
        ZBLLAlgorithm(id: "zbll-as-1-06", family: .antiSune, setName: "AS1", caseNumber: 6, algorithm: "(U2) R U R' U R' U' R2 U' R2 U2 R"),
        ZBLLAlgorithm(id: "zbll-as-1-07", family: .antiSune, setName: "AS1", caseNumber: 7, algorithm: "(U) R' U' R U R U2 R' U' R' U R U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-as-1-08", family: .antiSune, setName: "AS1", caseNumber: 8, algorithm: "(U) R U R' U' R' U' R U R U' R' U' R' U R"),
        ZBLLAlgorithm(id: "zbll-as-1-09", family: .antiSune, setName: "AS1", caseNumber: 9, algorithm: "(U) R U R' U R' U' R U R' U' R2 U' R2 U R U' R' U R"),
        ZBLLAlgorithm(id: "zbll-as-1-10", family: .antiSune, setName: "AS1", caseNumber: 10, algorithm: "R' U' R U' R' U' R' U' R' U' R' U R U R2"),
        ZBLLAlgorithm(id: "zbll-as-1-11", family: .antiSune, setName: "AS1", caseNumber: 11, algorithm: "(U) R U R' U' R U R2 U' R2 U' R' U R U' R' U R' U R"),
        ZBLLAlgorithm(id: "zbll-as-1-12", family: .antiSune, setName: "AS1", caseNumber: 12, algorithm: "(U2) R U R' U R' U' R' U R U' R' U' R' U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-as-2-01", family: .antiSune, setName: "AS2", caseNumber: 1, algorithm: "(U') R U2 R2 U' R2 U' R' F U' R' U' R U F'"),
        ZBLLAlgorithm(id: "zbll-as-2-02", family: .antiSune, setName: "AS2", caseNumber: 2, algorithm: "(U') R D R' U R D' R' U2 R' U' R U2 R' U' R"),
        ZBLLAlgorithm(id: "zbll-as-2-03", family: .antiSune, setName: "AS2", caseNumber: 3, algorithm: "(U') R U2 R' U' R U R' L' U R U' L U2 R'"),
        ZBLLAlgorithm(id: "zbll-as-2-04", family: .antiSune, setName: "AS2", caseNumber: 4, algorithm: "R U' R' U2 R U' R' U2 R' D' R U R' D R"),
        ZBLLAlgorithm(id: "zbll-as-2-05", family: .antiSune, setName: "AS2", caseNumber: 5, algorithm: "(U') F U' R' U R U F' R' U R U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-as-2-06", family: .antiSune, setName: "AS2", caseNumber: 6, algorithm: "(U) R U R' U L' U2 R U2 R' U2 R L U2 R'"),
        ZBLLAlgorithm(id: "zbll-as-2-07", family: .antiSune, setName: "AS2", caseNumber: 7, algorithm: "R U R' F' R U2 R' U' R U' R' F R U' R'"),
        ZBLLAlgorithm(id: "zbll-as-2-08", family: .antiSune, setName: "AS2", caseNumber: 8, algorithm: "R U R' U' R' U' F U R2 U' R' U R U' R' F'"),
        ZBLLAlgorithm(id: "zbll-as-2-09", family: .antiSune, setName: "AS2", caseNumber: 9, algorithm: "(U) R' U R2 U2 D R' U' R U' D' R2 U' R"),
        ZBLLAlgorithm(id: "zbll-as-2-10", family: .antiSune, setName: "AS2", caseNumber: 10, algorithm: "R' U R U R' U r U' R' U R U r' R' F R F' U R"),
        ZBLLAlgorithm(id: "zbll-as-2-11", family: .antiSune, setName: "AS2", caseNumber: 11, algorithm: "z D' R' D R U R' D' R U' R U R' D R U' z'"),
        ZBLLAlgorithm(id: "zbll-as-2-12", family: .antiSune, setName: "AS2", caseNumber: 12, algorithm: "R U2 R' U' R U r' F r U2 R' U' r' F2 r"),
        ZBLLAlgorithm(id: "zbll-as-3-01", family: .antiSune, setName: "AS3", caseNumber: 1, algorithm: "R' U L U' R U L'"),
        ZBLLAlgorithm(id: "zbll-as-3-02", family: .antiSune, setName: "AS3", caseNumber: 2, algorithm: "(U') R U2 R' U' R U R D R' U2 R D' R2"),
        ZBLLAlgorithm(id: "zbll-as-3-03", family: .antiSune, setName: "AS3", caseNumber: 3, algorithm: "(U) R D' U R U' R' U2 D R2 U' R U R"),
        ZBLLAlgorithm(id: "zbll-as-3-04", family: .antiSune, setName: "AS3", caseNumber: 4, algorithm: "(U') R U R U' R2 D U2 R' U' R U D' R"),
        ZBLLAlgorithm(id: "zbll-as-3-05", family: .antiSune, setName: "AS3", caseNumber: 5, algorithm: "R2 D' R U2 R' D R U R U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-as-3-06", family: .antiSune, setName: "AS3", caseNumber: 6, algorithm: "D R' U' R U' R' U R U D' R2 U R' U R U' R U' R2"),
        ZBLLAlgorithm(id: "zbll-as-3-07", family: .antiSune, setName: "AS3", caseNumber: 7, algorithm: "R' U' R U' R' U' R U R' U' R' D' R U R' D R U2 R"),
        ZBLLAlgorithm(id: "zbll-as-3-08", family: .antiSune, setName: "AS3", caseNumber: 8, algorithm: "(U) R U2 R' U' R U R D R' U R D' R' U' R' U R U R'"),
        ZBLLAlgorithm(id: "zbll-as-3-09", family: .antiSune, setName: "AS3", caseNumber: 9, algorithm: "(U2) F U R U' R' U R U' R2 F' R U2 R U2 R'"),
        ZBLLAlgorithm(id: "zbll-as-3-10", family: .antiSune, setName: "AS3", caseNumber: 10, algorithm: "(U2) F R U' R' U R U R2 F' R U R U R' U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-as-3-11", family: .antiSune, setName: "AS3", caseNumber: 11, algorithm: "(U2) R' U2 R' F' R U R U' R' F U2 R"),
        ZBLLAlgorithm(id: "zbll-as-3-12", family: .antiSune, setName: "AS3", caseNumber: 12, algorithm: "(U2) L' U R U' L R U R U R U' R' U' R2"),
        ZBLLAlgorithm(id: "zbll-as-4-01", family: .antiSune, setName: "AS4", caseNumber: 1, algorithm: "R D' R2 D R2 U' R2 D' R2 D R2 U R"),
        ZBLLAlgorithm(id: "zbll-as-4-02", family: .antiSune, setName: "AS4", caseNumber: 2, algorithm: "(U) R' U' R U' R' U R' D' R U R' D R2"),
        ZBLLAlgorithm(id: "zbll-as-4-03", family: .antiSune, setName: "AS4", caseNumber: 3, algorithm: "l U' R' D R2 U l' U R' U' R U R' U' F'"),
        ZBLLAlgorithm(id: "zbll-as-4-04", family: .antiSune, setName: "AS4", caseNumber: 4, algorithm: "(U') R' D' R U2 R' D R2 U' R' U2 R U R' U R U R'"),
        ZBLLAlgorithm(id: "zbll-as-4-05", family: .antiSune, setName: "AS4", caseNumber: 5, algorithm: "(U2) R2 D R' U R D' R' U R' U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-as-4-06", family: .antiSune, setName: "AS4", caseNumber: 6, algorithm: "(U) R U2 R' L' U2 R U' R' U2 L R U2 R'"),
        ZBLLAlgorithm(id: "zbll-as-4-07", family: .antiSune, setName: "AS4", caseNumber: 7, algorithm: "(U') R U R' U' R' U' R U R U' R' U' R2 D' R U' R' D R U2 R"),
        ZBLLAlgorithm(id: "zbll-as-4-08", family: .antiSune, setName: "AS4", caseNumber: 8, algorithm: "(U') R U2 R' U' R2 D R' U2 R D' R' U' R' U R U R'"),
        ZBLLAlgorithm(id: "zbll-as-4-09", family: .antiSune, setName: "AS4", caseNumber: 9, algorithm: "(U) R U2 R' U R' D' R U' R' D R U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-as-4-10", family: .antiSune, setName: "AS4", caseNumber: 10, algorithm: "(U') R2 D R' U2 R D' R' U' R' U R U' R' U R U2 R'"),
        ZBLLAlgorithm(id: "zbll-as-4-11", family: .antiSune, setName: "AS4", caseNumber: 11, algorithm: "(U2) R' U' R U' R D R' U' R D' R' U R' U2 R"),
        ZBLLAlgorithm(id: "zbll-as-4-12", family: .antiSune, setName: "AS4", caseNumber: 12, algorithm: "(U2) R' U2 F' R U R' U' R' F R2 U R' U R"),
        ZBLLAlgorithm(id: "zbll-as-5-01", family: .antiSune, setName: "AS5", caseNumber: 1, algorithm: "(U') R U2 R2 D' R U2 R' D R2 U' R' U R U' R'"),
        ZBLLAlgorithm(id: "zbll-as-5-02", family: .antiSune, setName: "AS5", caseNumber: 2, algorithm: "(U') R D R' U' R D' R2 U' R U2 R' U' R"),
        ZBLLAlgorithm(id: "zbll-as-5-03", family: .antiSune, setName: "AS5", caseNumber: 3, algorithm: "R D' R U' R' D U' R' U R U R2 U' R' U R"),
        ZBLLAlgorithm(id: "zbll-as-5-04", family: .antiSune, setName: "AS5", caseNumber: 4, algorithm: "R U R' F' R U R' U' R' F R2 U R' U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-as-5-05", family: .antiSune, setName: "AS5", caseNumber: 5, algorithm: "(U2) R2 D r' U2 r D' R2 U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-as-5-06", family: .antiSune, setName: "AS5", caseNumber: 6, algorithm: "R U2 R' U' R U' R D R' U2 R D' R' U2 R'"),
        ZBLLAlgorithm(id: "zbll-as-5-07", family: .antiSune, setName: "AS5", caseNumber: 7, algorithm: "L R' U' R U L' U2 R' U2 R"),
        ZBLLAlgorithm(id: "zbll-as-5-08", family: .antiSune, setName: "AS5", caseNumber: 8, algorithm: "(U2) R2 D R' U2 R D' R2 U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-as-5-09", family: .antiSune, setName: "AS5", caseNumber: 9, algorithm: "R U R' F' R U2 R' U2 R' F R2 U' R'"),
        ZBLLAlgorithm(id: "zbll-as-5-10", family: .antiSune, setName: "AS5", caseNumber: 10, algorithm: "(U') R' U' R U' R U R D R' U' R D' R U2 R"),
        ZBLLAlgorithm(id: "zbll-as-5-11", family: .antiSune, setName: "AS5", caseNumber: 11, algorithm: "(U) R U R' U2 R U R' U' F' R U2 R' U' R U' R' F"),
        ZBLLAlgorithm(id: "zbll-as-5-12", family: .antiSune, setName: "AS5", caseNumber: 12, algorithm: "R2 D' R U' R' D F R U R U' R' F' R"),
        ZBLLAlgorithm(id: "zbll-as-6-01", family: .antiSune, setName: "AS6", caseNumber: 1, algorithm: "(U') R U2 R' U' F' R U R' U' R' F R2 U' R'"),
        ZBLLAlgorithm(id: "zbll-as-6-02", family: .antiSune, setName: "AS6", caseNumber: 2, algorithm: "(U') R' U2 R' D' R U R' D R2 U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-as-6-03", family: .antiSune, setName: "AS6", caseNumber: 3, algorithm: "(U2) R' U' R U' R2 D' r U2 r' D R2"),
        ZBLLAlgorithm(id: "zbll-as-6-04", family: .antiSune, setName: "AS6", caseNumber: 4, algorithm: "R U' R' U2 R U' R2 D' R U' R' D R"),
        ZBLLAlgorithm(id: "zbll-as-6-05", family: .antiSune, setName: "AS6", caseNumber: 5, algorithm: "(U) R U R' U' R2 U R U R' U' D R' U' R D' R"),
        ZBLLAlgorithm(id: "zbll-as-6-06", family: .antiSune, setName: "AS6", caseNumber: 6, algorithm: "(U2) R' U' R U' R2 D' R U2 R' D R2"),
        ZBLLAlgorithm(id: "zbll-as-6-07", family: .antiSune, setName: "AS6", caseNumber: 7, algorithm: "(U2) R U2 R' U2 L' U R U' R' L"),
        ZBLLAlgorithm(id: "zbll-as-6-08", family: .antiSune, setName: "AS6", caseNumber: 8, algorithm: "R' U2 R' D' R U2 R' D R U' R U' R' U2 R"),
        ZBLLAlgorithm(id: "zbll-as-6-09", family: .antiSune, setName: "AS6", caseNumber: 9, algorithm: "R' U' R U R' F R U R' U' R' F' R2"),
        ZBLLAlgorithm(id: "zbll-as-6-10", family: .antiSune, setName: "AS6", caseNumber: 10, algorithm: "(U) R U2 R D' R U' R' D R U R U' R U' R'"),
        ZBLLAlgorithm(id: "zbll-as-6-11", family: .antiSune, setName: "AS6", caseNumber: 11, algorithm: "(U) R U R' U R' F U' R2 U' R2 U F' U R"),
        ZBLLAlgorithm(id: "zbll-as-6-12", family: .antiSune, setName: "AS6", caseNumber: 12, algorithm: "(U') R U R' U R' U' R2 U' R D' R U R' D R U R"),
        ZBLLAlgorithm(id: "zbll-pll-01", family: .pll, setName: "H-Perm", caseNumber: 1, algorithm: "M2 U M2 U2 M2 U M2"),
        ZBLLAlgorithm(id: "zbll-pll-02", family: .pll, setName: "Ua-Perm", caseNumber: 2, algorithm: "R U R' U R' U' R2 U' R' U R' U R"),
        ZBLLAlgorithm(id: "zbll-pll-03", family: .pll, setName: "Ub-Perm", caseNumber: 3, algorithm: "R' U R' U' R' U' R' U R U R2"),
        ZBLLAlgorithm(id: "zbll-pll-04", family: .pll, setName: "Z-Perm", caseNumber: 4, algorithm: "M2 U M2 U M' U2 M2 U2 M'"),
        ZBLLAlgorithm(id: "zbll-pll-05", family: .pll, setName: "Aa-Perm", caseNumber: 5, algorithm: "x' R2 D2 R' U' R D2 R' U R' x"),
        ZBLLAlgorithm(id: "zbll-pll-06", family: .pll, setName: "Ab-Perm", caseNumber: 6, algorithm: "x' R U' R D2 R' U R D2 R2 x"),
        ZBLLAlgorithm(id: "zbll-pll-07", family: .pll, setName: "E-Perm", caseNumber: 7, algorithm: "R' D' R U' R' D R U R' D' R U2 R' D R U' R' D' R U R' D R"),
        ZBLLAlgorithm(id: "zbll-pll-08", family: .pll, setName: "F-Perm", caseNumber: 8, algorithm: "y L R2 U R U R2 U' R' U' R2 U' R U2 L' U R'"),
        ZBLLAlgorithm(id: "zbll-pll-09", family: .pll, setName: "Ga-Perm", caseNumber: 9, algorithm: "R U2 R' U' F' R U R2 U' R' F R U R2 U2 R'"),
        ZBLLAlgorithm(id: "zbll-pll-10", family: .pll, setName: "Gb-Perm", caseNumber: 10, algorithm: "R' U' R U D' R2 U R' U R U' R U' R2 D"),
        ZBLLAlgorithm(id: "zbll-pll-11", family: .pll, setName: "Gc-Perm", caseNumber: 11, algorithm: "L' U' L U L U' F' L' U' L' U L F U' L U2 L'"),
        ZBLLAlgorithm(id: "zbll-pll-12", family: .pll, setName: "Gd-Perm", caseNumber: 12, algorithm: "R U2 R' U B' R' U' R U R B U R' U' R' U R"),
        ZBLLAlgorithm(id: "zbll-pll-13", family: .pll, setName: "Ja-Perm", caseNumber: 13, algorithm: "U R U R' U' R' F R2 U' R' U2 R U R' F' R U R' U' R' F R F'"),
        ZBLLAlgorithm(id: "zbll-pll-14", family: .pll, setName: "Jb-Perm", caseNumber: 14, algorithm: "R U R' F' R U R' U' R' F R2 U' R' U'"),
        ZBLLAlgorithm(id: "zbll-pll-15", family: .pll, setName: "Na-Perm", caseNumber: 15, algorithm: "R U R' U R U R' F' R U R' U' R' F R2 U' R' U2 R U' R'"),
        ZBLLAlgorithm(id: "zbll-pll-16", family: .pll, setName: "Nb-Perm", caseNumber: 16, algorithm: "B R' U' R U R B' R2 B' U R U R' U' B R"),
        ZBLLAlgorithm(id: "zbll-pll-17", family: .pll, setName: "Ra-Perm", caseNumber: 17, algorithm: "R U2 R' U2 R B' R' U' R U R B R2 U"),
        ZBLLAlgorithm(id: "zbll-pll-18", family: .pll, setName: "Rb-Perm", caseNumber: 18, algorithm: "R' U2 R U2 R' F R U R' U' R' F' R2"),
        ZBLLAlgorithm(id: "zbll-pll-19", family: .pll, setName: "T-Perm", caseNumber: 19, algorithm: "R U R' U' R' F R2 U' R' U' R U R' F'"),
        ZBLLAlgorithm(id: "zbll-pll-20", family: .pll, setName: "V-Perm", caseNumber: 20, algorithm: "R' U R' U' B' R' B2 U' B' U B' R B R"),
        ZBLLAlgorithm(id: "zbll-pll-21", family: .pll, setName: "Y-Perm", caseNumber: 21, algorithm: "R' U' R U' L R U2 R' U' R U2 L' U R2 U R"),
    ]

    static func algorithms(in family: ZBLLFamily) -> [ZBLLAlgorithm] {
        all.filter { $0.id.contains(family.id) || $0.family.id == family.id }
    }

    static func search(_ needle: String, family: ZBLLFamily? = nil) -> [ZBLLAlgorithm] {
        let query = needle.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return all.filter { algorithm in
            if let family, algorithm.family.id != family.id { return false }
            guard !query.isEmpty else { return true }
            return algorithm.id.lowercased().contains(query)
                || algorithm.title.lowercased().contains(query)
                || algorithm.setName.lowercased().contains(query)
                || algorithm.algorithm.lowercased().contains(query)
        }
    }
}

struct ZBExplanationChunk: Identifiable, Hashable, Sendable {
    let id: String
    let notation: String
    let name: String
    let purpose: String
}

struct ZBExplanation: Hashable, Sendable {
    let auf: String?
    let chunks: [ZBExplanationChunk]
    let familyNote: String
    let handPlan: String
    let trap: String
    let summary: String
}

enum ZBExplanationEngine {
    private struct Pattern {
        let notation: [String]
        let name: String
        let purpose: String
    }

    private static let patterns: [Pattern] = [
        Pattern(notation: ["R", "U", "R'", "U'", "R'", "F", "R2", "U'", "R'", "U'", "R", "U", "R'", "F'"], name: "T-Perm core", purpose: "A full PLL-style edge cycle embedded at the end of a ZBLL case. Keep the right thumb ready for F'."),
        Pattern(notation: ["F", "R", "U", "R'", "U'", "F'"], name: "F sexy F'", purpose: "Sets up headlights, runs a sexy trigger, then restores the front face with a thumb-lift F'."),
        Pattern(notation: ["R", "U", "R'", "U", "R", "U2", "R'"], name: "Sune engine", purpose: "Orients the corners with the familiar Sune rhythm; the U2 is a double flick, not two separate moves."),
        Pattern(notation: ["R", "U2", "R'", "U'", "R", "U'", "R'"], name: "Antisune engine", purpose: "The mirror corner engine. Left index owns the U' turns while the right wrist closes each slot."),
        Pattern(notation: ["R'", "F", "R", "F'"], name: "Sledgehammer", purpose: "Opens with R', uses the right thumb on F and F', and closes without a cube rotation."),
        Pattern(notation: ["F", "R'", "F'", "R"], name: "Hedgeslammer", purpose: "Front setup and thumb recovery wrapped around a right trigger. Keep the cube square."),
        Pattern(notation: ["R", "U", "R'", "U'"], name: "Sexy trigger", purpose: "Opens the FR slot, shifts U, then closes the slot back in home grip."),
        Pattern(notation: ["R'", "U'", "R", "U"], name: "Reverse sexy", purpose: "Opens from the other side with left-index U' and right-index U."),
        Pattern(notation: ["R", "U", "R'"], name: "Open and close", purpose: "A three-move pair insert: open the slot, align U, close the slot."),
        Pattern(notation: ["R'", "U'", "R"], name: "Reverse pair", purpose: "Closes first, aligns U' with the left index, then reopens the slot."),
        Pattern(notation: ["M2", "U", "M2", "U2", "M2", "U", "M2"], name: "H slice engine", purpose: "Ring-middle double flicks on M2 with U2 double flicks between them."),
        Pattern(notation: ["R2", "U2"], name: "Double swap", purpose: "R2 and U2 swap opposite pieces at once. Both should finish in home grip.")
    ]

    static func explain(_ algorithm: ZBLLAlgorithm) -> ZBExplanation {
        explain(
            algorithm.algorithm,
            familyNote: algorithm.family.recognition,
            focus: algorithm.family.focus
        )
    }

    static func explain(_ notation: String, familyNote: String, focus: String) -> ZBExplanation {
        let aufAndBody = extractAUF(notation)
        let auf = aufAndBody.0
        let body = aufAndBody.1
        let moves = AlgorithmParser.parse(body)
        let notations = moves.map(\.notation)
        var chunks: [ZBExplanationChunk] = []
        var index = 0

        while index < notations.count {
            if let pattern = patterns.first(where: { matches(notations, at: index, pattern: $0) }) {
                chunks.append(ZBExplanationChunk(
                    id: "chunk-\(index)",
                    notation: pattern.notation.joined(separator: " "),
                    name: pattern.name,
                    purpose: pattern.purpose
                ))
                index += pattern.notation.count
                continue
            }

            let move = moves[index]
            var end = index + 1
            while end < moves.count, end - index < 3, moves[end].base == move.base {
                end += 1
            }
            let group = Array(moves[index..<end])
            let detail = describe(group)
            chunks.append(ZBExplanationChunk(
                id: "chunk-\(index)",
                notation: group.map(\.notation).joined(separator: " "),
                name: detail.0,
                purpose: detail.1
            ))
            index = end
        }

        return ZBExplanation(
            auf: auf,
            chunks: chunks,
            familyNote: algorithm.family.recognition,
            handPlan: handPlan(for: moves),
            trap: trap(for: moves, auf: auf),
            summary: "\(algorithm.family.focus) Read the case before the first U; execute the chunks without stopping."
        )
    }

    private static func extractAUF(_ algorithm: String) -> (String?, String) {
        guard algorithm.hasPrefix("("), let close = algorithm.firstIndex(of: ")") else {
            return (nil, algorithm)
        }
        let afterOpen = algorithm.index(after: algorithm.startIndex)
        let prefix = String(algorithm[afterOpen..<close]).trimmingCharacters(in: .whitespaces)
        let afterClose = algorithm.index(after: close)
        let body = String(algorithm[afterClose...]).trimmingCharacters(in: .whitespaces)
        return (prefix.isEmpty ? nil : prefix, body)
    }

    private static func matches(_ notations: [String], at index: Int, pattern: Pattern) -> Bool {
        guard index + pattern.notation.count <= notations.count else { return false }
        for offset in 0..<pattern.notation.count where notations[index + offset] != pattern.notation[offset] {
            return false
        }
        return true
    }

    private static func describe(_ group: [CubeMove]) -> (String, String) {
        guard let move = group.first else { return ("Pause", "Reset your grip before the next trigger.") }
        let isDouble = group.count > 1 || move.modifier == .double
        switch move.base {
        case .R, .r:
            return (isDouble ? "Right double trigger" : "Right trigger", "Rolls the right layer to open or close the slot. Keep the thumb on F and finish back in home grip.")
        case .L, .l:
            return (isDouble ? "Left double trigger" : "Left trigger", "Mirrors the right trigger. Avoid a y rotation; let the left wrist do the work.")
        case .U, .u:
            return (isDouble ? "U2 double flick" : "Top alignment", "Turns only the top layer to bring the next piece under the slot. Right index for U, left index for U'.")
        case .D, .d:
            return ("Bottom keyhole", "Uses D to expose a slot or keyhole. Restore the bottom layer before you judge the last-layer result.")
        case .F, .f:
            return ("Front setup", "F moves set up the headlights or flip orientation. The right thumb lifts F' while the index pushes F.")
        case .B, .b:
            return ("Back setup", "B moves work the back slot without a rotation. Keep the front anchor with your left hand.")
        case .M:
            return ("M slice engine", "Ring and middle fingers pull the middle slice. Thumbs stay on the front corners.")
        case .E:
            return ("E slice engine", "Both ring fingers move the equator slice. Keep the cube flat.")
        case .S:
            return ("S slice engine", "Both middle fingers move the standing slice. Do not replace it with an F turn.")
        case .x, .y, .z:
            return ("Frame rotation", "Changes the front reference for this case. Keep the cube square and reverse it at the end if the alg does.")
        }
    }

    private static func handPlan(for moves: [CubeMove]) -> String {
        var notes: [String] = []
        if moves.contains(where: { $0.base == .x || $0.base == .y || $0.base == .z }) {
            notes.append("Set the frame with both hands; the rotation is part of the alg.")
        }
        if moves.contains(where: { $0.base == .F || $0.base == .B || $0.base == .f || $0.base == .b }) {
            notes.append("Use thumb and index for F/B setups, then recover home grip.")
        }
        if moves.contains(where: { $0.base == .M || $0.base == .E || $0.base == .S }) {
            notes.append("Ring and middle fingers own slice moves; do not use your index.")
        }
        if notes.isEmpty {
            notes.append("Right wrist owns R triggers, right index flicks U, left index flicks U'.")
        }
        return notes.joined(separator: " ")
    }

    private static func trap(for moves: [CubeMove], auf: String?) -> String {
        if let auf {
            return "The \(auf) before the alg is an AUF, not a decoration. If you skip it, every later move lands on the wrong case."
        }
        if moves.contains(where: { $0.base == .x || $0.base == .y || $0.base == .z }) {
            return "Do not lose the front face during the rotation and its inverse. Most wrong results are frame errors, not alg errors."
        }
        if moves.contains(where: { $0.base == .F || $0.base == .B || $0.base == .f || $0.base == .b }) {
            return "F/B setups must be undone by the matching inverse. Regripping before that inverse is the usual speed killer."
        }
        return "Do not rotate y to make the alg feel comfortable. Keep the case aligned and trust the U flick."
    }
}
