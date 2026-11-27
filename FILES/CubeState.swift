import Foundation

/// Standard Rubik's cube sticker color.
enum StickerColor: String, CaseIterable, Codable, Hashable, Sendable {
    case white
    case yellow
    case green
    case blue
    case red
    case orange
    case masked
}

/// Visual masking preset to highlight relevant CFOP pieces.
enum CubeMaskMode: String, CaseIterable, Codable, Hashable, Sendable, Identifiable {
    case full = "Full Cube"
    case crossOnly = "Cross Only"
    case f2l = "F2L Focus"
    case oll = "OLL Top"

    var id: String { rawValue }
}

/// Which 3x3 face a sticker belongs to in world or local cubie coordinates.
enum CubieFace: Int, CaseIterable, Hashable, Sendable {
    case up = 0     // +Y
    case down = 1   // -Y
    case front = 2  // +Z
    case back = 3   // -Z
    case right = 4  // +X
    case left = 5   // -X
}

/// Discrete integer 3D grid coordinate in {-1, 0, 1}.
struct GridPoint: Hashable, Sendable {
    var x: Int
    var y: Int
    var z: Int

    /// Rotates a grid point by `quarterTurns` right-handed 90-degree increments around `axis`.
    func rotated(around axis: CubeAxis, quarterTurns: Int) -> GridPoint {
        let steps = ((quarterTurns % 4) + 4) % 4
        var p = self
        for _ in 0..<steps {
            switch axis {
            case .x:
                p = GridPoint(x: p.x, y: -p.z, z: p.y)
            case .y:
                p = GridPoint(x: p.z, y: p.y, z: -p.x)
            case .z:
                p = GridPoint(x: -p.y, y: p.x, z: p.z)
            }
        }
        return p
    }
}

/// Orientation-preserving sticker map for a single cubie.
struct CubieState: Hashable, Sendable {
    let home: GridPoint
    var position: GridPoint
    /// Colors currently facing world (+Y, -Y, +Z, -Z, +X, -X) on this cubie.
    var stickers: [CubieFace: StickerColor]

    mutating func rotateStickers(around axis: CubeAxis, quarterTurns: Int) {
        let steps = ((quarterTurns % 4) + 4) % 4
        for _ in 0..<steps {
            var next = stickers
            switch axis {
            case .x:
                // +Y -> +Z -> -Y -> -Z -> +Y
                next[.front] = stickers[.up]
                next[.down] = stickers[.front]
                next[.back] = stickers[.down]
                next[.up] = stickers[.back]
            case .y:
                // +Z -> +X -> -Z -> -X -> +Z (wait: right-hand rule +Y: +Z rotated +90 deg around +Y goes to +X!)
                next[.right] = stickers[.front]
                next[.back] = stickers[.right]
                next[.left] = stickers[.back]
                next[.front] = stickers[.left]
            case .z:
                // +X -> +Y -> -X -> -Y -> +X
                next[.up] = stickers[.right]
                next[.left] = stickers[.up]
                next[.down] = stickers[.left]
                next[.right] = stickers[.down]
            }
            stickers = next
        }
    }
}

/// Complete mathematical 3x3x3 Rubik's Cube model.
/// Default CFOP orientation: Yellow on Top (+Y), White on Bottom (-Y),
/// Green Front (+Z), Blue Back (-Z), Red Right (+X), Orange Left (-X).
struct CubeState: Equatable, Sendable {
    private(set) var cubies: [CubieState]

    init(yellowOnTop: Bool = true) {
        var list: [CubieState] = []
        let topColor: StickerColor = yellowOnTop ? .yellow : .white
        let bottomColor: StickerColor = yellowOnTop ? .white : .yellow
        let frontColor: StickerColor = .green
        let backColor: StickerColor = .blue
        let rightColor: StickerColor = yellowOnTop ? .red : .orange
        let leftColor: StickerColor = yellowOnTop ? .orange : .red

        for x in -1...1 {
            for y in -1...1 {
                for z in -1...1 {
                    let pt = GridPoint(x: x, y: y, z: z)
                    var stickers: [CubieFace: StickerColor] = [:]
                    if y == 1 { stickers[.up] = topColor }
                    if y == -1 { stickers[.down] = bottomColor }
                    if z == 1 { stickers[.front] = frontColor }
                    if z == -1 { stickers[.back] = backColor }
                    if x == 1 { stickers[.right] = rightColor }
                    if x == -1 { stickers[.left] = leftColor }
                    list.append(CubieState(home: pt, position: pt, stickers: stickers))
                }
            }
        }
        self.cubies = list
    }

