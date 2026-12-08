import SwiftUI
struct HomeView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Who's learning today?") { ForEach(Student.all) { student in NavigationLink { StudentView(student: student) } label: { VStack(alignment: .leading) { Text(student.name).font(.title2.bold()); Text("Year \(student.year)").foregroundStyle(.secondary) }.padding(.vertical, 8) } } }
                Section { NavigationLink("Parent dashboard") { ParentView() } }
            }.navigationTitle("Learning Bridge")
        }
    }
}
struct StudentView: View {
    let student: Student
    @EnvironmentObject var store: LearningStore
    @State private var day = 1
    var body: some View {
        List {
            Section("Assessment") { NavigationLink("Initial knowledge check") { AssessmentView(student: student, questions: store.questions.filter { $0.year == student.year }, assessment: true) } }
            Section("Practice") { ForEach(Student.subjects, id: \.self) { subject in NavigationLink(subject) { LessonView(student: student, subject: subject) } } }
            Section("Daily learning plan") {
                Stepper("Day \(day) of 20", value: $day, in: 1...20)
                let activities = DailyPlan.activities(student: student, day: day)
                let done = store.completed[store.key(student, day: day)] ?? []
                Text("\(activities.filter { done.contains($0.id) }.reduce(0) { $0 + $1.minutes }) / 120 planned minutes completed")
                ForEach(activities) { a in VStack(alignment: .leading) { if Student.subjects.contains(a.title) { NavigationLink("Open " + a.title) { LessonView(student: student, subject: a.title) } }; Button { store.toggle(a, student: student, day: day) } label: { HStack { Image(systemName: done.contains(a.id) ? "checkmark.circle.fill" : "circle"); VStack(alignment: .leading) { Text(a.title + " · " + String(a.minutes) + " min").font(.headline); Text(a.instruction).font(.subheadline).foregroundStyle(.secondary) } } }.buttonStyle(.plain) } }
            }
        }.navigationTitle(student.name)
    }
}

struct LessonView: View {
    let student: Student; let subject: String
    @EnvironmentObject var store: LearningStore
    @State private var numerator = 1
    @State private var denominator = 4
    var body: some View {
        List {
            Section("Interactive studio") { NavigationLink("Open studio") { LabView(student: student, subject: subject) } }
            Section("Learn") {
                ForEach(Array(store.questions.filter { $0.year == student.year && $0.subject == subject }.reduce(into: [Question]()) { result, q in if !result.contains(where: { $0.skill == q.skill }) { result.append(q) } }), id: \.id) { q in
                    VStack(alignment: .leading) { Text(q.skill).font(.headline); Text(q.explanation) }
                }
            }
            if subject == "Mathematics" {
                Section("Explore fractions") {
                    HStack { ForEach(0..<denominator, id: \.self) { i in Rectangle().fill(i < numerator ? Color.blue : Color.gray.opacity(0.2)).frame(height: 44) } }
                    Stepper("Numerator: \(numerator)", value: $numerator, in: 0...denominator)
                    Stepper("Denominator: \(denominator)", value: $denominator, in: 2...12).onChange(of: denominator) { _, value in numerator = min(numerator,value) }
                    Text("\(numerator) / \(denominator)")
                }
            }
            Section("Practise & challenge") { NavigationLink("Start practice") { AssessmentView(student: student, questions: Array(store.practice(student, subject: subject).prefix(12)), assessment: false) }; NavigationLink("Knowledge check") { AssessmentView(student: student, questions: Array(store.practice(student, subject: subject).prefix(8)), assessment: true) } }
        }.navigationTitle(subject)
    }
}
import SwiftUI
import AVFoundation
import PencilKit
import MapKit

