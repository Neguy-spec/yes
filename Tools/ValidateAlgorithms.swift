import Foundation

@main
struct ValidateAlgorithms {
    static func main() {
        let lessons = CubeCurriculum.allLessons
        var failures: [String] = []

        let ids = lessons.map(\.id)
        if Set(ids).count != ids.count {
            failures.append("duplicate lesson ids")
        }

        let expectedF2L = Set(1...41).map { String(format: "f2l-%02d", $0) }
        let f2l = expectedF2L.filter { ids.contains($0) }.count
        let oll = ids.filter { $0.hasPrefix("oll-") }.count
        let pll = ids.filter { $0.hasPrefix("pll-") }.count
        let twoLookOLL = ids.filter { $0.hasPrefix("tl-oll-") }.count
        let twoLookPLL = ids.filter { $0.hasPrefix("tl-pll-") }.count
        let zbFlow = ids.filter { $0.hasPrefix("zb-") }.count
        let zbls = ids.filter { $0.hasPrefix("zbls-") }.count
        let zbll = ids.filter { $0.hasPrefix("zbll-") }.count

        if f2l != 41 { failures.append("F2L count \(f2l), expected 41") }
        if oll != 57 { failures.append("OLL count \(oll), expected 57") }
        if pll != 21 { failures.append("PLL count \(pll), expected 21") }
        if twoLookOLL != 7 { failures.append("2-Look OLL count \(twoLookOLL), expected 7") }
        if twoLookPLL != 6 { failures.append("2-Look PLL count \(twoLookPLL), expected 6") }
        if zbFlow != 6 { failures.append("ZB Flow count \(zbFlow), expected 6") }
        if zbls != 6 { failures.append("ZBLS count \(zbls), expected 6") }
        if zbll != 12 { failures.append("ZBLL count \(zbll), expected 12") }

        let missingF2L = expectedF2L.filter { !ids.contains($0) }.sorted()
        if !missingF2L.isEmpty {
            failures.append("missing F2L cases: \(missingF2L.joined(separator: ", "))")
        }

        let illegalSuffix = try! NSRegularExpression(pattern: "[URFDLBmMESxyzw]3", options: [])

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

        let zbAlgorithms = ZBLLDatabase.all
        if zbAlgorithms.count != 493 {
            failures.append("ZBLL database count \(zbAlgorithms.count), expected 493")
        }
        let zbIDs = zbAlgorithms.map(\.id)
        if Set(zbIDs).count != zbIDs.count {
            failures.append("duplicate ZBLL ids")
        }
        for family in ZBLLDatabase.families {
            let count = zbAlgorithms.filter { $0.family.id == family.id }.count
            if count != family.caseCount {
                failures.append("\(family.title) ZBLL count \(count), expected \(family.caseCount)")
            }
        }
        for algorithm in zbAlgorithms {
            let moves = AlgorithmParser.parse(algorithm.algorithm)
            if moves.isEmpty {
                failures.append("\(algorithm.id): no moves parsed")
            }
            let range = NSRange(algorithm.algorithm.startIndex..., in: algorithm.algorithm)
            if illegalSuffix.firstMatch(in: algorithm.algorithm, options: [], range: range) != nil {
                failures.append("\(algorithm.id): illegal face-3 notation")
            }
            if ZBExplanationEngine.explain(algorithm).chunks.isEmpty {
                failures.append("\(algorithm.id): no explanation chunks")
            }
        }

        let pllLessons = CubeCurriculum.fullPLLLessons
        let pllAlgorithms = zbAlgorithms.filter { $0.family.id == "pll" }
        if pllAlgorithms.count != pllLessons.count {
            failures.append("ZBLL PLL/O count \(pllAlgorithms.count), expected \(pllLessons.count)")
        } else {
            for (index, algorithm) in pllAlgorithms.enumerated() {
                let parsed = AlgorithmParser.parse(algorithm.algorithm).map(\.notation)
                let expected = AlgorithmParser.parse(pllLessons[index].algorithm).map(\.notation)
                if parsed != expected {
                    failures.append("\(algorithm.id): PLL/O algorithm differs from \(pllLessons[index].id)")
                }
            }
        }

        let walkthroughs = ZBWalkthroughStore.all
        let zbLessonIDs = Set(lessons.filter { lesson in
            lesson.id.hasPrefix("zb-") || lesson.id.hasPrefix("zbls-") || lesson.id.hasPrefix("zbll-")
        }.map(\.id))
        let walkthroughIDs = Set(walkthroughs.map(\.id))
        if walkthroughs.count != 24 {
            failures.append("ZB walkthrough count \(walkthroughs.count), expected 24")
        }
        if zbLessonIDs != walkthroughIDs {
            let missing = zbLessonIDs.subtracting(walkthroughIDs).sorted()
            let extra = walkthroughIDs.subtracting(zbLessonIDs).sorted()
            if !missing.isEmpty { failures.append("missing ZB walkthroughs: \(missing.joined(separator: ", "))") }
            if !extra.isEmpty { failures.append("extra ZB walkthroughs: \(extra.joined(separator: ", "))") }
        }
        for walkthrough in walkthroughs {
            if walkthrough.chunks.isEmpty {
                failures.append("\(walkthrough.id): no walkthrough chunks")
            }
            if walkthrough.goal.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                failures.append("\(walkthrough.id): empty walkthrough goal")
            }
        }

