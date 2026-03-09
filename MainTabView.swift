import SwiftUI

enum TabItem: Int, CaseIterable {
    case body = 0
    case diseases
    case games
    case settings
    
    var title: String {
        switch self {
        case .body: return "Body"
        case .diseases: return "Diseases"
        case .games: return "Games"
        case .settings: return "Settings"
        }
    }
    
    var icon: String {
        switch self {
        case .body: return "figure.stand"
        case .diseases: return "cross.case.fill"
        case .games: return "gamecontroller.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

struct MainTabView: View {
    @Environment(ThemeManager.self) private var theme
    @Environment(AppSettings.self) private var settings
    @State private var selectedTab: TabItem = .body
    @State private var tabBarAppeared = false
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Content area
            Group {
                switch selectedTab {
                case .body:
                    BodyPageView()
                case .diseases:
                    DiseasesPageView()
                case .games:
                    GamesPageView()
                case .settings:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Custom Tab Bar
            customTabBar
                .offset(y: tabBarAppeared ? 0 : 120)
                .opacity(tabBarAppeared ? 1 : 0)
        }
        .ignoresSafeArea(.keyboard)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3)) {
                tabBarAppeared = true
            }
        }
    }
    
    // MARK: - Custom Tab Bar
    private var customTabBar: some View {
        HStack(spacing: 0) {
            ForEach(TabItem.allCases, id: \.rawValue) { tab in
                tabButton(tab)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: 8)
        )
        .padding(.horizontal, 24)
        .padding(.bottom, 8)
    }
    
    private func tabButton(_ tab: TabItem) -> some View {
        let isSelected = selectedTab == tab
        let l10n = L10n(language: settings.language)
        let label: String = {
            switch tab {
            case .body: return l10n.bodyTab
            case .diseases: return l10n.diseasesTab
            case .games: return l10n.gamesTab
            case .settings: return l10n.settingsTab
            }
        }()
        
        return Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: tab.icon)
                    .font(.system(size: isSelected ? 24 : 20, weight: .semibold))
                    .foregroundColor(isSelected ? theme.accentOrange : theme.secondaryText)
                    .scaleEffect(isSelected ? 1.15 : 1.0)
                
                Text(label)
                    .font(AppFont.rounded(11, weight: isSelected ? .bold : .medium))
                    .foregroundColor(isSelected ? theme.accentOrange : theme.secondaryText)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(isSelected ? theme.accentOrange.opacity(0.12) : .clear)
            )
        }
        .sensoryFeedback(.selection, trigger: selectedTab)
    }
}
