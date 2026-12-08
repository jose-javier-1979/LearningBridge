import Foundation
struct Student: Identifiable, Codable, Hashable {
    let id: String; let name: String; let year: Int
    static let all = [Student(id: "carlos", name: "Carlos", year: 1), Student(id: "heri", name: "Heriberto", year: 6), Student(id: "carmen", name: "Carmen", year: 8)]
}
struct Question: Identifiable, Codable {
    let id: String; let year: Int; let subject: String; let skill: String; let prompt: String; let options: [String]; let answer: Int; let explanation: String
}
struct Attempt: Codable, Identifiable {
    var id = UUID(); let student: String; let skill: String; let subject: String; let question: String; let correct: Bool; let assessment: Bool; let date: Date; var seconds: Double? = nil
}
struct Activity: Identifiable { let id: String; let title: String; let minutes: Int; let instruction: String }

extension Student { static let subjects = ["Mathematics", "English", "Science", "Geography", "History", "Computing", "Art & Design", "Reading"] }