        let zblsCases = ZBLSCaseStore.all
        if zblsCases.count != 302 {
            failures.append("ZBLS full case count \(zblsCases.count), expected 302")
        }
        if ZBLSCaseStore.sets.count != 41 {
            failures.append("ZBLS set count \(ZBLSCaseStore.sets.count), expected 41")
        }
        if ZBLSCaseStore.uniqueAlgorithmGroupCount != 125 {
            failures.append("ZBLS grouped count \(ZBLSCaseStore.uniqueAlgorithmGroupCount), expected 125")
        }
        let zblsIDs = zblsCases.map(\.id)
        if Set(zblsIDs).count != zblsIDs.count {
            failures.append("duplicate ZBLS case ids")
        }
        for set in ZBLSCaseStore.sets {
            let count = zblsCases.filter { $0.setNumber == set.number }.count
            if count != set.caseCount {
                failures.append("ZBLS \(set.title) count \(count), expected \(set.caseCount)")
            }
        }
        for item in zblsCases {
            if item.moves.isEmpty {
                failures.append("\(item.id): no moves parsed")
            }
            if item.fingerLead.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                failures.append("\(item.id): empty finger lead")
            }
            if ZBExplanationEngine.explain(
                item.algorithm,
                familyNote: item.recognitionCue,
                focus: "ZBLS full case"
            ).chunks.isEmpty {
                failures.append("\(item.id): no explanation chunks")
            }
        }

        let collLessons = CubeCurriculum.collLessons
        let zblsLibraryLessons = CubeCurriculum.zblsLibraryLessons
        let zbllLibraryLessons = CubeCurriculum.zbllLibraryLessons
        if collLessons.count != 40 {
            failures.append("COLL lesson count \(collLessons.count), expected 40")
        }
        if zblsLibraryLessons.count != 302 {
            failures.append("ZBLS library lesson count \(zblsLibraryLessons.count), expected 302")
        }
        if zbllLibraryLessons.count != 493 {
            failures.append("ZBLL library lesson count \(zbllLibraryLessons.count), expected 493")
        }
        if AlgorithmAlternativeStore.totalOptions < 2000 {
            failures.append("algorithm options \(AlgorithmAlternativeStore.totalOptions), expected at least 2000")
        }
        for lesson in lessons {
            let options = AlgorithmAlternativeStore.options(for: lesson)
            if options.isEmpty {
                failures.append("\(lesson.id): no algorithm options")
                continue
            }
            let shortest = options.map(\.moveCountHTM).min() ?? 0
            if options.first?.moveCountHTM != shortest {
                failures.append("\(lesson.id): options are not shortest-first")
            }
            for option in options {
                if AlgorithmParser.parse(option.algorithm).isEmpty {
                    failures.append("\(option.id): no moves parsed")
                }
                if option.fingertrickFocus.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    failures.append("\(option.id): empty fingertrick focus")
                }
            }
        }

        let pgnGame = ChessPgnAnalyzer.parse(ChessPgnAnalyzer.samplePGN())
        if pgnGame.moves.isEmpty { failures.append("PGN sample parsed no moves") }
        if pgnGame.result != "1-0" { failures.append("PGN sample result \(pgnGame.result), expected 1-0") }
        if ChessPgnAnalyzer.insights(for: pgnGame).count != 6 {
            failures.append("PGN sample produced wrong insight count")
        }

        let academyCards = ZBAcademyData.steps + ZBAcademyData.cross
            + ZBAcademyData.f2lAlternatives + ZBAcademyData.zblsMethod
        if ZBAcademyData.steps.count != 12 { failures.append("ZB step count \(ZBAcademyData.steps.count), expected 12") }
        if ZBAcademyData.cross.count != 8 { failures.append("advanced cross count \(ZBAcademyData.cross.count), expected 8") }
        if ZBAcademyData.f2lAlternatives.count != 8 { failures.append("F2L alternative count \(ZBAcademyData.f2lAlternatives.count), expected 8") }
        if ZBAcademyData.zblsMethod.count != 6 { failures.append("ZBLS method count \(ZBAcademyData.zblsMethod.count), expected 6") }
        if Set(academyCards.map(\.id)).count != academyCards.count {
            failures.append("duplicate ZB academy card ids")
        }
        for card in academyCards {
            if card.bullets.isEmpty { failures.append("\(card.id): no coaching bullets") }
            if card.drill.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                failures.append("\(card.id): empty drill")
            }
        }

        if failures.isEmpty {
            print("validated \(lessons.count) lessons · F2L \(f2l) · OLL \(oll) · PLL \(pll) · COLL \(collLessons.count) · ZBLS \(zblsCases.count) · ZBLL \(zbll) · algorithms \(AlgorithmAlternativeStore.totalOptions) · fingertricks complete · PGN ready")
            return
        }

        for failure in failures {
            print("FAIL: \(failure)")
        }
        exit(1)
    }
}
