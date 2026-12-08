import SwiftUI
@main struct LearningBridgeApp: App {
    @StateObject private var store = LearningStore()
    var body: some Scene { WindowGroup { HomeView().environmentObject(store) } }
}
