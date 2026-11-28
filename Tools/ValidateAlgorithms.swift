import Foundation

struct ValidationFailure: Error {
    let message: String
}

@main
struct ValidateAlgorithms {
    static func main() throws {
        let lessons = CubeCurriculum.allLessons
        var failures: [String] = []

        let ids = lessons.map(\.id)
        if Set(ids).count != ids.count {
            failures.append("duplicate lesson ids")
        }

        let f2l = ids.filter { $0.hasPrefix("f2l-") }.count
        let oll = ids.filter { $0.hasPrefix("oll-") }.count
        let pll = ids.filter { $0.hasPrefix("pll-") }.count
        let twoLookOLL = ids.filter { $0.hasPrefix("tl-oll-") }.count
        let twoLookPLL = ids.filter { $0.hasPrefix("tl-pll-") }.count

        if f2l != 41 { failures.append("F2L count \(f2l), expected 41") }
        if oll != 57 { failures.append("OLL count \(oll), expected 57") }
        if pll != 21 { failures.append("PLL count \(pll), expected 21") }
        if twoLookOLL != 7 { failures.append("2-Look OLL count \(twoLookOLL), expected 7") }
        if twoLookPLL != 6 { failures.append("2-Look PLL count \(twoLookPLL), expected 6") }

        let illegalSuffix = try NSRegularExpression(pattern: "[URFDLBmMESxyzw]3", options: [])

        for lesson in lessons {
            let moves = AlgorithmParser.parse(lesson.algorithm)
            if moves.isEmpty {
                failures.append("\(lesson.id): no moves parsed")
            }
            if moves.count != lesson.moves.count {
                failures.append("\(lesson.id): parsed \(moves.count) moves, stored \(lesson.moves.count)")
            }
            let range = NSRange(lesson.algorithm.startIndex..., in: lesson.algorithm)
            if illegalSuffix.firstMatch(in: lesson.algorithm, options: [], range: range) != nil {
                failures.append("\(lesson.id): illegal face-3 notation")
            }
            if lesson.recognitionCue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                failures.append("\(lesson.id): empty recognitionCue")
            }
            if lesson.keyFingertrickFocus.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                failures.append("\(lesson.id): empty keyFingertrickFocus")
            }
            if lesson.targetTPS.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                failures.append("\(lesson.id): empty targetTPS")
            }
        }

        if failures.isEmpty {
            print("validated \(lessons.count) lessons · F2L \(f2l) · OLL \(oll) · PLL \(pll)")
            return
        }

        for failure in failures {
            print("FAIL: \(failure)")
        }
        throw ValidationFailure(message: "\(failures.count) validation failure(s)")
    }
}
