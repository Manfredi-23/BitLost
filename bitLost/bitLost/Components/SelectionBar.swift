import SwiftUI

struct SelectionBar: View {
    @Bindable var appState: AppState
    @State private var dragOffset: CGFloat = 0
    @State private var showLogSheet = false

    var body: some View {
        if let climb = appState.selectedClimb {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(climb.name)
                            .font(Theme.mono(16, weight: .bold))
                            .foregroundStyle(Theme.chartreuse)

                        if !climb.isVerified {
                            Image(systemName: "questionmark.diamond")
                                .font(.system(size: 11))
                                .foregroundStyle(Theme.chartreuse.opacity(0.4))
                        }

                        if climb.isSent {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 12))
                                .foregroundStyle(Theme.chartreuse.opacity(0.6))
                        }
                    }

                    HStack(spacing: 8) {
                        Text(climb.grade)
                            .font(Theme.mono(13))
                            .foregroundStyle(Theme.chartreuse.opacity(0.8))
                        Text("Block \(climb.blockNumber)")
                            .font(Theme.mono(13, weight: .bold))
                            .foregroundStyle(Theme.chartreuse.opacity(0.8))
                    }
                }

                Spacer()

                Button {
                    withAnimation(Theme.payoffSpring) {
                        climb.isFavorite.toggle()
                    }
                } label: {
                    Image(systemName: climb.isFavorite ? "bookmark.fill" : "bookmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Theme.chartreuse)
                        .frame(width: 32, height: 32)
                        .contentTransition(.symbolEffect(.replace))
                }
                .buttonStyle(ScaleButtonStyle())
                .sensoryFeedback(.impact(flexibility: .soft), trigger: climb.isFavorite)
                .accessibilityLabel(climb.isFavorite ? "Remove favorite" : "Add favorite")

                Button {
                    showLogSheet = true
                } label: {
                    Image(systemName: "checkmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Theme.chartreuse)
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(ScaleButtonStyle())
                .accessibilityLabel("Log ascent")

                Button {
                    appState.dismissSelection()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Theme.chartreuse)
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(ScaleButtonStyle())
                .accessibilityLabel("Dismiss selection")
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(Theme.mocha)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: Theme.mocha.opacity(0.3), radius: 12, y: 4)
            .padding(.horizontal, 24)
            .offset(y: max(0, dragOffset))
            .gesture(
                DragGesture()
                    .onChanged { value in
                        dragOffset = value.translation.height
                    }
                    .onEnded { value in
                        if value.translation.height > 60 {
                            appState.dismissSelection()
                        }
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            dragOffset = 0
                        }
                    }
            )
            .transition(
                .asymmetric(
                    insertion: .move(edge: .bottom)
                        .combined(with: .opacity)
                        .combined(with: .scale(scale: 0.9, anchor: .bottom)),
                    removal: .move(edge: .bottom)
                        .combined(with: .opacity)
                )
            )
            .sheet(isPresented: $showLogSheet) {
                LogAscentSheet(climb: climb)
                    .presentationDetents([.medium])
            }
        }
    }
}
