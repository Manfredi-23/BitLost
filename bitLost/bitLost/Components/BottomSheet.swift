import SwiftUI

struct BottomSheet<Content: View>: View {
    @Bindable var appState: AppState
    let content: () -> Content

    @State private var dragOffset: CGFloat = 0

    var body: some View {
        GeometryReader { geometry in
            let screenHeight = geometry.size.height
            let bottomInset = geometry.safeAreaInsets.bottom
            let sheetHeight = calculateSheetHeight(screenHeight: screenHeight) + bottomInset

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 0) {
                    ChevronHint(pointsUp: appState.sheetState == .collapsed)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .onTapGesture {
                            if appState.sheetState == .collapsed {
                                appState.revealMenu()
                            } else {
                                appState.collapse()
                            }
                        }

                    if appState.sheetState != .collapsed {
                        content()
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }

                    Spacer().frame(height: bottomInset)
                }
                .frame(height: sheetHeight)
                .background(Theme.chartreuse)
                .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))
                .offset(y: dragOffset)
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
        }
        .ignoresSafeArea(edges: .bottom)
    }

    private func calculateSheetHeight(screenHeight: CGFloat) -> CGFloat {
        switch appState.sheetState {
        case .collapsed:
            return 44
        case .menu:
            return 44 + Theme.menuBarHeight
        case .listOpen:
            return screenHeight * (1 - Theme.mapMinHeightFraction)
        }
    }

    private func handleDragEnd(translation: CGFloat, velocity: CGFloat) {
        let threshold: CGFloat = 80

        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
            dragOffset = 0

            if translation > threshold || velocity > 500 {
                switch appState.sheetState {
                case .listOpen:
                    appState.activeTab = nil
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
}
