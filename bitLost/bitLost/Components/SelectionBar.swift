import SwiftUI

struct SelectionBar: View {
    @Bindable var appState: AppState
    @State private var dragOffset: CGFloat = 0

    var body: some View {
        if let climb = appState.selectedClimb {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(climb.name)
                        .font(Theme.mono(16, weight: .bold))
                        .foregroundStyle(Theme.chartreuse)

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
                    appState.dismissSelection()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Theme.chartreuse)
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(ScaleButtonStyle())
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
        }
    }
}
