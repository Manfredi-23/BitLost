import SwiftUI
import SwiftData
import UIKit

struct MainScreen: View {
    let area: BoulderingArea
    let onLogoTap: (() -> Void)?
    @State private var appState = AppState()
    @State private var keyboardHeight: CGFloat = 0
    @Query var blocks: [Block]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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
    // Burst-on-release: when the neck snaps we freeze the moment (wall-clock
    // start + the distance it broke at) and the blob plays a one-shot splash.
    @State private var leftBurstStart: Date?
    @State private var rightBurstStart: Date?
    @State private var leftBurstAt: CGFloat = 0
    @State private var rightBurstAt: CGFloat = 0

    private var edgeHandles: some View {
        GeometryReader { geo in
            let h = geo.size.height
            ZStack(alignment: .topLeading) {
                LiquidEdgeBlob(leading: true, pull: leftPull, centerY: leftY == 0 ? h / 2 : leftY,
                               burstStart: leftBurstStart, burstAt: leftBurstAt, reduceMotion: reduceMotion)
                    .frame(width: 168, height: h)
                    .allowsHitTesting(false)

                LiquidEdgeBlob(leading: false, pull: rightPull, centerY: rightY == 0 ? h / 2 : rightY,
                               burstStart: rightBurstStart, burstAt: rightBurstAt, reduceMotion: reduceMotion)
                    .frame(width: 168, height: h)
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
                        let eased = raw <= 100 ? raw : 100 + CGFloat(pow(Double(raw - 100), 0.6))
                        let broke = eased >= LiquidEdgeBlob.breakPoint
                        // Vertical position follows the finger directly; only the
                        // stretch (pull) springs, so it lags elastically and bounces.
                        if leading { leftY = value.location.y } else { rightY = value.location.y }
                        withAnimation(.interactiveSpring(response: 0.24, dampingFraction: 0.40)) {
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
                            // Pop! A crisp tap as the pulled bubble bursts free.
                            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
                            let brokeAt = leading ? leftPull : rightPull
                            if leading { leftBurstAt = brokeAt; leftBurstStart = .now }
                            else { rightBurstAt = brokeAt; rightBurstStart = .now }
                            // Neck lets go fast (the bubble is already free); the
                            // splash then plays at the frozen break point.
                            withAnimation(.spring(response: 0.34, dampingFraction: 0.62)) {
                                if leading { leftPull = 0 } else { rightPull = 0 }
                            }
                            // Let the pop breathe, then slide the destination in
                            // through the fading splash.
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
                                if leading {
                                    onLogoTap?()
                                } else {
                                    appState.openNavigation(target: appState.selectedClimb?.block ?? appState.tappedBlock)
                                }
                            }
                        } else {
                            // Springy snap-back (low damping = a lively, fluid
                            // overshoot/wobble as the liquid recoils home).
                            withAnimation(.spring(response: 0.55, dampingFraction: 0.32)) {
                                if leading { leftPull = 0 } else { rightPull = 0 }
                            }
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
/// bump that gently breathes at the edge, a neck of tapering bulbs pulling out
/// to the finger while you drag, and — on release past the break — a bubble
/// that swells and scatters into droplets that fling out and dissolve.
private struct LiquidEdgeBlob: View, Animatable {
    let leading: Bool
    var pull: CGFloat
    let centerY: CGFloat
    let burstStart: Date?
    let burstAt: CGFloat
    let reduceMotion: Bool

    // Only `pull` is interpolated by SwiftUI's springs — Canvas can't tween its
    // own inputs, so Animatable is what makes the stretch lag, overshoot and
    // bounce instead of snapping rigidly. The idle breathing and the burst
    // splash run off the TimelineView wall-clock instead, so they never fight
    // `pull` over the single animatableData channel. (centerY tracks the finger
    // directly, no spring, so the blob never flies in from the top.)
    var animatableData: CGFloat {
        get { pull }
        set { pull = newValue }
    }

    static let breakPoint: CGFloat = 80
    static let burstDuration: Double = 0.44
    private let chartreuse = Color(red: 0.886, green: 0.949, blue: 0.047)

    var body: some View {
        // The clock drives the living idle wobble and the one-shot burst. Paused
        // under Reduce Motion so the edge sits perfectly still there.
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: reduceMotion)) { timeline in
            let now = timeline.date.timeIntervalSinceReferenceDate
            Canvas { ctx, size in
                // Higher blur = gooier merge; the thin neck pinches off on its
                // own and flung droplets melt away as they separate.
                ctx.addFilter(.alphaThreshold(min: 0.4, color: chartreuse))
                ctx.addFilter(.blur(radius: 16))
                ctx.drawLayer { layer in
                    let edgeX: CGFloat = leading ? 0 : size.width
                    let dir: CGFloat = leading ? 1 : -1
                    let tipX = edgeX + dir * pull
                    let t = min(pull / Self.breakPoint, 1.3)   // stretch factor

                    // How far along a burst we are (nil = none playing).
                    let burstB: CGFloat? = {
                        guard let start = burstStart else { return nil }
                        let b = (now - start.timeIntervalSinceReferenceDate) / Self.burstDuration
                        return (b > 0 && b < 1) ? CGFloat(b) : nil
                    }()

                    // Idle "breathing" — a slow living pulse, strongest at rest
                    // and faded out as you pull. Silent under Reduce Motion.
                    let rest = max(0, 1 - pull / 18)
                    let breathe = reduceMotion ? 0 : sin(now * 1.7)
                    let bob = reduceMotion ? 0 : sin(now * 1.15 + 0.6)
                    let cY = centerY + CGFloat(bob) * 2.6 * rest
                    let idleScale = 1 + CGFloat(breathe) * 0.15 * rest
                    let peek = CGFloat(breathe * 0.5 + 0.5) * 2.2 * rest   // gentle outward push

                    // Squash & stretch swells through the mid-pull then rounds
                    // back to a circle as it reaches the boundary — so the fully
                    // pulled bubble (and the burst) is round, never an egg.
                    // sin() is a bell over t∈[0,1]: 0 at rest, 1 mid-pull, 0 at edge.
                    let s = CGFloat(sin(Double(min(t, 1.0)) * .pi))
                    let sx = 1 + 0.30 * s
                    let sy = 1 - 0.14 * s

                    // Anchor: grows from a small rest bump, then recoils as it
                    // stretches — continuous, so it never abruptly disappears.
                    let grow = min(pull / 16, 1)
                    let recoil = max(0, min((t - 0.6) / 0.4, 1))
                    let anchorR = max(7, (8 + 30 * grow) * (1 - 0.5 * recoil)) * idleScale
                    let bumpX = edgeX + dir * peek
                    let arx = anchorR * sx, ary = anchorR * sy
                    layer.fill(Ellipse().path(in: CGRect(x: bumpX - arx, y: cY - ary, width: arx * 2, height: ary * 2)),
                               with: .color(.black))

                    // The burst: a bubble that swells (~1.35×) then collapses,
                    // scattering droplets that fling outward and shrink to zero.
                    // Sized from the frozen break distance so it stays put while
                    // `pull` springs home under it.
                    if let bb = burstB {
                        let popX = edgeX + dir * burstAt
                        let seed = 20 + 7 * min(burstAt / Self.breakPoint, 1)
                        let core = seed * (1 + 0.35 * bb) * (1 - bb * bb)
                        if core > 0.5 {
                            layer.fill(Ellipse().path(in: CGRect(x: popX - core, y: cY - core, width: core * 2, height: core * 2)),
                                       with: .color(.black))
                        }
                        let count = 7
                        let spread = (46 + burstAt * 0.45) * bb
                        let dropR = seed * 0.55 * (1 - bb)
                        if dropR > 0.5 {
                            for i in 0..<count {
                                let ang = (Double(i) / Double(count)) * 2 * .pi + Double(dir) * 0.35
                                // Bias the fling toward the open side (away from edge).
                                let px = popX + CGFloat(cos(ang)) * spread + dir * spread * 0.35
                                let py = cY + CGFloat(sin(ang)) * spread
                                layer.fill(Ellipse().path(in: CGRect(x: px - dropR, y: py - dropR, width: dropR * 2, height: dropR * 2)),
                                           with: .color(.black))
                            }
                        }
                    }

                    // Resting bump (+ any burst) only, until there's real travel.
                    // While a burst plays we drop the neck/finger entirely — the
                    // bubble has already let go.
                    guard pull > 3, burstB == nil else { return }

                    // Finger droplet.
                    let tipR = 20 + 7 * min(t, 1)
                    let frx = tipR * sx, fry = tipR * sy
                    layer.fill(Ellipse().path(in: CGRect(x: tipX - frx, y: cY - fry, width: frx * 2, height: fry * 2)),
                               with: .color(.black))

                    // Curved neck that thins toward a waist; near the break it
                    // fades and the blur completes the pinch-off organically. A
                    // faint shimmy keeps the liquid feeling alive as it stretches.
                    let neckStrength = max(0, 1 - t * 1.08)
                    if neckStrength > 0.03 {
                        let wobble = reduceMotion ? 0 : sin(now * 6 + Double(pull) * 0.05) * 2.2 * Double(t)
                        let aH = anchorR * sy * 0.8 * neckStrength
                        let tH = tipR * sy * 0.7 * neckStrength
                        let midX = edgeX + dir * pull * 0.5
                        let midH = min(aH, tH) * 0.5 + CGFloat(wobble)
                        var neck = Path()
                        neck.move(to: CGPoint(x: edgeX, y: cY - aH))
                        neck.addQuadCurve(to: CGPoint(x: tipX, y: cY - tH), control: CGPoint(x: midX, y: cY - midH))
                        neck.addLine(to: CGPoint(x: tipX, y: cY + tH))
                        neck.addQuadCurve(to: CGPoint(x: edgeX, y: cY + aH), control: CGPoint(x: midX, y: cY + midH))
                        neck.closeSubpath()
                        layer.fill(neck, with: .color(.black))
                    }
                }
            }
        }
    }
}
