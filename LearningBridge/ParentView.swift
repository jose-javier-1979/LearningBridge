import SwiftUI
struct ParentView: View {
    @EnvironmentObject var store: LearningStore
    var body: some View {
        List { ForEach(Student.all) { student in Section(student.name) {
            let all = store.results(student); let baseline = store.results(student, assessment: true)
            Text("Assessment responses: \(baseline.count)")
            Text("Practice responses: \(all.count - baseline.count)")
            ForEach(Student.subjects, id: \.self) { subject in
                let a = all.filter { $0.subject == subject }; let correct = a.filter { $0.correct }.count
                VStack(alignment: .leading) { Text(subject); if a.isEmpty { Text("Not assessed yet").foregroundStyle(.secondary) } else { ProgressView(value: Double(correct), total: Double(a.count)); Text("\(correct)/\(a.count) correct responses") } }
            }
            ShareLink(item: report(student, all: all)) { Label("Share progress report", systemImage: "square.and.arrow.up") }
        } } }.navigationTitle("Parent dashboard")
    }
    func report(_ student: Student, all: [Attempt]) -> String { "Learning Bridge — " + student.name + " — Year " + String(student.year) + "\n" + all.map { $0.subject + " | " + $0.skill + " | " + ($0.correct ? "Correct" : "Review") + " | " + ($0.assessment ? "Assessment" : "Practice") }.joined(separator: "\n") }
}
