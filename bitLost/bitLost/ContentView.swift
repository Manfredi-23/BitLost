import SwiftUI

struct ContentView: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            SwisstopoMapView()
                .ignoresSafeArea()

            Text("\u{00A9} swisstopo")
                .font(.caption2)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(.ultraThinMaterial)
                .cornerRadius(4)
                .padding(.bottom, 8)
        }
    }
}

#Preview {
    ContentView()
}
