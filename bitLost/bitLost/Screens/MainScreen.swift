import SwiftUI
import SwiftData
import UIKit

struct MainScreen: View {
    let area: BoulderingArea
    let onLogoTap: (() -> Void)?
    @State private var appState = AppState()
    @State private var keyboardHeight: CGFloat = 0
    @Query var blocks: [Block]

    init(area: BoulderingArea, onLogoTap: (() -> Void)? = nil) {
        self.area = area
        self.onLogoTap = onLogoTap
    }

    var body: some View {
        GeometryReader { geo in
            let topInset = geo.safeAreaInsets.top
            let bottomInset = geo.safeAreaInsets.bottom

            ZStack {
                Theme.chartreuse
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    Spacer().frame(height: topInset)

                    Button {
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                        onLogoTap?()
                    } label: {
                        Image("logo")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 28)
                            .padding(.vertical, 6)
                            .padding(.horizontal, 24)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(ScaleButtonStyle())
                    .accessibilityLabel("Switch area")

                    ZStack(alignment: .top) {
                        // Only mount the map once its container has a real size.
                        // Instantiating MKMapView at 0×0 (which happens for a
                        // frame during the splash→map transition) makes the
                        // simulator's Metal validation layer abort on an invalid
                        // 0-size drawable. Gating on a non-zero size avoids it.
                        GeometryReader { mapGeo in
                            if mapGeo.size.width > 0, mapGeo.size.height > 0 {
                                SwisstopoMapView(
                                    blocks: filteredBlocks,
                                    amenities: appState.matchedAmenities,
                                    selectedClimb: appState.selectedClimb,
                                    focus: appState.mapFocus,
                                    layer: appState.mapLayer,
                                    area: appState.selectedArea,
                                    onBlockTapped: { blockId in
                                        guard let block = blocks.first(where: { $0.id == blockId }) else { return }
                                        if block.climbs.count == 1, let climb = block.climbs.first {
                                            appState.selectClimb(climb)
                                        } else {
                                            appState.selectBlock(block)
                                        }
                                    }
                                )
                                .frame(width: mapGeo.size.width, height: mapGeo.size.height)
                                .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius))
                            }
                        }

                        SearchBar(appState: appState)
                            .padding(.top, 8)

                        VStack {
                            Spacer()

                            if appState.isSelectionActive {
                                SelectionBar(appState: appState)
                                    .padding(.bottom, 12)
                            }

                            HStack {
                                Spacer()
                                Text("© swisstopo")
                                    .font(Theme.mono(10))
                                    .foregroundStyle(Theme.mocha)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(.ultraThinMaterial)
                                    .clipShape(RoundedRectangle(cornerRadius: 4))
                                    .padding(.trailing, 8)
                                    .padding(.bottom, 8)
                            }
                        }
                    }
                    .padding([.horizontal, .top], 8)
                    .frame(maxHeight: .infinity)

                    bottomSection
                        .frame(height: bottomHeight(screenHeight: geo.size.height, topInset: topInset, bottomInset: bottomInset))

                    Spacer()
                        .frame(height: bottomSpacerHeight(bottomInset: bottomInset))
                }

                edgeHandles

