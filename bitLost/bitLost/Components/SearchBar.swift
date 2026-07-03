import SwiftUI

struct SearchBar: View {
    @Bindable var appState: AppState
    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: 8) {
            TextField("Search", text: Binding(
                get: { appState.searchQuery },
                set: { appState.updateSearch($0) }
            ))
            .font(Theme.mono(15))
            .foregroundStyle(Theme.mocha)
            .submitLabel(.search)
            .focused($isFocused)
            .onChange(of: isFocused) { _, focused in
                appState.isSearchActive = focused
            }
            .onChange(of: appState.isSelectionActive) { _, active in
                // Picking a result hands focus back to the map.
                if active {
                    isFocused = false
                }
            }

            if !appState.searchQuery.isEmpty {
                Button {
                    appState.clearSearch()
                    isFocused = false
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Theme.mocha.opacity(0.6))
                }
                .buttonStyle(ScaleButtonStyle())
                .transition(.scale.combined(with: .opacity))
            } else {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Theme.mocha.opacity(0.6))
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: appState.searchQuery.isEmpty)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: isFocused ? Theme.mocha.opacity(0.15) : .clear, radius: 8, y: 2)
        .scaleEffect(isFocused ? 1.02 : 1)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isFocused)
        .padding(.horizontal, 16)
    }
}
