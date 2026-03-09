import SwiftUI

struct SettingsView: View {
    @Environment(ThemeManager.self) private var theme
    @Environment(AppSettings.self) private var settings
    @State private var showShareExperience = false
    @State private var showAbout = false
    
    var body: some View {
        @Bindable var settingsBindable = settings
        @Bindable var themeBindable = theme
        let l10n = L10n(language: settings.language)
        
        ZStack {
            theme.backgroundColor.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Simplified Header
                HStack {
                    Text(l10n.settingsTab)
                        .font(AppFont.rounded(32, weight: .bold))
                        .foregroundColor(theme.primaryText)
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 12)
                
                ScrollView {
                    VStack(spacing: 16) {
                        // 1. Language Section
                        settingsSection(title: l10n.languageTitle, icon: "globe", iconColor: theme.accentBlue) {
                            HStack(spacing: 16) {
                                ForEach(AppLanguage.allCases, id: \.rawValue) { lang in
                                    languageButton(lang)
                                }
                            }
                        }
                        
                        // 2. Buddy Guide Section - REFINED DOCK
                        buddyGuideRefinedSection(l10n: l10n)
                        
                        // 3. Theme Section - MATCHING REFERENCE IMAGE
                        settingsSection(title: l10n.themeTitle, icon: "paintbrush.fill", iconColor: theme.accentPurple) {
                            HStack(spacing: 16) {
                                // Light Mode Card
                                themeCard(
                                    title: l10n.lightMode,
                                    icon: "sun.max.fill",
                                    isSelected: !theme.isDarkMode,
                                    selectedColor: theme.accentYellow,
                                    action: { theme.isDarkMode = false }
                                )
                                
                                // Dark Mode Card
                                themeCard(
                                    title: l10n.darkMode,
                                    icon: "moon.fill",
                                    isSelected: theme.isDarkMode,
                                    selectedColor: theme.accentPurple,
                                    action: { theme.isDarkMode = true }
                                )
                            }
                        }
                        
                        // 4. Share Experience Section
                        settingsSection(title: "Share Experience", icon: "star.bubble.fill", iconColor: theme.accentPink) {
                            Button {
                                showShareExperience = true
                            } label: {
                                HStack {
                                    Spacer()
                                    Text("Let us know your thoughts!")
                                        .font(AppFont.rounded(15, weight: .semibold))
                                        .foregroundColor(theme.accentPink)
                                    Spacer()
                                }
                                .padding(.vertical, 14)
                                .background(theme.accentPink.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                            }
                            .fullScreenCover(isPresented: $showShareExperience) {
                                ShareExperienceView()
                                    .environment(theme)
                            }
                        }
                        
                        // 5. About Section
                        settingsSection(title: "About", icon: "info.circle.fill", iconColor: theme.accentOrange) {
                            Button {
                                showAbout = true
                            } label: {
                                HStack {
                                    Spacer()
                                    Text("Explore • Learn • Discover")
                                        .font(AppFont.rounded(15, weight: .semibold))
                                        .foregroundColor(theme.accentOrange)
                                    Spacer()
                                }
                                .padding(.vertical, 14)
                                .background(theme.accentOrange.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                            }
                            .fullScreenCover(isPresented: $showAbout) {
                                AboutView()
                                    .environment(theme)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 140) // Space for TabBar
                }
            }
        }
    }
    
    // MARK: - Buddy Guide Section Refined
    private func buddyGuideRefinedSection(l10n: L10n) -> some View {
        let screenMidX = UIScreen.main.bounds.width / 2
        
        return VStack(alignment: .leading, spacing: 0) { // Reduced gap to pull characters closer
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "person.fill.questionmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(theme.accentTeal)
                    Text(l10n.chooseBuddy)
                        .font(AppFont.rounded(16, weight: .bold))
                        .foregroundColor(theme.primaryText)
                }
                
                Spacer()
                
                Toggle("", isOn: Binding(
                    get: { settings.showBuddyGuide },
                    set: { settings.showBuddyGuide = $0 }
                ))
                .tint(theme.accentTeal)
                .labelsHidden()
                .scaleEffect(0.9)
            }
            .padding(.horizontal, 16)
            .padding(.top, 4)
            .padding(.bottom, -8) // Reduce padding from bottom specifically
            .zIndex(10) // Keep header on top
            
            // The 3D Magnifying Dock - DEFINITIVE POSITION
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 24) {
                    Spacer().frame(width: 16)
                    
                    ForEach(BuddyType.allCases) { buddy in
                        GeometryReader { geometry in
                            let midX = geometry.frame(in: .global).midX
                            let distance = abs(screenMidX - midX)
                            
                            // Pronounced Dock Magnification Logic
                            let isSelected = settings.selectedBuddy == buddy
                            let proximityScale = max(1.0, 1.25 - (distance / 200))
                            let selectionScale: CGFloat = isSelected ? 1.15 : 1.0
                            let totalScale = proximityScale * selectionScale
                            
                            Button {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                                    settings.selectedBuddy = buddy
                                }
                            } label: {
                                VStack(spacing: 6) {
                                    ZStack {
                                        // Circular Glow Backdrop
                                        Circle()
                                            .fill(isSelected ? AnyShapeStyle(buddy.color.gradient) : AnyShapeStyle(theme.surfaceColor.opacity(0.12)))
                                            .frame(width: 70, height: 70)
                                            .shadow(color: isSelected ? buddy.color.opacity(0.4) : .clear, radius: 8, y: 4)
                                        
                                        // White Basin
                                        Circle()
                                            .fill(.white)
                                            .frame(width: 64, height: 64)
                                        
                                        Image(buddy.imageName)
                                            .resizable()
                                            .aspectRatio(contentMode: .fit)
                                            .frame(width: 54, height: 54)
                                            .clipShape(Circle())
                                    }
                                    .glowEffect(color: buddy.color, radius: isSelected ? 10 : 0)
                                    .rotation3DEffect(
                                        Angle(degrees: Double(distance / 15) * (midX < screenMidX ? 1 : -1)),
                                        axis: (x: 0, y: 1, z: 0)
                                    )
                                    
                                    Text(buddy.displayName)
                                        .font(AppFont.rounded(13, weight: isSelected ? .black : .bold))
                                        .foregroundColor(isSelected ? buddy.color : theme.secondaryText)
                                        .opacity(distance < 120 ? 1.0 : 0.6)
                                }
                            }
                            .scaleEffect(totalScale)
                            .offset(y: -abs(totalScale - 1) * 5) // Reduced dynamic lift to prevent overlapping headline
                        }
                        .frame(width: 72, height: 110)
                    }
                    
                    Spacer().frame(width: 16)
                }
                .padding(.top, 24) // Push characters down slightly
                .padding(.bottom, 4) // Reduce bottom space
            }
            .scrollTargetBehavior(.viewAligned)
            .frame(height: 160) // Reduced height to tighten layout
        }
        .padding(16)
        .background(theme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .shadow(color: .black.opacity(0.04), radius: 15, y: 8)
    }
    
    // MARK: - Section Wrapper
    private func settingsSection<Content: View>(title: String, icon: String, iconColor: Color, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(iconColor.gradient)
                        .frame(width: 32, height: 32)
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                }
                
                Text(title)
                    .font(AppFont.rounded(18, weight: .bold))
                    .foregroundColor(theme.primaryText)
            }
            .padding(.horizontal, 4)
            
            content()
        }
        .padding(20)
        .background(theme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 32))
        .shadow(color: .black.opacity(0.04), radius: 15, y: 8)
    }
    
    // MARK: - Language Button
    private func languageButton(_ lang: AppLanguage) -> some View {
        let isSelected = settings.language == lang
        
        return Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                settings.language = lang
            }
        } label: {
            HStack(spacing: 10) {
                Text(lang.flag)
                    .font(.system(size: 24))
                Text(lang.displayName)
                    .font(AppFont.rounded(14, weight: isSelected ? .bold : .medium))
                    .foregroundColor(isSelected ? .white : theme.primaryText)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? AnyShapeStyle(theme.accentBlue.gradient) : AnyShapeStyle(theme.surfaceColor))
            )
            .scaleEffect(isSelected ? 1.06 : 1.0)
            .glowEffect(color: theme.accentBlue, radius: isSelected ? 12 : 0)
        }
        .sensoryFeedback(.selection, trigger: settings.language)
    }
    
    // MARK: - Theme Card
    private func themeCard(title: String, icon: String, isSelected: Bool, selectedColor: Color, action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                action()
            }
        } label: {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(isSelected ? .white : selectedColor)
                    .frame(height: 40)
                
                Text(title)
                    .font(AppFont.rounded(15, weight: isSelected ? .bold : .medium))
                    .foregroundColor(isSelected ? .white : theme.primaryText)
                
                // Selection Checkmark
                ZStack {
                    Circle()
                        .fill(isSelected ? .white : Color.clear)
                        .frame(width: 22, height: 22)
                    
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .black))
                        .foregroundColor(isSelected ? selectedColor : .clear)
                }
                .opacity(isSelected ? 1 : 0)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(isSelected ? AnyShapeStyle(selectedColor.gradient) : AnyShapeStyle(theme.surfaceColor))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(isSelected ? .white.opacity(0.3) : .clear, lineWidth: 1)
            )
            .scaleEffect(isSelected ? 1.04 : 1.0)
            .glowEffect(color: selectedColor, radius: isSelected ? 15 : 0)
        }
    }
}

