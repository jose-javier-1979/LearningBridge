import SwiftUI
import AVFoundation
struct AssessmentView: View {
    let student: Student; let assessment: Bool
    @State private var questions: [Question]
    init(student: Student, questions: [Question], assessment: Bool) {
        self.student = student; self.assessment = assessment
        _questions = State(initialValue: (assessment ? questions.shuffled() : questions).map { q in
            let order = Array(q.options.indices).shuffled()
            return Question(id: q.id, year: q.year, subject: q.subject, skill: q.skill, prompt: q.prompt, options: order.map { q.options[$0] }, answer: order.firstIndex(of: q.answer)!, explanation: q.explanation)
        })
    }
    @EnvironmentObject var store: LearningStore
    @State private var index = 0
    @State private var selected: Int? = nil
    @State private var score = 0
    @State private var started = Date()
    @State private var typed = ""
    @State private var speaker = AVSpeechSynthesizer()
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if questions.isEmpty { Text("No questions available.") }
                else if index >= questions.count { Text("Session complete").font(.largeTitle.bold()); Text("\(score) of \(questions.count) correct").font(.title); Text("Review your progress in the parent dashboard.") }
                else {
                    let q = questions[index]
                    ProgressView(value: Double(index), total: Double(questions.count))
                    Text("Question \(index + 1) of \(questions.count) · \(q.subject)").font(.caption)
                    Text(q.prompt).font(student.year == 1 ? .largeTitle : .title2).bold()
                    Button { let u = AVSpeechUtterance(string: q.prompt); u.voice = AVSpeechSynthesisVoice(language: "en-GB"); speaker.speak(u) } label: { Label("Read question aloud", systemImage: "speaker.wave.2") }
                    if !assessment && q.subject == "Mathematics" && Double(q.options[q.answer]) != nil {
                        TextField("Enter your answer", text: $typed).keyboardType(.numbersAndPunctuation).textFieldStyle(.roundedBorder).disabled(selected != nil)
                        Button("Check answer") {
                            let correct = Double(typed.trimmingCharacters(in: .whitespaces)) == Double(q.options[q.answer])
                            let choice = correct ? q.answer : -1
                            selected = choice; if correct { score += 1 }
                            store.record(q, student: student, choice: choice, assessment: false, seconds: Date().timeIntervalSince(started))
                        }.disabled(selected != nil || typed.isEmpty)
                    } else { ForEach(q.options.indices, id: \.self) { i in Button { selected = i; if i == q.answer { score += 1 }; store.record(q, student: student, choice: i, assessment: assessment, seconds: Date().timeIntervalSince(started)) } label: { Text(q.options[i]).font(.title3).frame(maxWidth: .infinity, alignment: .leading).padding().background(Color.accentColor.opacity(0.10)).clipShape(RoundedRectangle(cornerRadius: 12)) }.disabled(selected != nil) } }
                    if let selected { if !assessment { Text(selected == q.answer ? "Correct!" : "Let's review").font(.headline); Text(q.explanation) }; Button("Next") { index += 1; self.selected = nil; started = Date(); typed = "" }.buttonStyle(.borderedProminent) }
                }
            }.padding().frame(maxWidth: 700)
        }.navigationTitle(assessment ? "Assessment" : "Practice")
    }
}
