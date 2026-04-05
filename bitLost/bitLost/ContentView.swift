import SwiftUI
import SwiftData

enum MapLayer: String, CaseIterable {
    case color = "Color"
    case grayscale = "Grayscale"
    case aerial = "Aerial"

    var layerId: String {
        switch self {
        case .color: return "ch.swisstopo.pixelkarte-farbe"
        case .grayscale: return "ch.swisstopo.pixelkarte-grau"
        case .aerial: return "ch.swisstopo.swissimage-product"
        }
    }
}

struct ContentView: View {
    @Query var pins: [Pin]
    @State private var selectedLayer: MapLayer = .color

    var body: some View {
        ZStack(alignment: .top) {
            SwisstopoMapView(pins: pins, layer: selectedLayer)
                .ignoresSafeArea()

            Picker("Map Layer", selection: $selectedLayer) {
                ForEach(MapLayer.allCases, id: \.self) { layer in
                    Text(layer.rawValue).tag(layer)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .padding(.top, 8)

            VStack {
                Spacer()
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
}

#Preview {
    ContentView()
}
