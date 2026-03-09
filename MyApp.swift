import SwiftUI

@main
struct MyApp: App {
    @State private var themeManager = ThemeManager()
    @State private var appSettings = AppSettings()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(themeManager)
                .environment(appSettings)
                .preferredColorScheme(themeManager.isDarkMode ? .dark : .light)
        }
    }
}
