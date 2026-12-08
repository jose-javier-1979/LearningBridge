import SwiftUI
@MainActor final class LearningStore: ObservableObject {
    @Published private(set) var attempts: [Attempt] = []
    @Published private(set) var completed: [String: [String]] = [:]
    let questions: [Question]
    init() {
        if let url = Bundle.main.url(forResource: "Questions", withExtension: "json"), let data = try? Data(contentsOf: url), let decoded = try? JSONDecoder().decode([Question].self, from: data) { questions = decoded } else { questions = [] }
        if let data = UserDefaults.standard.data(forKey: "attempts"), let saved = try? JSONDecoder().decode([Attempt].self, from: data) { attempts = saved }
        completed = UserDefaults.standard.dictionary(forKey: "completed") as? [String: [String]] ?? [:]
    }
    func record(_ q: Question, student: Student, choice: Int, assessment: Bool, seconds: Double? = nil) {
        attempts.append(Attempt(student: student.id, skill: q.skill, subject: q.subject, question: q.id, correct: choice == q.answer, assessment: assessment, date: Date(), seconds: seconds))
        if let data = try? JSONEncoder().encode(attempts) { UserDefaults.standard.set(data, forKey: "attempts") }
    }
    func results(_ student: Student, assessment: Bool? = nil) -> [Attempt] { attempts.filter { $0.student == student.id && (assessment == nil || $0.assessment == assessment) } }
    func key(_ student: Student, day: Int) -> String { student.id + "-" + String(day) }
    func toggle(_ activity: Activity, student: Student, day: Int) {
        let k = key(student, day: day); var list = completed[k] ?? []
        if list.contains(activity.id) { list.removeAll { $0 == activity.id } } else { list.append(activity.id) }
        completed[k] = list; UserDefaults.standard.set(completed, forKey: "completed")
    }
    func practice(_ student: Student, subject: String) -> [Question] {
        let pool = questions.filter { $0.year == student.year && $0.subject == subject }
        let history = results(student)
        func priority(_ q: Question) -> Int { let a = history.filter { $0.skill == q.skill }; return a.isEmpty ? 2 : (a.last?.correct == false ? 3 : 1) }
        return pool.shuffled().sorted { priority($0) > priority($1) }
    }
}
