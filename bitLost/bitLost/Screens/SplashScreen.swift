import SwiftUI

struct SplashScreen: View {
    @State private var isFinished = false

    var body: some View {
        if isFinished {
            MainScreen()
        } else {
            ZStack {
                Theme.chartreuse
                    .ignoresSafeArea()

                Image("logo")
                    .resizable()
                    .scaledToFit()
                    .padding(.horizontal, 40)
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                    withAnimation {
                        isFinished = true
                    }
                }
            }
        }
    }
}
