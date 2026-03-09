import SwiftUI

struct BodyPageView: View {
    @Environment(ThemeManager.self) private var theme
    @Environment(AppSettings.self) private var settings
    
    @State private var currentLayerIndex: Int = 0
    @State private var showingFront: Bool = true
    @State private var selectedOrgan: OrganInfo? = nil
    @State private var showOrganPopup = false
    @State private var dragOffset: CGFloat = 0
    @State private var navigateToFood = false
    @State private var navigateToExercise = false
    @State private var buddyMessage: AttributedString = {
        let text = "Double tap to **FLIP**  \nswipe to **EXPLORE**"
        return (try? AttributedString(markdown: text)) ?? AttributedString(text)
    }()
    @State private var flipDegrees: Double = 0
    
    // Drag position for dock magnification
    @State private var dockDragX: CGFloat? = nil
    
    private let layers = BodyLayerType.allCases
    private let itemSize: CGFloat = 44
    private let spacing: CGFloat = 10
    private let magnifyScale: CGFloat = 1.7
    private let magnifyRange: CGFloat = 80
    
    var body: some View {
        let l10n = L10n(language: settings.language)
        let currentLayer = layers[currentLayerIndex]
        
        NavigationStack {
            ZStack {
                theme.bodyGradient.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Learn About")
                                .font(AppFont.rounded(14, weight: .medium))
                                .foregroundColor(theme.secondaryText)
                            Text("Different layers of body")
                                .font(AppFont.rounded(28, weight: .bold))
                                .foregroundColor(theme.primaryText)
                        }
                        Spacer()
                        Image(systemName: "figure.stand")
                            .font(.system(size: 32, weight: .semibold))
                            .foregroundStyle(
                                LinearGradient(colors: [theme.accentOrange, theme.accentPink], startPoint: .top, endPoint: .bottom)
                            )
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 12)
                    // Layer info card
                    LayerInfoCard(
                        layerName: l10n.layerName(currentLayer),
                        description: l10n.layerDescription(currentLayer),
                        icon: currentLayer.icon,
                        color: currentLayer.color
                    )
                    .opacity(0.92)
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .animation(.easeInOut(duration: 0.3), value: currentLayerIndex)
                    .animation(.easeInOut(duration: 0.3), value: showingFront)
                    
                    Spacer()
                    
                    // Main body image
                    bodyImageView(currentLayer)
                        .padding(.horizontal, 10)
                    
                    Spacer()
                }
                
                // Organ popup overlay
                if let organ = selectedOrgan, showOrganPopup {
                    organPopupOverlay(organ: organ, l10n: l10n)
                }
                
