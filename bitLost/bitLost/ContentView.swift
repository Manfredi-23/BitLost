import SwiftUI
import SwiftData

struct ContentView: View {
    @Query var pins: [Pin]

    var body: some View {
        ZStack(alignment: .bottom) {
            SwisstopoMapView(pins: pins)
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
