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
            .focused($isFocused)
            .onChange(of: isFocused) { _, focused in
                appState.isSearchActive = focused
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
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 16)
    }
}