    var isSolved: Bool {
        for face in CubieFace.allCases {
            var expected: StickerColor? = nil
            for cubie in cubies {
                guard let color = cubie.stickers[face] else { continue }
                if let exp = expected {
                    if color != exp { return false }
                } else {
                    expected = color
                }
            }
        }
        return true
    }

    mutating func apply(_ move: CubeMove) {
        let axis = move.base.axis
        let quarterTurns = move.base.clockwiseAxisSign * move.modifier.quarterTurns

        for idx in cubies.indices {
            let pos = cubies[idx].position
            let coord: Int
            switch axis {
            case .x: coord = pos.x
            case .y: coord = pos.y
            case .z: coord = pos.z
            }
            if move.base.matchesLayer(coord) {
                cubies[idx].position = pos.rotated(around: axis, quarterTurns: quarterTurns)
                cubies[idx].rotateStickers(around: axis, quarterTurns: quarterTurns)
            }
        }
    }

    mutating func apply(_ moves: [CubeMove]) {
        for move in moves {
            apply(move)
        }
    }

    /// Determines whether a sticker at cubie's home location should be displayed in full color or muted.
    static func displayColor(
        for sticker: StickerColor,
        home: GridPoint,
        localFace: CubieFace,
        mask: CubeMaskMode,
        yellowOnTop: Bool
    ) -> StickerColor {
        let bottomColor: StickerColor = yellowOnTop ? .white : .yellow
        let topColor: StickerColor = yellowOnTop ? .yellow : .white
        switch mask {
        case .full:
            return sticker
        case .crossOnly:
            // Show centers + 4 bottom cross edges
            let isCenter = abs(home.x) + abs(home.y) + abs(home.z) == 1
            let isCrossEdge = home.y == -1 && (abs(home.x) + abs(home.z) == 1)
            return (isCenter || isCrossEdge) ? sticker : .masked
        case .f2l:
            // Show bottom & middle layers (y <= 0) + centers; gray out top-layer pieces (y == 1)
            let isCenter = abs(home.x) + abs(home.y) + abs(home.z) == 1
            if home.y <= 0 || isCenter {
                return sticker
            }
            return .masked
        case .oll:
            // Show F2L (y <= 0) and only top-color stickers on top layer (classic OLL view)
            let isCenter = abs(home.x) + abs(home.y) + abs(home.z) == 1
            if home.y <= 0 || isCenter {
                return sticker
            }
            if sticker == topColor || sticker == bottomColor {
                return sticker == topColor ? topColor : .masked
            }
            return .masked
        }
    }

    /// Generates a random 20-move WCA-style scramble avoiding redundant same-axis repeats.
    static func generateScramble(length: Int = 20) -> [CubeMove] {
        let faces: [CubeMoveBase] = [.R, .L, .U, .D, .F, .B]
        let modifiers: [MoveModifier] = [.single, .prime, .double]
        var moves: [CubeMove] = []
        var lastAxis: CubeAxis? = nil
        var secondLastAxis: CubeAxis? = nil
        var lastBase: CubeMoveBase? = nil

        while moves.count < length {
            guard let base = faces.randomElement() else { continue }
            if base == lastBase { continue }
            // Avoid e.g. R L R redundant axis oscillations
            if base.axis == lastAxis && base.axis == secondLastAxis { continue }
            // Also avoid same face after opposite face if same axis repeated
            if base.axis == lastAxis && moves.last?.base == base { continue }

            let mod = modifiers.randomElement() ?? .single
            moves.append(CubeMove(base: base, modifier: mod))
            secondLastAxis = lastAxis
            lastAxis = base.axis
            lastBase = base
        }
        return moves
    }
}
