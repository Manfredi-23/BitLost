import SwiftUI

struct MenuBar: View {
    @Bindable var appState: AppState
    @State private var revealed = false
    @Namespace private var layerPill
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack {
            HStack(spacing: 16) {
                tabButton(.favorites, icon: "icon-favorites")
                    .cascade(0, revealed: revealed, reduceMotion: reduceMotion)
                tabButton(.allClimbs, icon: "icon-list")
                    .cascade(1, revealed: revealed, reduceMotion: reduceMotion)
                tabButton(.user, icon: "icon-user")
                    .cascade(2, revealed: revealed, reduceMotion: reduceMotion)
            }

            Spacer()

            mapToggle
                .cascade(3, revealed: revealed, reduceMotion: reduceMotion)
        }
        .padding(.horizontal, 16)
        .frame(height: Theme.menuBarHeight)
        .background(Theme.chartreuse)
        .sensoryFeedback(.selection, trigger: appState.activeTab)
        .onAppear {
            revealed = true
        }
    }

    private func tabButton(_ tab: TabSelection, icon: String) -> some View {
        let isActive = appState.activeTab == tab

        return Button {
            appState.selectTab(tab)
        } label: {
            Image(icon)
                .resizable()
                .scaledToFit()
                .frame(width: 28, height: 28)
                .foregroundStyle(isActive ? Theme.chartreuse : Theme.mocha)
                .padding(10)
                .background(
                    Circle()
                        .fill(isActive ? Theme.mocha : Color.clear)
                )
                .scaleEffect(isActive ? 1.0 : 0.9)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isActive)
        }
        .buttonStyle(ScaleButtonStyle())
        .accessibilityLabel(tabLabel(tab))
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }

    private func tabLabel(_ tab: TabSelection) -> String {
        switch tab {
        case .favorites: return "Favorites"
        case .allClimbs: return "All climbs"
        case .user: return "Logbook"
        }
    }

    private var mapToggle: some View {
        HStack(spacing: 0) {
            toggleSegment("Aerial", isActive: appState.mapLayer == .aerial) {
                setLayer(.aerial)
            }
            toggleSegment("Base", isActive: appState.mapLayer == .base) {
                setLayer(.base)
            }
        }
        .background(
            Capsule()
                .stroke(Theme.mocha, lineWidth: 2)
        )
    }

    private func setLayer(_ layer: MapLayer) {
        withAnimation(reduceMotion ? nil : Theme.pillSpring) {
            appState.mapLayer = layer
        }
    }

    private func toggleSegment(_ label: String, isActive: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(Theme.mono(13, weight: .bold))
                .foregroundStyle(isActive ? Theme.chartreuse : Theme.mocha)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background {
                    // One shared pill slides between the active segments
                    // instead of each capsule fading independently.
                    if isActive {
                        Capsule()
                            .fill(Theme.mocha)
                            .matchedGeometryEffect(id: "layer-pill", in: layerPill)
                    }
                }
        }
        .buttonStyle(ScaleButtonStyle())
        .accessibilityLabel("\(label) map layer")
    }
}

private extension View {
    /// Rises, fades, and settles into place with a per-item delay, so the menu
    /// items ripple in behind the sheet instead of appearing as one slab.
    /// With Reduce Motion the items simply appear.
    func cascade(_ index: Int, revealed: Bool, reduceMotion: Bool) -> some View {
        self
            .opacity(revealed ? 1 : 0)
            .scaleEffect(reduceMotion ? 1 : (revealed ? 1 : 0.8), anchor: .bottom)
            .offset(y: reduceMotion ? 0 : (revealed ? 0 : 14))
            .animation(reduceMotion ? nil : Theme.cascade(index), value: revealed)
    }
}
