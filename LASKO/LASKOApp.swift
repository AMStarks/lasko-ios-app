import SwiftUI
import UIKit

@main
struct LASKOApp: App {
    @StateObject private var laskoService = LASKOService()
    @StateObject private var authUIState = AuthUIState()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(laskoService)
                .environmentObject(authUIState)
                // Temporarily disabled deep link + foreground listeners while resolving build
        }
    }
} 

enum AuthUIStep {
    case idle
    case waiting
    case approved
}

final class AuthUIState: ObservableObject {
    @Published var step: AuthUIStep = .idle
}