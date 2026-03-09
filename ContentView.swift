import SwiftUI

enum AppScreen {
    case splash
    case presentation
    case main
}

struct ContentView: View {
    @State private var currentScreen: AppScreen = .splash
    @Environment(ThemeManager.self) private var theme
    
    var body: some View {
        ZStack {
            switch currentScreen {
            case .splash:
                SplashScreenView {
                    withAnimation(.easeInOut(duration: 0.6)) {
                        currentScreen = .main
                    }
                }
                .transition(.opacity)
                
            case .main:
                MainTabView()
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .opacity
                    ))
            case .presentation:
                EmptyView() // Kept in case simply for structure if needed, but not actively used.
            }
        }
        .animation(.easeInOut(duration: 0.5), value: currentScreen)
    }
}

extension AppScreen: Equatable {}
