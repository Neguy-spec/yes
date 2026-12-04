import Foundation

struct MemCard: Identifiable, Hashable {
    let id: String
    let title: String
    let cue: String
    let alg: String
    let group: String
}

enum MemCards {
    static let all: [MemCard] = CubeCurriculum.allLessons
        .filter { $0.category != .fingertricks }
        .map { lesson in
            MemCard(
                id: lesson.id,
                title: lesson.title,
                cue: lesson.recognitionCue,
                alg: AlgorithmParser.format(lesson.moves),
                group: lesson.category.shortTitle
            )
        }

    static func options(for card: MemCard, from pool: [MemCard]) -> [String] {
        var choices = [card.alg]
        let others = pool.filter { $0.id != card.id && $0.alg != card.alg }.shuffled()
        for other in others where choices.count < 4 {
            choices.append(other.alg)
        }
        return choices.shuffled()
    }
}