struct LabView: View {
    let student: Student; let subject: String
    @State private var n = 3.0
    @State private var d = 8.0
    @State private var angle = 60.0
    @State private var position = 0.0
    @State private var mode = 0
    @State private var typed = ""
    @State private var feedback = ""
    @State private var order: [String] = []
    @State private var speaker = AVSpeechSynthesizer()
    @State private var drawing = PKCanvasView()
    @State private var camera: MapCameraPosition = .region(MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 53.4, longitude: -8), span: MKCoordinateSpan(latitudeDelta: 5, longitudeDelta: 6)))
    var words: [String] { student.year == 1 ? ["ship", "rain", "light", "green", "chair"] : student.year == 6 ? ["environment", "necessary", "rhythm", "conscience", "temperature"] : ["The evidence supports the conclusion.", "Although the weather changed, we continued.", "The narrator challenges our assumptions."] }
    var sentence: [String] { student.year == 1 ? ["The", "cat", "is", "asleep."] : student.year == 6 ? ["Although", "it", "rained,", "we", "explored."] : ["The", "author", "uses", "contrast", "to", "create", "tension."] }
    var events: [String] { ["1845 — Great Famine begins", "1916 — Easter Rising", "1922 — Irish Free State", "1949 — Republic of Ireland Act takes effect", "1973 — Ireland joins the EEC"] }
    var body: some View {
        ScrollView { VStack(alignment: .leading, spacing: 18) {
            switch subject {
            case "Mathematics":
                Picker("Laboratory", selection: $mode) { Text("Fractions").tag(0); Text("Geometry").tag(1); Text("Number line").tag(2) }.pickerStyle(.segmented)
                if mode == 0 {
                    Text("Build a fraction").font(.title2.bold())
                    HStack(spacing: 2) { ForEach(0..<Int(d), id: \.self) { i in Rectangle().fill(i < Int(n) ? Color.blue : Color.gray.opacity(0.2)).frame(height: 65) } }
                    Stepper("Numerator: \(Int(n))", value: $n, in: 0...d, step: 1)
                    Stepper("Denominator: \(Int(d))", value: $d, in: 2...12, step: 1).onChange(of: d) { _, v in n = min(n,v) }
                    Text("\(Int(n))/\(Int(d)) = \(n/d, specifier: "%.3f") = \(100*n/d, specifier: "%.1f")%")
                    Text("Challenge: build one half in three different ways. Explain what stays the same.")
                } else if mode == 1 {
                    Text("Explore angles").font(.title2.bold())
                    Canvas { context, size in let o = CGPoint(x: size.width/2, y: size.height-25); let r = min(size.width/2-10,size.height-40); var p = Path(); p.move(to: CGPoint(x:o.x+r,y:o.y)); p.addLine(to:o); p.addLine(to:CGPoint(x:o.x+r*cos(angle * .pi/180),y:o.y-r*sin(angle * .pi/180))); context.stroke(p,with:.color(.blue),lineWidth:4) }.frame(height: 180)
                    Slider(value:$angle,in:0...180,step:1); Text("\(Int(angle))° — " + (angle == 90 ? "right" : angle == 180 ? "straight" : angle == 0 ? "zero" : angle < 90 ? "acute" : "obtuse"))
                    Text("Challenge: make 45°, 90° and 135°. Find the supplementary angle each time.")
                } else {
                    Text("Number line").font(.title2.bold()); let low = student.year == 1 ? 0.0 : -10.0
                    Slider(value:$position,in:low...20,step:student.year == 1 ? 1 : 0.5)
                    HStack { Text("\(Int(low))"); Spacer(); Text("\(position, specifier: "%.1f")").font(.largeTitle); Spacer(); Text("20") }
                    Text("Move two units right, then three left. Predict your final position before moving.")
                }
            case "English":
                Picker("Activity",selection:$mode) { Text("Dictation").tag(0); Text("Phonics").tag(1); Text("Sentences").tag(2) }.pickerStyle(.segmented).onChange(of:mode) { _,_ in reset() }
                if mode == 2 { Text("Build the sentence"); Text(order.joined(separator:" ")).font(.title2); ForEach(sentence.sorted(),id:\.self) { word in Button(word) { order.append(word) }.disabled(order.contains(word)) }; Button("Check") { feedback = order == sentence ? "Correct!" : "Check the word order." }; Button("Reset") { reset() } }
                else { let word = mode == 1 ? ["ship","chip","thin","rain","light"][Int(n)%5] : words[Int(n)%words.count]; if mode == 1 { Text(word).font(.largeTitle); Text("Listen to the whole word. Identify the grapheme: sh, ch, th, ai or igh. Say the sounds and blend them.") }; Button("Listen") { speak(word) }; TextField("Type what you hear",text:$typed).textFieldStyle(.roundedBorder).autocorrectionDisabled(); Button("Check") { feedback = typed.trimmingCharacters(in:.whitespacesAndNewlines).lowercased() == word.lowercased() ? "Correct!" : "Review: " + word }; Button("Next word") { n += 1; reset() } }
            case "Science":
                Text("Virtual circuit").font(.title2.bold()); Toggle("Switch closed",isOn:Binding(get:{mode == 1},set:{mode = $0 ? 1 : 0})); Image(systemName:mode == 1 ? "lightbulb.fill" : "lightbulb").font(.system(size:80)).foregroundStyle(mode == 1 ? Color.orange : Color.gray); Text(mode == 1 ? "A complete circuit allows current to flow." : "An open circuit interrupts current.")
                Text("Home investigation: paper bridge").font(.headline); Text("With an adult, place a sheet of paper across two books. Add coins one at a time. Fold a second sheet into a concertina and repeat. Keep the span and coin type constant. Record the number of coins supported. Never use mains electricity.")
                TextField("Record your prediction and results",text:$typed,axis:.vertical).textFieldStyle(.roundedBorder)
            case "Geography":
                Text("Explore Ireland").font(.title2.bold()); Map(position:$camera) { Marker("Dublin",coordinate:CLLocationCoordinate2D(latitude:53.35,longitude:-6.26)); Marker("Galway",coordinate:CLLocationCoordinate2D(latitude:53.27,longitude:-9.05)); Marker("Cork",coordinate:CLLocationCoordinate2D(latitude:51.90,longitude:-8.47)); Marker("Limerick",coordinate:CLLocationCoordinate2D(latitude:52.66,longitude:-8.63)) }.frame(height:350); Text("Find the westernmost city. Compare coastal and inland locations. Zoom out to locate Spain and Ireland.")
            case "History":
                Text("Irish history timeline").font(.title2.bold()); Text("Tap events from earliest to latest."); ForEach(events.sorted { $0.reversed().lexicographicallyPrecedes($1.reversed()) },id:\.self) { event in Button(event) { order.append(event) }.disabled(order.contains(event)) }; ForEach(order,id:\.self) { Text($0) }; Button("Check timeline") { feedback = order == events ? "Correct chronology" : "Compare the years and try again." }; Button("Reset") { reset() }
            case "Computing":
                Text("Robot instructions").font(.title2.bold()); Text("Move from 0 to 4 using forward and backward instructions."); HStack { ForEach(0...4,id:\.self) { i in Image(systemName:Int(position) == i ? "person.crop.circle.fill" : "square").font(.title) } }; HStack { Button("Forward") { order.append("forward") }; Button("Backward") { order.append("backward") } }; Text(order.joined(separator:", ")); Button("Run program") { var p = 0; for command in order { p += command == "forward" ? 1 : -1; if !(0...4).contains(p) { feedback = "Out of bounds"; return } }; position = Double(p); feedback = p == 4 ? "Goal reached!" : "Revise your algorithm." }; Button("Reset") { position = 0; reset() }; if student.year == 8 { Text("Python equivalent: for step in range(4): move_forward()\nExplain how a loop reduces repetition. This is a command simulator, not a Python interpreter.") }
            case "Art & Design":
                Text("Design studio").font(.title2.bold()); Text("Draw a bridge, label its supports and revise your design. Use your finger or Apple Pencil."); DrawingPad(canvas:drawing).frame(height:350).border(Color.secondary); Button("Clear drawing") { drawing.drawing = PKDrawing() }; Button("Save drawing") { UserDefaults.standard.set(drawing.drawing.dataRepresentation(),forKey:"drawing-"+student.id); feedback = "Drawing saved" }.onAppear { if let data = UserDefaults.standard.data(forKey:"drawing-"+student.id), let saved = try? PKDrawing(data:data) { drawing.drawing = saved } }
            default:
                let passage = student.year == 1 ? "A fox ran to the pond. It saw a duck. The duck swam away." : student.year == 6 ? "On the west coast of Ireland, moist air from the Atlantic often brings rain. Rivers carry water towards the sea. Communities adapt by planning drainage and protecting habitats." : "A bridge is more than a structure: it connects communities. Yet its design involves trade-offs between cost, environmental impact and safety. Evidence helps engineers justify decisions rather than relying on assumptions."
                Text("Reading library").font(.title2.bold()); Text(passage).font(.title3); Button("Listen to the story") { speak(passage) }; Text(student.year == 1 ? "Where did the fox run?" : "Identify the main idea and support it with evidence from the passage."); TextField("Your response",text:$typed,axis:.vertical).textFieldStyle(.roundedBorder); Button("Review") { feedback = student.year == 1 ? (typed.lowercased().contains("pond") ? "Correct" : "Read the first sentence again.") : "Discuss your evidence with an adult; open responses are not automatically graded." }
            }
            if !feedback.isEmpty { Text(feedback).font(.headline) }
        }.padding().frame(maxWidth:750) }.navigationTitle(subject + " studio")
    }
    func reset() { order = []; typed = ""; feedback = "" }
    func speak(_ text:String) { speaker.stopSpeaking(at:.immediate); let u = AVSpeechUtterance(string:text); u.voice = AVSpeechSynthesisVoice(language:"en-GB"); speaker.speak(u) }
}
struct DrawingPad: UIViewRepresentable {
    let canvas: PKCanvasView
    func makeUIView(context:Context) -> PKCanvasView { canvas.drawingPolicy = .anyInput; canvas.tool = PKInkingTool(.pen,color:.label,width:5); canvas.backgroundColor = .systemBackground; return canvas }
    func updateUIView(_ uiView:PKCanvasView,context:Context) {}
}
