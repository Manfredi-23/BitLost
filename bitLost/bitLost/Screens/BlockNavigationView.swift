import SwiftUI
import SwiftData

/// The right-edge drawer: a compass-style wayfinder to a chosen block.
///
/// Slice 1 (this file) builds the structure — logo header, a block/line
/// chooser when no target is set, and the compass/arrow scaffold + block card
/// when one is. Live heading & distance (CoreLocation) land in a later slice,
/// and the placeholder arrow/compass get swapped for the Nav_assets SVG art.
struct BlockNavigationView: View {
    @Bindable var appState: AppState
    var topInset: CGFloat = 0
    var bottomInset: CGFloat = 0
    var onBackToMap: () -> Void

    @Query private var allBlocks: [Block]
    @State private var query: String = ""
    @State private var dragX: CGFloat = 0

    private var regionBlocks: [Block] {
        allBlocks
            .filter { $0.region == appState.selectedArea.id }
            .sorted {
                let a = $0.name ?? "", b = $1.name ?? ""
                return a == b ? $0.number.localizedCompare($1.number) == .orderedAscending
                              : a.localizedCompare(b) == .orderedAscending
            }
    }

    private var filteredBlocks: [Block] {
        let q = query.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            .trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return regionBlocks }
        func has(_ s: String?) -> Bool {
            guard let s else { return false }
            return s.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current).contains(q)
        }
        return regionBlocks.filter { block in
            has(block.name) || has(block.number) || block.climbs.contains { has($0.name) }
        }
    }

    var body: some View {
        ZStack {
            Theme.chartreuse.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer().frame(height: topInset)

                header

                if let target = appState.navTarget {
                    navigator(for: target)
                } else {
                    chooser
                }
            }
        }
        .offset(x: max(0, dragX))
        // Drag the page rightward to slide it back to the map (mirrors the
        // right-edge drawer gesture that opened it). Simultaneous so the
        // chooser list still scrolls vertically.
        .simultaneousGesture(
            DragGesture(minimumDistance: 18)
                .onChanged { v in dragX = max(0, v.translation.width) }
                .onEnded { v in
                    if v.translation.width > 90 || v.predictedEndTranslation.width > 320 {
                        onBackToMap()
                    }
                    withAnimation(Theme.sheetSpring) { dragX = 0 }
                }
        )
    }

    // MARK: Header

    private var header: some View {
        ZStack {
            Button(action: onBackToMap) {
                Image("logo")
                    .resizable().scaledToFit()
                    .frame(height: 26)
                    .padding(.vertical, 8)
                    .padding(.horizontal, 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(ScaleButtonStyle())
            .accessibilityLabel("Back to map")

            HStack {
                Image(systemName: "chevron.compact.left")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Theme.mocha.opacity(0.4))
                    .padding(.leading, 16)
                Spacer()
            }
        }
        .padding(.top, 8)
    }

    // MARK: Chooser (no target yet)

    private var chooser: some View {
        VStack(spacing: 0) {
            SectionTitle(title: "Navigate to…")

            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Theme.mocha.opacity(0.6))
                TextField("Search a block or line", text: $query)
                    .font(Theme.mono(15))
                    .foregroundStyle(Theme.mocha)
                    .submitLabel(.search)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

            List {
                ForEach(filteredBlocks) { block in
                    Button {
                        withAnimation(Theme.sheetSpring) { appState.navTarget = block }
                    } label: {
                        HStack(spacing: 8) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Block \(block.number)")
                                    .font(Theme.mono(14, weight: .bold))
                                    .foregroundStyle(Theme.mocha)
                                    .lineLimit(1)
                                if let name = block.name {
                                    Text("\(name) · \(block.climbs.count) climbs")
                                        .font(Theme.mono(11))
                                        .foregroundStyle(Theme.mocha.opacity(0.5))
                                        .lineLimit(1)
                                }
                            }
                            Spacer()
                            Image(systemName: "location.north.line")
                                .font(.system(size: 13))
                                .foregroundStyle(Theme.mocha.opacity(0.5))
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .listRowInsets(EdgeInsets())
                    .listRowSeparatorTint(Theme.mocha.opacity(0.3))
                    .listRowBackground(Theme.chartreuse)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    // MARK: Navigator (target set)

    private func navigator(for block: Block) -> some View {
        VStack(spacing: 0) {
            Spacer(minLength: 8)

            // Placeholder readout — live heading & distance arrive with the
            // sensor slice. Kept honest rather than faking values.
            VStack(spacing: 4) {
                Text("NAVIGATING TO")
                    .font(Theme.mono(10, weight: .bold))
                    .tracking(3)
                    .foregroundStyle(Theme.mocha.opacity(0.45))
                Text(block.name ?? "Block \(block.number)")
                    .font(Theme.ojuju(30))
                    .foregroundStyle(Theme.mocha)
                    .multilineTextAlignment(.center)
            }

            Spacer(minLength: 8)

            NavCompass()
                .frame(width: 280, height: 280)

            Spacer(minLength: 8)

            Label("Acquiring GPS…", systemImage: "location.circle")
                .font(Theme.mono(12))
                .foregroundStyle(Theme.mocha.opacity(0.5))

            Spacer(minLength: 8)

            blockCard(block)
        }
    }

    private func blockCard(_ block: Block) -> some View {
        Button {
            // Tap the card to re-target from the chooser.
            withAnimation(Theme.sheetSpring) { appState.navTarget = nil }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Block \(block.number)")
                        .font(Theme.ojuju(22))
                        .foregroundStyle(Theme.chartreuse)
                    Text("\(block.name.map { "\($0) · " } ?? "")\(block.climbs.count) climbs")
                        .font(Theme.mono(12))
                        .foregroundStyle(Theme.chartreuse.opacity(0.72))
                }
                Spacer()
                Text("CHANGE")
                    .font(Theme.mono(10, weight: .bold))
                    .tracking(1.5)
                    .foregroundStyle(Theme.chartreuse.opacity(0.8))
            }
            .padding(16)
            .background(Theme.mocha)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .padding(.horizontal, 20)
            .padding(.bottom, max(24, bottomInset + 10))
            .contentShape(Rectangle())
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Placeholder compass + soft chevron arrow (swapped for SVG art later)

/// Chunky rounded chevron pointing up, ported from the approved mockup.
private struct NavArrowShape: Shape {
    func path(in rect: CGRect) -> Path {
        let pts: [(CGFloat, CGFloat)] = [(150, 86), (243, 196), (212, 220), (150, 152), (88, 220), (57, 196)]
        let sx = rect.width / 300, sy = rect.height / 300
        var p = Path()
        p.move(to: CGPoint(x: pts[0].0 * sx, y: pts[0].1 * sy))
        for pt in pts.dropFirst() { p.addLine(to: CGPoint(x: pt.0 * sx, y: pt.1 * sy)) }
        p.closeSubpath()
        return p
    }
}

private struct NavCompass: View {
    private let cardinals = ["N", "E", "S", "W"]

    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width, geo.size.height)
            ZStack {
                Circle()
                    .stroke(Theme.mocha.opacity(0.22), lineWidth: 3)

                ForEach(cardinals, id: \.self) { label in
                    Text(label)
                        .font(Theme.mono(13, weight: .bold))
                        .foregroundStyle(Theme.mocha.opacity(label == "N" ? 1 : 0.4))
                        .offset(y: -s / 2 + 2)
                        .rotationEffect(.degrees(Double(cardinals.firstIndex(of: label) ?? 0) * 90))
                }

                arrow
                    .frame(width: s * 0.62, height: s * 0.62)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }

    private var arrow: some View {
        ZStack {
            // mocha extrusion
            NavArrowShape()
                .fill(Theme.mocha)
                .offset(y: 10)
            NavArrowShape()
                .stroke(Theme.mocha, style: StrokeStyle(lineWidth: 9, lineJoin: .round))
                .offset(y: 10)
            // outline top face
            NavArrowShape()
                .fill(Theme.chartreuse)
            NavArrowShape()
                .stroke(Theme.mocha, style: StrokeStyle(lineWidth: 9, lineJoin: .round))
        }
    }
}
