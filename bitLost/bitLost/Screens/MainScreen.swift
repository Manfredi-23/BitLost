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

    // MARK: Edge drawers
    // Thin edge strips: drag the left edge back to the area picker, drag the
    // right edge in to open block navigation. The liquid-blob visual and
    // tighter direction filtering (so map pans at the very edge aren't caught)
    // land in the next slices.

    private var edgeHandles: some View {
        HStack {
            edgeHandle(leading: true)
            Spacer()
            edgeHandle(leading: false)
        }
        .ignoresSafeArea()
        .allowsHitTesting(!appState.showNavigation)
    }

    private func edgeHandle(leading: Bool) -> some View {
        ZStack {
            Color.clear
            RoundedRectangle(cornerRadius: 4)
                .fill(Theme.mocha.opacity(0.16))
                .frame(width: 5, height: 66)
                .frame(maxWidth: .infinity, alignment: leading ? .leading : .trailing)
        }
        .frame(width: 26)
        .frame(maxHeight: .infinity)
        .contentShape(Rectangle())
        // Simultaneous so a vertical scroll/pan starting at the edge still
        // reaches the map/list underneath; we only act on a horizontal pull.
        .simultaneousGesture(
            DragGesture(minimumDistance: 14)
                .onEnded { value in
                    let dx = value.translation.width
                    if leading, dx > 50 {
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                        onLogoTap?()
                    } else if !leading, dx < -50 {
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                        appState.openNavigation(target: appState.selectedClimb?.block ?? appState.tappedBlock)
                    }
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
