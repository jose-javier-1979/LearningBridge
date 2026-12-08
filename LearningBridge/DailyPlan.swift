import Foundation
enum DailyPlan {
    static func activities(student: Student, day: Int) -> [Activity] {
        let topics = ["Map your journey", "Compare two cities", "Measure travel distances", "Design a travel budget", "Present your travel guide", "Observe clouds", "Measure rainfall", "Investigate shadows", "Compare habitats", "Present a weather report", "Create a timeline", "Compare historical photographs", "Explore Irish traditions", "Interview a family member", "Create a museum display", "Design a home", "Build a paper bridge", "Test a model", "Improve your design", "Present your final project"]
        let topic = topics[max(0,min(19,day-1))]
        let rotation = ["Geography", "History", "Computing", "Art & Design"]
        let subject = rotation[(day-1)%4]
        let output = student.year == 1 ? "Draw and explain aloud with an adult." : student.year == 6 ? "Record observations and write five sentences." : "Write a reasoned explanation with evidence and evaluate your method."
        return [Activity(id:"math",title:"Mathematics",minutes:30,instruction:"Practise and show your workings on paper."), Activity(id:"english",title:"English",minutes:25,instruction:"Practise vocabulary and write a short text."), Activity(id:"science",title:"Science",minutes:20,instruction:"Study the explanation, answer questions and discuss what you learnt."), Activity(id:"project",title:subject,minutes:20,instruction:topic + ". " + output), Activity(id:"reading",title:"Reading",minutes:15,instruction:"Read a book and explain its main idea."), Activity(id:"break",title:"Movement break",minutes:10,instruction:"Move, stretch and rest away from the screen.")]
    }
}
