import SwiftUI

struct MenuBar: View {
    @Bindable var appState: AppState
    @State private var revealed = false

    var body: some View {
        HStack {
            HStack(spacing: 16) {
                tabButton(.favorites, icon: "icon-favorites")
                    .cascade(0, revealed: revealed)
                tabButton(.allClimbs, icon: "icon-list")
                    .cascade(1, revealed: revealed)
                tabButton(.user, icon: "icon-user")
                    .cascade(2, revealed: revealed)
            }

            Spacer()

            mapToggle
                .cascade(3, revealed: revealed)
        }
        .padding(.horizontal, 16)
        .frame(height: Theme.menuBarHeight)
        .background(Theme.chartreuse)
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
    }

    private var mapToggle: some View {
        HStack(spacing: 0) {
            toggleSegment("Aerial", isActive: appState.mapLayer == .aerial) {
                appState.mapLayer = .aerial
            }
            toggleSegment("Base", isActive: appState.mapLayer == .base) {
                appState.mapLayer = .base
            }
        }
        .background(
            Capsule()
                .stroke(Theme.mocha, lineWidth: 2)
        )
    }

    private func toggleSegment(_ label: String, isActive: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(Theme.mono(13, weight: .bold))
                .foregroundStyle(isActive ? Theme.chartreuse : Theme.mocha)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isActive ? Theme.mocha : Color.clear)
                )
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isActive)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

private extension View {
    /// Rises, fades, and settles into place with a per-item delay, so the menu
    /// items ripple in behind the sheet instead of appearing as one slab.
    func cascade(_ index: Int, revealed: Bool) -> some View {
        self
            .opacity(revealed ? 1 : 0)
            .scaleEffect(revealed ? 1 : 0.8, anchor: .bottom)
            .offset(y: revealed ? 0 : 14)
            .animation(Theme.cascade(index), value: revealed)
    }
}
