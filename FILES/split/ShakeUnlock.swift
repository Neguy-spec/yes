import Foundation

enum LessonProgress {
    static func decodeIDs(_ raw: String) -> Set<String> {
        Set(raw.split(separator: ",").map(String.init).filter { !$0.isEmpty })
    }

    static func encodeIDs(_ ids: Set<String>) -> String {
        ids.sorted().joined(separator: ",")
    }

    static func decodeReps(_ raw: String) -> [String: Int] {
        guard let data = raw.data(using: .utf8),
              let dict = try? JSONDecoder().decode([String: Int].self, from: data) else {
            return [:]
        }
        return dict
    }

    static func encodeReps(_ reps: [String: Int]) -> String {
        guard let data = try? JSONEncoder().encode(reps),
              let text = String(data: data, encoding: .utf8) else {
            return "{}"
        }
        return text
    }
}