                if appState.showNavigation {
                    BlockNavigationView(
                        appState: appState,
                        topInset: topInset,
                        bottomInset: bottomInset,
                        onBackToMap: { appState.closeNavigation() }
                    )
                    .transition(.move(edge: .trailing))
                    .zIndex(3)
                }
            }
            .ignoresSafeArea()
        }
        .sensoryFeedback(.impact(flexibility: .soft), trigger: appState.sheetState)
        .sensoryFeedback(.selection, trigger: appState.isSelectionActive)
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { note in
            guard let endFrame = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
            let overlap = max(0, UIScreen.main.bounds.height - endFrame.origin.y)
            withAnimation(Theme.sheetSpring) {
                keyboardHeight = overlap
            }
        }
        .onAppear {
            appState.selectedArea = area
            // Arrival moment: a soft tap as the area's map lands.
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        }
    }

    private func bottomSpacerHeight(bottomInset: CGFloat) -> CGFloat {
        if appState.sheetState == .collapsed {
            return 4
        }
        // The keyboard covers the home indicator inset, so swap rather than add.
        return keyboardHeight > 0 ? keyboardHeight : bottomInset
    }

    // MARK: Edge drawers (liquid)
    // Drag the left edge back to the area picker, drag the right edge in to
    // open block navigation. A gooey metaball blob stretches from the edge and
    // follows the finger; past a threshold it snaps and opens.

    @State private var leftPull: CGFloat = 0
    @State private var rightPull: CGFloat = 0
    @State private var leftY: CGFloat = 0
    @State private var rightY: CGFloat = 0
    @State private var leftBroken = false
    @State private var rightBroken = false

    private var edgeHandles: some View {
        GeometryReader { geo in
            let h = geo.size.height
            ZStack(alignment: .topLeading) {
                LiquidEdgeBlob(leading: true, pull: leftPull, centerY: leftY == 0 ? h / 2 : leftY)
                    .frame(width: 130, height: h)
                    .allowsHitTesting(false)

                LiquidEdgeBlob(leading: false, pull: rightPull, centerY: rightY == 0 ? h / 2 : rightY)
                    .frame(width: 130, height: h)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .allowsHitTesting(false)

                HStack {
                    edgeStrip(leading: true)
                    Spacer()
                    edgeStrip(leading: false)
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(!appState.showNavigation)
    }

    private func edgeStrip(leading: Bool) -> some View {
        Color.clear
            .frame(width: 28)
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            // Simultaneous so a vertical scroll/pan starting at the edge still
            // reaches the map/list underneath; we only act on a horizontal pull.
            .simultaneousGesture(
                DragGesture(minimumDistance: 10)
                    .onChanged { value in
                        let inward = leading ? value.translation.width : -value.translation.width
                        let raw = max(0, inward)
                        // Rubber-band past the break so the pull has heft.
                        let eased = raw <= 90 ? raw : 90 + CGFloat(pow(Double(raw - 90), 0.6))
                        let broke = eased >= LiquidEdgeBlob.breakPoint
                        // Vertical position follows the finger directly; only the
                        // stretch (pull) springs, so it lags elastically and bounces.
                        if leading { leftY = value.location.y } else { rightY = value.location.y }
                        withAnimation(.interactiveSpring(response: 0.2, dampingFraction: 0.6)) {
                            if leading { leftPull = eased } else { rightPull = eased }
                        }
                        if leading {
                            if broke && !leftBroken { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
                            leftBroken = broke
                        } else {
                            if broke && !rightBroken { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
                            rightBroken = broke
                        }
                    }
                    .onEnded { value in
                        let inward = leading ? value.translation.width : -value.translation.width
                        // Opens only once the neck has snapped — the break is the commit.
                        if inward >= LiquidEdgeBlob.breakPoint {
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            if leading {
                                onLogoTap?()
                            } else {
                                appState.openNavigation(target: appState.selectedClimb?.block ?? appState.tappedBlock)
                            }
                        }
                        // Bouncy snap-back (low damping = a little overshoot).
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.48)) {
                            if leading { leftPull = 0 } else { rightPull = 0 }
                        }
                        if leading { leftBroken = false } else { rightBroken = false }
                    }
            )
    }

    private var regionBlocks: [Block] {
        blocks.filter { $0.region == appState.selectedArea.id }
    }

    private var hasRegionFavorites: Bool {
        regionBlocks.contains { block in block.climbs.contains(where: { $0.isFavorite }) }
    }

    private var filteredBlocks: [Block] {
        let query = appState.searchQuery.lowercased().trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return regionBlocks }
        return regionBlocks.filter { block in
            if block.name?.lowercased().contains(query) == true { return true }
            if block.number.lowercased().contains(query) { return true }
            return block.climbs.contains { $0.name.lowercased().contains(query) }
        }
    }

    private func bottomHeight(screenHeight: CGFloat, topInset: CGFloat, bottomInset: CGFloat) -> CGFloat {
        switch appState.sheetState {
        case .collapsed:
            return 44
        case .menu:
            return 44 + Theme.menuBarHeight
        case .listOpen:
            // An empty favorites list has nothing to fill the tall sheet, which
            // leaves an awkward void and needlessly shrinks the map. Keep the
            // sheet compact in that case so the map stays large.
            if appState.activeTab == .favorites && !hasRegionFavorites {
                return 44 + Theme.menuBarHeight + 150
            }
            let full = max(44, screenHeight * (1 - Theme.mapMinHeightFraction) - 40 - bottomInset)
            guard keyboardHeight > 0 else { return full }
            // While typing, cap the sheet so it ends at the keyboard top with
            // the logo strip and a slice of map still visible above — the top
            // search matches must never hide behind the keyboard.
            let available = screenHeight - keyboardHeight - topInset - 44 - 120
            return min(full, max(44 + Theme.menuBarHeight + 120, available))
        }
    }

    @State private var dragOffset: CGFloat = 0
    @State private var climbToLog: Climb?

    private var bottomSection: some View {
        VStack(spacing: 0) {
            ChevronHint(pointsUp: appState.sheetState == .collapsed)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
                .onTapGesture {
                    if appState.sheetState == .collapsed {
                        appState.revealMenu()
                    } else {
                        appState.collapse()
                    }
                }

            if appState.sheetState != .collapsed {
                MenuBar(appState: appState)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            if let block = appState.tappedBlock {
                blockClimbsContent(for: block)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            } else if let tab = appState.activeTab {
                tabContent(for: tab)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .offset(y: dampedDragOffset)
        .gesture(
            DragGesture()
                .onChanged { value in
                    dragOffset = value.translation.height
                }
                .onEnded { value in
                    handleDragEnd(translation: value.translation.height, velocity: value.predictedEndTranslation.height)
                }
        )
    }

    /// Upward drags rubber-band (the sheet can't open further), downward
    /// drags track the finger 1:1 — the resistance itself communicates the
    /// boundary.
    private var dampedDragOffset: CGFloat {
        if dragOffset >= 0 { return dragOffset }
        return -CGFloat(pow(Double(-dragOffset), 0.72))
    }

    private func handleDragEnd(translation: CGFloat, velocity: CGFloat) {
        let threshold: CGFloat = 80

        withAnimation(Theme.sheetSpring) {
            dragOffset = 0

            if translation > threshold || velocity > 500 {
                switch appState.sheetState {
                case .listOpen:
                    appState.activeTab = nil
                    appState.tappedBlock = nil
                    appState.sheetState = .menu
                case .menu:
                    appState.collapse()
                case .collapsed:
                    break
                }
            } else if translation < -threshold || velocity < -500 {
                switch appState.sheetState {
                case .collapsed:
                    appState.revealMenu()
                case .menu, .listOpen:
                    break
                }
            }
        }
    }

    @ViewBuilder
    private func tabContent(for tab: TabSelection) -> some View {
        switch tab {
        case .favorites:
            FavoritesListView(appState: appState)
        case .allClimbs:
            AllClimbsListView(appState: appState)
        case .user:
            UserProfileView(appState: appState)
        }
    }

    @ViewBuilder
    private func blockClimbsContent(for block: Block) -> some View {
        let sortedClimbs = block.climbs.sorted { $0.name.localizedCompare($1.name) == .orderedAscending }

        VStack(spacing: 0) {
            SectionTitle(title: "Block \(block.number)", subtitle: block.name)

            List {
                ForEach(sortedClimbs) { climb in
                    ClimbRow(climb: climb)
                        .listRowInsets(EdgeInsets())
                        .listRowSeparatorTint(Theme.mocha.opacity(0.3))
                        .listRowBackground(Theme.chartreuse)
                        .onTapGesture {
                            appState.selectClimb(climb)
                        }
                        .swipeActions(edge: .leading, allowsFullSwipe: true) {
                            Button {
                                withAnimation {
                                    climb.isFavorite = true
                                }
                            } label: {
                                Image(systemName: "bookmark.fill")
                            }
                            .tint(Theme.mocha)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button {
                                climbToLog = climb
                            } label: {
                                Image(systemName: "checkmark")
                            }
                            .tint(Theme.mocha)
                        }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Theme.chartreuse)
        }
        .background(Theme.chartreuse)
        .sheet(item: $climbToLog) { climb in
            LogAscentSheet(climb: climb)
                .presentationDetents([.medium])
        }
    }
}

/// The gooey edge affordance. Circles drawn into a blurred, alpha-thresholded
/// layer fuse into one liquid mass (the classic metaball recipe): a resting
/// bump at the edge, and — while dragging — a neck of tapering bulbs pulling
/// out to the finger.
private struct LiquidEdgeBlob: View, Animatable {
    let leading: Bool
    var pull: CGFloat
    let centerY: CGFloat

    // Conform to Animatable so SwiftUI interpolates `pull` under withAnimation
    // and redraws the Canvas each step — the spring then makes the stretch lag,
    // overshoot and bounce instead of snapping rigidly. (centerY tracks the
    // finger directly, no spring, so the blob never flies in from the top.)
    var animatableData: CGFloat {
        get { pull }
        set { pull = newValue }
    }

    // Chartreuse blob: subtle at rest, a liquid pull that stretches, thins,
    // and — past breakPoint — snaps the neck so a bubble floats free.
    static let breakPoint: CGFloat = 74
    private let chartreuse = Color(red: 0.886, green: 0.949, blue: 0.047)

    var body: some View {
        Canvas { ctx, size in
            ctx.addFilter(.alphaThreshold(min: 0.45, color: chartreuse))
            ctx.addFilter(.blur(radius: 11))
            ctx.drawLayer { layer in
                let edgeX: CGFloat = leading ? 0 : size.width
                let dir: CGFloat = leading ? 1 : -1
                let active = pull > 2
                let tipX = edgeX + dir * pull

                // Resting: a slim, low-key sliver hugging the edge.
                if !active {
                    let w: CGFloat = 6, h: CGFloat = 34
                    layer.fill(Capsule().path(in: CGRect(x: edgeX - w, y: centerY - h / 2, width: w * 2, height: h)),
                               with: .color(.black))
                    return
                }

                // Snapped: the neck breaks — anchor recoils to a small bump, a
                // round bubble floats free at the finger, a droplet left behind.
                if pull >= Self.breakPoint {
                    layer.fill(Circle().path(in: CGRect(x: edgeX - 15, y: centerY - 15, width: 30, height: 30)), with: .color(.black))
                    layer.fill(Circle().path(in: CGRect(x: tipX - 23, y: centerY - 23, width: 46, height: 46)), with: .color(.black))
                    let midX = edgeX + dir * pull * 0.55
                    layer.fill(Circle().path(in: CGRect(x: midX - 4, y: centerY - 4, width: 8, height: 8)), with: .color(.black))
                    return
                }

                // Connected: anchor + tapering neck (thins as it stretches) + finger.
                let stretch = pull / Self.breakPoint
                let thin = 1 - stretch * 0.55
                let anchorR: CGFloat = 30 - 6 * stretch
                let tipR: CGFloat = 17
                layer.fill(Circle().path(in: CGRect(x: edgeX - anchorR, y: centerY - anchorR, width: anchorR * 2, height: anchorR * 2)), with: .color(.black))
                layer.fill(Circle().path(in: CGRect(x: tipX - tipR, y: centerY - tipR, width: tipR * 2, height: tipR * 2)), with: .color(.black))

                var neck = Path()
                let aH = anchorR * 0.78 * thin
                let tH = tipR * 0.85 * thin
                neck.move(to: CGPoint(x: edgeX, y: centerY - aH))
                neck.addLine(to: CGPoint(x: tipX, y: centerY - tH))
                neck.addLine(to: CGPoint(x: tipX, y: centerY + tH))
                neck.addLine(to: CGPoint(x: edgeX, y: centerY + aH))
                neck.closeSubpath()
                layer.fill(neck, with: .color(.black))
            }
        }
    }
}
