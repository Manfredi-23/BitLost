import SwiftUI
import SwiftData
import CoreLocation
import Combine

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
    @StateObject private var sensors = NavigationSensors()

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
        .onAppear { sensors.start() }
        .onDisappear { sensors.stop() }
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
        let target = CLLocationCoordinate2D(latitude: block.latitude, longitude: block.longitude)
        let user = sensors.userLocation
        let heading = sensors.heading
        let hasFix = user != nil

        let bearing = user.map { bearingDeg(from: $0, to: target) }
        let metres = user.map { distanceMeters(from: $0, to: target) }
        let arrowAngle = (bearing ?? 0) - (heading ?? 0)
        let ringRotation = -(heading ?? 0)
        let needsCalibration = hasFix && (heading == nil || sensors.headingAccuracy < 0 || sensors.headingAccuracy > 25)

        return VStack(spacing: 0) {
            Spacer(minLength: 8)

            VStack(spacing: 2) {
                Text(bearing.map { cardinal(for: $0) } ?? "—")
                    .font(Theme.ojuju(54))
                    .foregroundStyle(Theme.mocha)
                Text(metres.map(formatDistance) ?? "Locating…")
                    .font(Theme.ojuju(44))
                    .foregroundStyle(Theme.mocha)
                Text("TO \(block.name?.uppercased() ?? "BLOCK \(block.number)")")
                    .font(Theme.mono(10, weight: .bold))
                    .tracking(2)
                    .foregroundStyle(Theme.mocha.opacity(0.45))
                    .padding(.top, 4)
            }

            Spacer(minLength: 8)

            NavCompass(ringRotation: ringRotation, arrowAngle: arrowAngle, hasFix: hasFix)
                .frame(width: 280, height: 280)

            Spacer(minLength: 8)

            statusLine(hasFix: hasFix, needsCalibration: needsCalibration)

            Spacer(minLength: 8)

            blockCard(block)
        }
    }

    @ViewBuilder
    private func statusLine(hasFix: Bool, needsCalibration: Bool) -> some View {
        if !hasFix {
            Label("Acquiring GPS…", systemImage: "location.circle")
                .font(Theme.mono(12))
                .foregroundStyle(Theme.mocha.opacity(0.5))
        } else if needsCalibration {
            Label("Wave your phone in a figure-8 to calibrate", systemImage: "safari")
                .font(Theme.mono(12))
                .foregroundStyle(Theme.mocha.opacity(0.5))
                .multilineTextAlignment(.center)
        } else {
            Text("Points to the block, not the line — bring a topo.")
                .font(Theme.mono(11))
                .foregroundStyle(Theme.mocha.opacity(0.4))
        }
    }

    // MARK: Geo helpers

    private func bearingDeg(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> Double {
        let lat1 = from.latitude * .pi / 180, lat2 = to.latitude * .pi / 180
        let dLon = (to.longitude - from.longitude) * .pi / 180
        let y = sin(dLon) * cos(lat2)
        let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon)
        return (atan2(y, x) * 180 / .pi + 360).truncatingRemainder(dividingBy: 360)
    }

    private func distanceMeters(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> Double {
        CLLocation(latitude: from.latitude, longitude: from.longitude)
            .distance(from: CLLocation(latitude: to.latitude, longitude: to.longitude))
    }

    private func cardinal(for bearing: Double) -> String {
        let dirs = ["N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE",
                    "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW"]
        let idx = Int((bearing.truncatingRemainder(dividingBy: 360) / 22.5).rounded())
        return dirs[(idx % 16 + 16) % 16]
    }

    private func formatDistance(_ metres: Double) -> String {
        if metres < 1000 { return "\(Int(metres.rounded())) m" }
        return String(format: "%.1f km", metres / 1000)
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
    var ringRotation: Double   // rotate the ring so N points to true north
    var arrowAngle: Double     // rotate the arrow toward the target
    var hasFix: Bool
    private let cardinals = ["N", "E", "S", "W"]

    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width, geo.size.height)
            ZStack {
                // Ring + cardinals turn with the device so N tracks north.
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
                }
                .rotationEffect(.degrees(ringRotation))

                arrow
                    .frame(width: s * 0.62, height: s * 0.62)
                    .rotationEffect(.degrees(arrowAngle))
                    .opacity(hasFix ? 1 : 0.35)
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

// MARK: - Sensors

/// Wraps CoreLocation for the wayfinder: the user's position and a smoothed
/// device heading. A second CLLocationManager alongside the map's is fine;
/// this one only runs while the nav drawer is open (start/stop on appear).
/// ObservableObject (not @Observable) so the CLLocationManagerDelegate
/// callbacks publish cleanly to the view via @StateObject.
final class NavigationSensors: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()

    @Published var userLocation: CLLocationCoordinate2D?
    /// Smoothed device true heading in degrees, or nil until a valid fix.
    @Published var heading: Double?
    /// Latest heading accuracy in degrees (negative = invalid/uncalibrated).
    @Published var headingAccuracy: Double = -1

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.headingFilter = 1
    }

    func start() {
        if manager.authorizationStatus == .notDetermined {
            manager.requestWhenInUseAuthorization()
        }
        manager.startUpdatingLocation()
        if CLLocationManager.headingAvailable() {
            manager.startUpdatingHeading()
        }
    }

    func stop() {
        manager.stopUpdatingLocation()
        manager.stopUpdatingHeading()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let loc = locations.last {
            userLocation = loc.coordinate
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        headingAccuracy = newHeading.headingAccuracy
        guard newHeading.headingAccuracy >= 0 else { return }
        let raw = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
        heading = smooth(previous: heading, next: raw)
    }

    /// Low-pass filter that respects the 0/360 wrap-around, so the arrow
    /// glides instead of jittering with raw compass noise.
    private func smooth(previous: Double?, next: Double) -> Double {
        guard let previous else { return next }
        var delta = next - previous
        if delta > 180 { delta -= 360 } else if delta < -180 { delta += 360 }
        return (previous + delta * 0.2 + 360).truncatingRemainder(dividingBy: 360)
    }
}