                // Buddy guide (draggable — manages its own position)
                if settings.showBuddyGuide {
                    BuddyGuideView(message: buddyMessage, autoPopup: true)
                        .allowsHitTesting(true)
                }
            }
            .navigationDestination(isPresented: $navigateToFood) {
                if let organ = selectedOrgan { FoodPageView(organContext: organ) }
            }
            .navigationDestination(isPresented: $navigateToExercise) {
                if let organ = selectedOrgan { ExercisePageView(organContext: organ) }
            }
        }
    }
    
    // MARK: - Dock Magnification Layer Selector
    private var dockLayerSelector: some View {
        GeometryReader { geo in
            let totalWidth = geo.size.width
            
            ScrollViewReader { scrollProxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: spacing) {
                        ForEach(Array(layers.enumerated()), id: \.offset) { index, layer in
                            let scale = dockScale(for: index, totalWidth: totalWidth)
                            
                            Button {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                    currentLayerIndex = index
                                    showingFront = true
                                    dismissOrganPopup()
                                }
                                updateBuddyMessage()
                            } label: {
                                VStack(spacing: 4) {
                                    ZStack {
                                        // Background pill
                                        RoundedRectangle(cornerRadius: itemSize * scale * 0.3)
                                            .fill(index == currentLayerIndex
                                                  ? AnyShapeStyle(layer.color.gradient)
                                                  : AnyShapeStyle(.ultraThinMaterial))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: itemSize * scale * 0.3)
                                                    .stroke(layer.color.opacity(index == currentLayerIndex ? 0.0 : 0.3), lineWidth: 1)
                                            )
                                            .shadow(
                                                color: layer.color.opacity(index == currentLayerIndex ? 0.5 : 0.1),
                                                radius: index == currentLayerIndex ? 8 : 3
                                            )
                                        
                                        // Layer icon
                                        Image(systemName: layer.icon)
                                            .font(.system(size: itemSize * scale * 0.38, weight: .semibold))
                                            .foregroundColor(index == currentLayerIndex ? .white : layer.color)
                                    }
                                    .frame(width: itemSize * scale, height: itemSize * scale)
                                    
                                    // Layer name label (only for selected)
                                    if index == currentLayerIndex {
                                        Text(L10n(language: settings.language).layerName(layer))
                                            .font(AppFont.rounded(9, weight: .bold))
                                            .foregroundColor(layer.color)
                                            .lineLimit(1)
                                            .transition(.opacity.combined(with: .scale))
                                    }
                                }
                                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: currentLayerIndex)
                                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: dockDragX)
                            }
                            .id(index)
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    // Track drag X position for magnification
                    .background(
                        GeometryReader { innerGeo in
                            Color.clear.preference(
                                key: DockDragXPreferenceKey.self,
                                value: innerGeo.frame(in: .global).minX
                            )
                        }
                    )
                }
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { val in
                            dockDragX = val.location.x
                        }
                        .onEnded { _ in
                            withAnimation(.easeOut(duration: 0.4)) {
                                dockDragX = nil
                            }
                        }
                )
                .onChange(of: currentLayerIndex) { _, newIndex in
                    withAnimation(.spring(response: 0.4)) {
                        scrollProxy.scrollTo(newIndex, anchor: .center)
                    }
                }
            }
            .frame(height: itemSize * magnifyScale + 28)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(0.2), lineWidth: 1))
            .shadow(color: .black.opacity(0.12), radius: 16, y: 6)
            .padding(.horizontal, 12)
        }
        .frame(height: itemSize * magnifyScale + 28)
    }
    
    /// Compute magnification scale for an item at `index` based on drag position.
    private func dockScale(for index: Int, totalWidth: CGFloat) -> CGFloat {
        guard let dragX = dockDragX else {
            return index == currentLayerIndex ? 1.3 : 1.0
        }
        // Center of each item relative to the left edge of the scroll container
        let itemCenter = CGFloat(index) * (itemSize + spacing) + itemSize / 2 + 20
        let distance = abs(dragX - itemCenter)
        let normalised = max(0, 1 - distance / magnifyRange)
        let extra = (magnifyScale - 1.0) * normalised
        return 1.0 + extra
    }
    
    // MARK: - Body Image View
    private func bodyImageView(_ layer: BodyLayerType) -> some View {
        let imageName = showingFront ? layer.frontImage : layer.backImage
        
        // 3D parameters derived from drag
        let screenWidth = UIScreen.main.bounds.width
        let dragProgress = dragOffset / (screenWidth * 0.4)   // normalised –1…1
        let rotationY = dragProgress * 25                     // up to ±25° tilt
        let depthScale = 1.0 - abs(dragProgress) * 0.12       // shrink to 0.88×
        let dragOpacity = 1.0 - abs(dragProgress) * 0.25      // fade to 0.75
        
        return ZStack {
            // Background glow
            Circle()
                .fill(layer.color.opacity(0.14))
                .blur(radius: 60)
                .frame(width: 300, height: 400)
                .scaleEffect(depthScale)
                .animation(.easeInOut(duration: 1.0), value: currentLayerIndex)
            
            // The body image
            bodyImage(named: imageName)
                .rotation3DEffect(.degrees(flipDegrees), axis: (x: 0, y: 1, z: 0))
            
            // Organ hotspots (only on organ layer, front view, no popup)
            if layer.hasClickableOrgans && showingFront && !showOrganPopup {
                organHotspotsOverlay
                    .rotation3DEffect(.degrees(flipDegrees), axis: (x: 0, y: 1, z: 0))
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: UIScreen.main.bounds.height * 0.55)
        // 3D dock-magnification effects
        .rotation3DEffect(.degrees(rotationY), axis: (x: 0, y: 1, z: 0), perspective: 0.5)
        .scaleEffect(depthScale)
        .opacity(dragOpacity)
        .shadow(color: layer.color.opacity(0.2 * abs(dragProgress)), radius: 20, x: dragOffset * 0.05, y: 8)
        .contentShape(Rectangle())
        .offset(x: dragOffset)
        // Swipe gesture for left/right layer navigation
        .gesture(
            DragGesture()
                .onChanged { value in
                    dragOffset = value.translation.width * 0.4
                }
                .onEnded { value in
                    let threshold: CGFloat = 50
                    if value.translation.width < -threshold {
                        if currentLayerIndex < layers.count - 1 {
                            // 3D exit: rotate away to the left
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                dragOffset = -screenWidth * 0.6
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                currentLayerIndex += 1
                                showingFront = true
                                dismissOrganPopup()
                                // 3D enter: come in from the right
                                dragOffset = screenWidth * 0.6
                                withAnimation(.spring(response: 0.45, dampingFraction: 0.65)) {
                                    dragOffset = 0
                                }
                            }
                            updateBuddyMessage()
                        } else {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) { dragOffset = 0 }
                        }
                    } else if value.translation.width > threshold {
                        if currentLayerIndex > 0 {
                            // 3D exit: rotate away to the right
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                dragOffset = screenWidth * 0.6
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                currentLayerIndex -= 1
                                showingFront = true
                                dismissOrganPopup()
                                // 3D enter: come in from the left
                                dragOffset = -screenWidth * 0.6
                                withAnimation(.spring(response: 0.45, dampingFraction: 0.65)) {
                                    dragOffset = 0
                                }
                            }
                            updateBuddyMessage()
                        } else {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) { dragOffset = 0 }
                        }
                    } else {
                        // Spring back with a bounce
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) { dragOffset = 0 }
                    }
                }
        )
        // Double tap to flip
        .onTapGesture(count: 2) {
            withAnimation(.easeInOut(duration: 0.6)) { flipDegrees += 180 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { showingFront.toggle() }
            dismissOrganPopup()
            let newMsg = showingFront ? "Now viewing the back! 🔄" : "Now viewing the front! 🔄"
            buddyMessage = (try? AttributedString(markdown: newMsg)) ?? AttributedString(newMsg)
        }
        .sensoryFeedback(.impact(weight: .light), trigger: currentLayerIndex)
        .sensoryFeedback(.impact(weight: .medium), trigger: showingFront)
    }
    
    // MARK: - Body Image Loader
    @ViewBuilder
    private func bodyImage(named imageName: String) -> some View {
        if let uiImage = UIImage(named: imageName) {
            Image(uiImage: uiImage)
                .resizable()
                .aspectRatio(contentMode: .fit)
        } else {
            VStack(spacing: 12) {
                Image(systemName: "photo")
                    .font(.system(size: 48))
                    .foregroundColor(theme.secondaryText.opacity(0.4))
                Text(imageName)
                    .font(AppFont.rounded(14, weight: .medium))
                    .foregroundColor(theme.secondaryText.opacity(0.6))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    // MARK: - Organ Hotspots
    private var organHotspotsOverlay: some View {
        GeometryReader { geo in
            ForEach(organs) { organ in
                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                        if selectedOrgan?.name == organ.name {
                            dismissOrganPopup()
                        } else {
                            selectedOrgan = organ
                            showOrganPopup = true
                        }
                    }
                } label: {
                    Circle()
                        .fill(organ.color.opacity(0.25))
                        .frame(width: 50, height: 50)
                        .overlay(
                            Image(systemName: organ.icon)
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(organ.color)
                        )
                        .shadow(color: organ.color.opacity(0.5), radius: selectedOrgan?.name == organ.name ? 12 : 6)
                        .scaleEffect(selectedOrgan?.name == organ.name ? 1.2 : 1.0)
                        .pulseAnimation(scale: 1.08)
                }
                .position(x: geo.size.width * organ.position.x, y: geo.size.height * organ.position.y)
            }
        }
    }
    
    // MARK: - Organ Popup Overlay
    private func organPopupOverlay(organ: OrganInfo, l10n: L10n) -> some View {
        ZStack {
            Color.black.opacity(0.2)
                .ignoresSafeArea()
                .onTapGesture { dismissOrganPopup() }
            
            VStack(spacing: 12) {
                // Organ info
                HStack(spacing: 14) {
                    Image(systemName: organ.icon)
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(organ.color)
                        .shadow(color: organ.color.opacity(0.5), radius: 8)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(organ.name)
                            .font(AppFont.rounded(22, weight: .bold))
                            .foregroundColor(theme.primaryText)
                        Text(organ.description)
                            .font(AppFont.rounded(13, weight: .regular))
                            .foregroundColor(theme.secondaryText)
                            .lineLimit(3)
                    }
                }
                
                // Buddy feedback
                HStack(spacing: 10) {
                    Image(settings.selectedBuddy.imageName)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 30, height: 30)
                        .clipShape(Circle())
                    
                    Text("\(settings.selectedBuddy.displayName) says: Let's learn what's good for the \(organ.name)!")
                        .font(AppFont.rounded(12, weight: .medium))
                        .foregroundColor(settings.selectedBuddy.color)
                        .lineLimit(2)
                }
                
                // Action buttons
                HStack(spacing: 16) {
                    Button {
                        dismissOrganPopup()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { navigateToFood = true }
                    } label: {
                        HStack(spacing: 8) {
                            Text("🍎").font(.system(size: 22))
                            Text(l10n.yummyFood).font(AppFont.rounded(15, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 20).padding(.vertical, 14)
                        .background(Capsule().fill(theme.accentGreen.gradient)
                            .shadow(color: theme.accentGreen.opacity(0.4), radius: 8, y: 4))
                    }
                    
                    Button {
                        dismissOrganPopup()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { navigateToExercise = true }
                    } label: {
                        HStack(spacing: 8) {
                            Text("🏃").font(.system(size: 22))
                            Text(l10n.funExercise).font(AppFont.rounded(15, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 20).padding(.vertical, 14)
                        .background(Capsule().fill(theme.accentOrange.gradient)
                            .shadow(color: theme.accentOrange.opacity(0.4), radius: 8, y: 4))
                    }
                }
            }
            .padding(24)
            .frostedGlass(cornerRadius: 24)
            .padding(.horizontal, 24)
            .transition(.scale(scale: 0.8).combined(with: .opacity))
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                if showOrganPopup { dismissOrganPopup() }
            }
        }
    }
    
    private func dismissOrganPopup() {
        withAnimation(.spring(response: 0.3)) {
            showOrganPopup = false
            selectedOrgan = nil
        }
    }
    
    private func updateBuddyMessage() {
        let messages = [
            "Tap on organs to learn more! ❤️",
            "Keep swiping to see what's underneath! 🔍",
            "Your body has so many cool layers! ✨",
            "Every layer has an important job! 💪",
            "Double tap to **FLIP**  \nswipe to **EXPLORE**"
        ]
        let rawMessage = messages.randomElement() ?? messages[0]
        buddyMessage = (try? AttributedString(markdown: rawMessage)) ?? AttributedString(rawMessage)
    }
}

// MARK: - Preference Key for Dock Drag Tracking
private struct DockDragXPreferenceKey: PreferenceKey {
    nonisolated(unsafe) static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}
